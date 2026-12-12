# Temir Legionlar: Diyorbek jangi

Godot 4 uchun sensorli boshqaruvga mos 2D strategiya o'yini. Qahramonlar va jang maydonlari kod orqali chiziladi; alohida rasm yoki resurs talab qilinmaydi.

## Brauzerda o'ynash va Vercel

Repo ildizidagi index.html — brauzerda ishlaydigan o'yin sahifasi. Vercel loyihasini shu repoga ulab, Framework Preset sifatida Other (yoki None) va Build Command'siz qoldiring. Pushdan keyingi deploy rootdagi index.html faylini ochadi; Godot loyiha fayllari saqlanib qoladi.

## Ishga tushirish

1. Godot 4.3 yoki yangiroq versiyasini o'rnating.
2. Ushbu papkani Godot'da ochib, Main.tscn sahnasini ishga tushiring.
3. **Kampaniya** bo'limida ochiq jang maydonini tanlab, jangni boshlang.
4. Qilichboz, kamonchi va bahodirlarni maydonga chiqaring. Qal'ani mustahkamlash yoki qo'shinga tezlik berish buyruqlaridan foydalaning.
5. Jangda oltin va kristall to'plab, do'kondan kuchaytirishlar xarid qiling.
6. Do'kondagi promo-kod maydoniga **Diyorbek** deb yozing. Kod istalgancha ishlaydi: har safar darajani 10 taga oshiradi, mukofot beradi, barcha bosqichlar va maxfiy maydonni ochadi, oltinni cheksiz qiladi.
7. Yuqoridagi musiqa tugmasini bosib, jang ohangini yoqing yoki o'chiring. Telefonda birinchi tegishda musiqa boshlanadi.

Kampaniya tugmasi, yuqori menyu va bosqich kartalari bir xil boshqaruvdan ishlaydi. Yuklanish animatsiyasi menyu bosishlariga xalaqit bermaydi.

## Kampaniya va saqlash

Sakkizta rang-barang jang maydoni bor; g'alabalar keyingi bosqichlarni ochadi. Promo-kod bilan to'qqizinchi maxfiy maydon ochiladi. Oltin, kristall, ochilgan bosqichlar, g'alabalar, xaridlar va kod holati qurilmadagi saqlash fayliga yoziladi.

## Android uchun eksport

Godot'da **Project > Export** bo'limini ochib, Android eksport andozasini o'rnating va Android presetini qo'shing. So'ng Android SDK/JDK yo'llarini Editor Settings'da belgilang va APK yoki AAB eksport qiling. Loyiha gorizontal ekran va GL Compatibility render rejimiga sozlangan.

## Android Studio APK

`android-app` papkasini Android Studio'da oching. Bu loyiha o'yinning brauzer nusxasini to'liq ekranli, gorizontal Android ilovasi sifatida ishga tushiradi. APK Android Studio'da **Build > Build APK(s)** orqali, yoki `powershell -ExecutionPolicy Bypass -File .\build-apk.ps1` bilan yaratiladi. Tayyor sinov APKsi loyiha papkasining yoniga chiqadi.
