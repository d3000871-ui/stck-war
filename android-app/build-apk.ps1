$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path $PSScriptRoot).Path
$buildRoot = Join-Path $projectRoot 'build\manual'
$resolvedBuildRoot = [System.IO.Path]::GetFullPath($buildRoot)
if (-not $resolvedBuildRoot.StartsWith($projectRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw 'Qurilish papkasi loyiha ichida emas.'
}

$sdkCandidates = @($env:ANDROID_SDK_ROOT, $env:ANDROID_HOME, 'C:\Users\User\AppData\Local\Android\Sdk') | Where-Object { $_ }
$sdk = $sdkCandidates | Where-Object { Test-Path (Join-Path $_ 'platforms\android-37.0\android.jar') } | Select-Object -First 1
if (-not $sdk) { throw 'Android SDK topilmadi. ANDROID_SDK_ROOT yo‘lini tekshiring.' }
$studioJbr = 'C:\Program Files\Android\Android Studio\jbr'
$javaHome = if ($env:JAVA_HOME) { $env:JAVA_HOME } elseif (Test-Path (Join-Path $studioJbr 'bin\javac.exe')) { $studioJbr } else { throw 'JDK topilmadi. Android Studio JDK o‘rnatilganini tekshiring.' }
$env:JAVA_HOME = $javaHome
$env:Path = (Join-Path $javaHome 'bin') + ';' + $env:Path

$platformDir = Join-Path $sdk 'platforms\android-37.0'
$platformJar = Join-Path $platformDir 'android.jar'
$buildTools = Join-Path $sdk 'build-tools\36.0.0'
$javac = Join-Path $javaHome 'bin\javac.exe'
$java = Join-Path $javaHome 'bin\java.exe'
$jar = Join-Path $javaHome 'bin\jar.exe'
$keytool = Join-Path $javaHome 'bin\keytool.exe'
$aapt2 = Join-Path $buildTools 'aapt2.exe'
$d8Jar = Join-Path $buildTools 'lib\d8.jar'
$zipalign = Join-Path $buildTools 'zipalign.exe'
$apksigner = Join-Path $buildTools 'apksigner.bat'
$manifest = Join-Path $projectRoot 'app\src\main\AndroidManifest.xml'
$assets = Join-Path $projectRoot 'app\src\main\assets'
$source = Join-Path $projectRoot 'app\src\main\java\uz\diyorbek\stickwar\MainActivity.java'
$outputApk = Join-Path (Split-Path $projectRoot -Parent) 'TemirLegionlar-Android.apk'

foreach ($required in @($platformJar, $javac, $java, $jar, $keytool, $aapt2, $d8Jar, $zipalign, $apksigner, $manifest, $source, (Join-Path $assets 'index.html'))) {
    if (-not (Test-Path $required)) { throw "Kerakli Android fayli topilmadi: $required" }
}

if (Test-Path $resolvedBuildRoot) { Remove-Item -LiteralPath $resolvedBuildRoot -Recurse -Force }
$classesDir = Join-Path $resolvedBuildRoot 'classes'
$dexDir = Join-Path $resolvedBuildRoot 'dex'
$generatedDir = Join-Path $resolvedBuildRoot 'generated'
$stagedAssets = Join-Path $resolvedBuildRoot 'aapt-assets'
New-Item -ItemType Directory -Force -Path $classesDir, $dexDir, $generatedDir, $stagedAssets | Out-Null
Copy-Item -LiteralPath (Join-Path $assets 'index.html') -Destination (Join-Path $stagedAssets 'index.html') -Force

& $javac --release 17 -classpath $platformJar -d $classesDir $source
if ($LASTEXITCODE -ne 0) { throw 'Java manba fayli kompilyatsiyadan o‘tmadi.' }

$unsignedApk = Join-Path $resolvedBuildRoot 'unsigned.apk'
$packagedManifest = Join-Path $resolvedBuildRoot 'AndroidManifest.xml'
$manifestText = [System.IO.File]::ReadAllText($manifest)
$manifestText = $manifestText.Replace('<manifest xmlns:android="http://schemas.android.com/apk/res/android">', '<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="uz.diyorbek.stickwar">')
[System.IO.File]::WriteAllText($packagedManifest, $manifestText, [System.Text.UTF8Encoding]::new($false))
& $aapt2 link --manifest $packagedManifest -A $stagedAssets -I $platformJar --min-sdk-version 23 --target-sdk-version 35 --version-code 1 --version-name 1.0 --java $generatedDir -o $unsignedApk
if ($LASTEXITCODE -ne 0) { throw 'Android resurslarini APKga yig‘ib bo‘lmadi.' }

$classFiles = @(Get-ChildItem -LiteralPath $classesDir -Filter '*.class' -Recurse | ForEach-Object { $_.FullName.Substring($resolvedBuildRoot.Length + 1) })
Push-Location $resolvedBuildRoot
try {
	$relativePlatformJar = Resolve-Path -Relative -Path $platformJar
	& $java -Xmx1024M -Xss1m -cp $d8Jar com.android.tools.r8.D8 --min-api 23 --lib $relativePlatformJar --output 'dex' @classFiles
	$d8ExitCode = $LASTEXITCODE
} finally {
	Pop-Location
}
if ($d8ExitCode -ne 0) { throw 'Android DEX fayli yaratilmagan.' }
& $jar uf $unsignedApk -C $dexDir classes.dex
if ($LASTEXITCODE -ne 0) { throw 'DEX faylini APKga qo‘shib bo‘lmadi.' }
& $jar uf $unsignedApk -C $assets 'assets/war_theme.wav'
if ($LASTEXITCODE -ne 0) { throw 'Musiqani APKga qo‘shib bo‘lmadi.' }

$signingDir = Join-Path $projectRoot '.debug-signing'
$keystore = Join-Path $signingDir 'debug.keystore'
New-Item -ItemType Directory -Force -Path $signingDir | Out-Null
if (-not (Test-Path $keystore)) {
    & $keytool -genkeypair -v -keystore $keystore -storetype PKCS12 -storepass android -alias stickwar -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname 'CN=Temir Legionlar, OU=Game, O=Local Build, L=Tashkent, C=UZ'
    if ($LASTEXITCODE -ne 0) { throw 'Sinov APKsi uchun imzo kaliti yaratilmagan.' }
}

$alignedApk = Join-Path $resolvedBuildRoot 'aligned.apk'
& $zipalign -f 4 $unsignedApk $alignedApk
if ($LASTEXITCODE -ne 0) { throw 'APK tekislash bosqichi bajarilmadi.' }
& $apksigner sign --v4-signing-enabled false --ks $keystore --ks-key-alias stickwar --ks-pass pass:android --key-pass pass:android --out $outputApk $alignedApk
if ($LASTEXITCODE -ne 0) { throw 'APK imzolanmadi.' }
& $apksigner verify --verbose $outputApk
if ($LASTEXITCODE -ne 0) { throw 'Yakuniy APK imzosi tekshirilmadi.' }

Write-Host "Tayyor APK: $outputApk"
