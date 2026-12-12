extends Control

const W := 1280.0
const H := 720.0
const SAVE_PATH := "user://iron_legions_save.json"
const GOLD := Color("#f5bd55")
const ICE := Color("#69d3e7")
const INK := Color("#111a29")
const PANEL := Color("#1a2637")
const MUTED := Color("#9caabd")
const WHITE := Color("#f4f6f8")
const RED := Color("#ec6d68")
const GREEN := Color("#7bdaa2")

var state := "menu"
var gold := 650
var crystals := 35
var unlocked_level := 1
var wins := 0
var player_level := 1
var secret_unlocked := false
var promo_redeemed := false
var infinite_gold := false
var loading_time := 0.0
var music_on := true
var music_player: AudioStreamPlayer
var upgrades := {"blade": 0, "fort": 0, "income": 0}
var selected_level := 1
var battle_gold := 520.0
var ally_base_hp := 700.0
var enemy_base_hp := 700.0
var enemy_base_max := 700.0
var units: Array[Dictionary] = []
var spawn_clock := 0.0
var battle_clock := 0.0
var shield_time := 0.0
var paused := false
var last_outcome := "victory"
var toast := ""
var toast_time := 0.0
var promo_input: LineEdit

const LEVELS := [
	{"name": "GREENWOOD", "place": "Shivirlagan o'rmon", "sky": Color("#355b58"), "ground": Color("#315449"), "enemy": "Razvedkachi"},
	{"name": "DUSTFALL", "place": "Qumli vodiy", "sky": Color("#876044"), "ground": Color("#75533b"), "enemy": "Bosqinchi"},
	{"name": "FROSTGATE", "place": "Muzli dovon", "sky": Color("#42667c"), "ground": Color("#416276"), "enemy": "Muz soqchisi"},
	{"name": "MIRELAND", "place": "Qadimiy botqoq", "sky": Color("#52644d"), "ground": Color("#465541"), "enemy": "Botqoq ritsari"},
	{"name": "ASHEN CROWN", "place": "Vulqon qirg'og'i", "sky": Color("#75454a"), "ground": Color("#56383c"), "enemy": "Kul maxluqi"},
	{"name": "SUNSPIRE", "place": "Baland qal'a", "sky": Color("#66608c"), "ground": Color("#514970"), "enemy": "Qirollik soqchisi"},
	{"name": "BROKEN KINGDOM", "place": "Vayron qirollik", "sky": Color("#77594e"), "ground": Color("#58443e"), "enemy": "Urush hukmdori"},
	{"name": "LAST LIGHT", "place": "Dunyo chekkasi", "sky": Color("#3b4767"), "ground": Color("#313b58"), "enemy": "Soya hukmdori"},
	{"name": "DIYORBEK RIFT", "place": "Yashirin jang maydoni", "sky": Color("#5b427d"), "ground": Color("#453463"), "enemy": "Yoriq posboni"}
]


func _ready() -> void:
	_load_progress()
	music_player = AudioStreamPlayer.new()
	music_player.name = "BackgroundMusic"
	music_player.stream = load("res://assets/war_theme.wav")
	music_player.volume_db = -15.0
	music_player.finished.connect(_on_music_finished)
	add_child(music_player)
	if music_on:
		music_player.play()
	promo_input = LineEdit.new()
	promo_input.name = "PromoInput"
	promo_input.placeholder_text = "PROMO KODNI KIRITING"
	promo_input.max_length = 32
	promo_input.position = Vector2(375, 552)
	promo_input.size = Vector2(480, 48)
	promo_input.add_theme_font_size_override("font_size", 18)
	promo_input.add_theme_color_override("font_color", WHITE)
	promo_input.add_theme_color_override("font_placeholder_color", MUTED)
	var input_style := StyleBoxFlat.new()
	input_style.bg_color = Color("#101927")
	input_style.border_color = Color("#50647e")
	input_style.set_border_width_all(2)
	input_style.set_corner_radius_all(10)
	input_style.content_margin_left = 16
	input_style.content_margin_right = 16
	promo_input.add_theme_stylebox_override("normal", input_style)
	promo_input.add_theme_stylebox_override("focus", input_style)
	promo_input.text_submitted.connect(_redeem_promo)
	add_child(promo_input)
	promo_input.hide()
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	loading_time = minf(1.25, loading_time + delta)
	if toast_time > 0.0:
		toast_time -= delta
	if state == "battle" and not paused:
		_update_battle(delta)
	queue_redraw()


func _draw() -> void:
	_draw_backdrop()
	match state:
		"loading":
			_draw_loading()
		"menu":
			_draw_menu()
		"map":
			_draw_map()
		"shop":
			_draw_shop()
		"battle":
			_draw_battle()
		"result":
			_draw_result()
	if state != "loading":
		_button("MUSIQA: YOQILGAN" if music_on else "MUSIQA: O'CHIQ", 430, 42, 150, 48, Color("#20354a"), ICE, 12)
		if loading_time < 1.25:
			_draw_loading()
	if toast_time > 0.0:
		_panel(375, 30, 530, 54, Color("#172436"))
		_label(toast, 640, 65, 18, WHITE, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_loading() -> void:
	_panel(470, 108, 340, 56, Color("#172436"))
	var center := Vector2(500, 136)
	draw_arc(center, 13, loading_time * 5.0, loading_time * 5.0 + 4.5, 24, GOLD, 3)
	_label("O'YIN YUKLANMOQDA", 525, 137, 13, WHITE)
	_panel(487, 151, 306, 4, Color("#0e1723"))
	_panel(487, 151, 306.0 * clampf(loading_time / 1.25, 0.0, 1.0), 4, ICE)


func _draw_backdrop() -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#0d1420"))
	var c := Color("#17263a")
	if state == "battle":
		c = LEVELS[selected_level - 1]["sky"]
	elif state == "map":
		c = Color("#22394a")
	for i in range(20):
		var t := float(i) / 19.0
		draw_rect(Rect2(0, i * 23, W, 24), Color("#101a2a").lerp(c, t * 0.60))
	draw_circle(Vector2(1070, 150), 66, Color(1, 0.83, 0.60, 0.14))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 470), Vector2(180, 310), Vector2(340, 480), Vector2(530, 285), Vector2(760, 480), Vector2(955, 315), Vector2(1280, 480), Vector2(1280, 720), Vector2(0, 720)]), Color("#1a2d3a"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 555), Vector2(235, 425), Vector2(440, 570), Vector2(680, 408), Vector2(925, 570), Vector2(1110, 430), Vector2(1280, 520), Vector2(1280, 720), Vector2(0, 720)]), Color("#172b35"))
	draw_rect(Rect2(0, 625, W, 95), Color("#111e2a"))
	draw_line(Vector2(0, 625), Vector2(W, 625), Color("#425348"), 3)


func _draw_menu() -> void:
	_panel(48, 42, 260, 52, Color("#172436"))
	_label("JANG MAYDONI  /  01", 68, 75, 16, ICE)
	_draw_wallet(926, 43)
	_label("TEMIR", 640, 205, 27, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_label("LEGIONLAR", 640, 278, 68, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_label("Qo'shin tuz. Chegarani qaytarib ol.", 640, 316, 20, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_hero(465, 424, ICE, 1.0)
	_draw_hero(815, 424, RED, -1.0)
	_button("KAMPANIYA", 465, 354, 350, 66, Color("#277b8b"), WHITE)
	_button("DO'KON", 465, 435, 350, 58, Color("#26384d"), WHITE)
	_label("8 ta jang maydoni  •  Yashirin bosqich  •  Saqlanadigan o'yin", 640, 543, 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_label("Boshqarish uchun bosing", 640, 676, 14, Color("#728399"), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_map() -> void:
	_draw_header("JANG XARITASI", "Jang maydonini tanlang")
	_draw_wallet(930, 38)
	for i in range(8):
		var p := _level_position(i + 1)
		var level := LEVELS[i]
		var open := i + 1 <= unlocked_level
		var selected := selected_level == i + 1
		_panel(p.x - 97, p.y - 51, 194, 108, Color("#233449") if open else Color("#182333"))
		if selected:
			_outline(p.x - 97, p.y - 51, 194, 108, GOLD, 3)
		_draw_badge(p.x - 67, p.y - 24, level["sky"], open)
		_label("%02d" % (i + 1), p.x - 51, p.y + 10, 17, WHITE if open else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_label(level["name"], p.x + 6, p.y - 8, 15, WHITE if open else MUTED)
		_label(level["place"], p.x + 6, p.y + 15, 12, MUTED)
		_label("OCHIQ" if open else "YOPIQ", p.x + 6, p.y + 38, 11, GREEN if open else Color("#758196"))
	if secret_unlocked:
		var p := Vector2(1080, 488)
		_panel(p.x - 97, p.y - 51, 194, 108, Color("#392a54"))
		if selected_level == 9:
			_outline(p.x - 97, p.y - 51, 194, 108, Color("#c9a1ff"), 3)
		_draw_badge(p.x - 67, p.y - 24, Color("#9f78d5"), true)
		_label("09", p.x - 51, p.y + 10, 17, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		_label("DIYORBEK RIFT", p.x + 6, p.y - 8, 14, WHITE)
		_label("Yashirin jang maydoni", p.x + 6, p.y + 15, 12, Color("#c8b4e6"))
		_label("MAXFIY  /  OCHIQ", p.x + 6, p.y + 38, 11, Color("#d7b9ff"))
	else:
		_panel(961, 438, 238, 88, Color("#172334"))
		_label("Yashirin belgi kutmoqda", 1080, 472, 15, Color("#b4a3cc"), HORIZONTAL_ALIGNMENT_CENTER)
		_label("Kod yangi yo'lni ochishi mumkin.", 1080, 495, 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_button("ORTGA", 48, 42, 110, 50, Color("#253549"), WHITE, 15)
	_button("JANGNI BOSHLASH", 906, 612, 280, 62, Color("#2e8390"), WHITE, 17)
	_panel(172, 588, 610, 92, Color("#172436"))
	_label("TANLANGAN", 198, 618, 12, MUTED)
	_label(LEVELS[selected_level - 1]["name"], 198, 650, 22, WHITE)
	_label("%s   /   DUSHMAN: %s" % [LEVELS[selected_level - 1]["place"], LEVELS[selected_level - 1]["enemy"]], 435, 644, 14, MUTED)


func _draw_shop() -> void:
	_draw_header("DO'KON", "Qo'shinlaringizni kuchaytiring")
	_draw_wallet(930, 38)
	_button("ORTGA", 48, 42, 110, 50, Color("#253549"), WHITE, 15)
	var cards := [
		{"key": "blade", "name": "PO'LAT QILICHLAR", "desc": "Zarar +20%", "icon": "01", "color": Color("#a7644f"), "cost": 180 + int(upgrades["blade"]) * 150, "currency": "G"},
		{"key": "fort", "name": "TOSH QAL'A", "desc": "Qal'a salomatligi +120", "icon": "02", "color": Color("#587b91"), "cost": 220 + int(upgrades["fort"]) * 170, "currency": "G"},
		{"key": "income", "name": "URUSH XAZINASI", "desc": "Jangda tezroq daromad", "icon": "03", "color": Color("#ad8545"), "cost": 200 + int(upgrades["income"]) * 160, "currency": "G"},
		{"key": "crystal", "name": "YORIQ SANDIG'I", "desc": "Kristallni oltinga almashtir", "icon": "04", "color": Color("#8c6abb"), "cost": 20, "currency": "CR"}
	]
	for i in range(cards.size()):
		var x := 48 + i * 306
		var card: Dictionary = cards[i]
		_panel(x, 216, 260, 238, Color("#1b293b"))
		_draw_badge(x + 25, 248, card["color"], true)
		_label(card["icon"], x + 25, 253, 15, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		_label(card["name"], x + 66, 254, 17, WHITE)
		var description: String = "Oltin allaqachon cheksiz." if card["key"] == "crystal" and infinite_gold else card["desc"]
		_label(description, x + 26, 312, 14, MUTED)
		var progress_text := "OLTIN CHEKSIZ" if card["key"] == "crystal" and infinite_gold else "QAYTA OLISH MUMKIN" if card["key"] == "crystal" else "DARAJA  %d / 5" % int(upgrades[card["key"]])
		_label(progress_text, x + 26, 354, 13, GOLD)
		var purchase_text := "OLTIN CHEKSIZ" if card["key"] == "crystal" and infinite_gold else "YANGILASH  •  BEPUL" if infinite_gold else "OLISH  •  %d %s" % [int(card["cost"]), card["currency"]]
		_button(purchase_text, x + 15, 388, 230, 46, Color("#31485e"), WHITE, 14)
	_panel(257, 482, 766, 142, Color("#1b293b"))
	_label("PROMO KOD", 291, 515, 13, GOLD)
	_label("Har safar +10 daraja  •  Barcha maydonlar  •  Cheksiz oltin", 291, 539, 14, MUTED)
	_label("Kod istalgancha ishlaydi  •  Har kirishda mukofot beriladi", 291, 601, 12, Color("#75869b"))
	_button("QAYTA ISHLATISH" if promo_redeemed else "FAOLLASHTIR", 865, 552, 137, 48, Color("#8e67b6"), WHITE, 12)


func _draw_battle() -> void:
	var info: Dictionary = LEVELS[selected_level - 1]
	var ground: Color = info["ground"]
	draw_rect(Rect2(0, 454, W, 171), ground)
	draw_rect(Rect2(0, 454, W, 6), Color("#a1a984", 0.55))
	for i in range(15):
		var px := float((i * 139 + 37) % 1280)
		draw_line(Vector2(px, 454), Vector2(px - 12, 470), Color(0.82, 0.82, 0.68, 0.22), 2)
	_draw_stage_props()
	_draw_castle(70, 426, ICE, true)
	_draw_castle(1122, 426, RED, false)
	_draw_bar(52, 35, 310, 14, ally_base_hp / _ally_base_max(), ICE)
	_draw_bar(918, 35, 310, 14, enemy_base_hp / enemy_base_max, RED)
	_panel(52, 64, 220, 48, Color("#111c2a", 0.92))
	_label("SIZNING QAL'A", 68, 94, 14, ICE)
	_panel(1008, 64, 220, 48, Color("#111c2a", 0.92))
	_label("DUSHMAN QAL'ASI", 1024, 94, 14, RED)
	_panel(520, 28, 240, 62, Color("#111c2a", 0.94))
	_label(info["name"], 640, 55, 14, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	var total_seconds := int(battle_clock)
	_label("%02d:%02d" % [floori(float(total_seconds) / 60.0), total_seconds % 60], 640, 77, 16, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_panel(1100, 126, 128, 48, Color("#111c2a", 0.9))
	_label("G  %s" % ("∞" if infinite_gold else str(int(battle_gold))), 1164, 157, 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	for unit in units:
		_draw_unit(unit)
	_draw_battle_controls()
	if paused:
		draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.04, 0.07, 0.72))
		_panel(440, 236, 400, 252, Color("#1b293b"))
		_label("JANG TO'XTATILDI", 640, 291, 25, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		_button("DAVOM ETISH", 520, 330, 240, 56, Color("#2e8390"), WHITE)
		_button("XARITAGA QAYTISH", 520, 401, 240, 52, Color("#344156"), WHITE, 15)


func _draw_battle_controls() -> void:
	draw_rect(Rect2(0, 625, W, 95), Color("#101926"))
	draw_line(Vector2(0, 625), Vector2(W, 625), Color("#495b6b"), 2)
	_panel(26, 638, 448, 66, Color("#1a2637"))
	_label("QO'SHIN CHIQARISH", 45, 657, 11, MUTED)
	_button("QILICH  90G", 42, 664, 124, 32, Color("#2c4559"), WHITE, 12)
	_button("KAMON  130G", 175, 664, 138, 32, Color("#30564f"), WHITE, 12)
	_button("BAHODIR  220G", 322, 664, 134, 32, Color("#57446a"), WHITE, 11)
	_panel(501, 638, 346, 66, Color("#1a2637"))
	_label("BUYRUQLAR", 520, 657, 11, MUTED)
	_button("QAL'ANI MUSTAHKAMLA  100G", 520, 664, 150, 32, Color("#3a5366"), WHITE, 9)
	_button("TEZLIK  60G", 682, 664, 142, 32, Color("#65523a"), WHITE, 12)
	_button("PAUZA", 1121, 647, 112, 45, Color("#253549"), WHITE, 13)
	if shield_time > 0:
		_panel(514, 106, 252, 38, Color("#20555c"))
		_label("KEEP SHIELDED  %.1f" % shield_time, 640, 131, 13, WHITE, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_result() -> void:
	_draw_wallet(930, 38)
	var won := last_outcome == "victory"
	_panel(340, 165, 600, 390, Color("#182638"))
	_draw_medal(640, 240, GOLD if won else Color("#78869a"))
	_label("G'ALABA" if won else "MAG'LUBIYAT", 640, 323, 36, GOLD if won else RED, HORIZONTAL_ALIGNMENT_CENTER)
	_label(LEVELS[selected_level - 1]["name"], 640, 356, 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if won:
		_label("+%d OLTIN     +%d KRISTALL" % [250 + selected_level * 75, 5 + int(selected_level / 3)], 640, 411, 20, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		_label("Qo'shiningiz chegarani himoya qildi.", 640, 447, 15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_label("Qayta tayyorlaning va jangga qayting.", 640, 418, 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_button("XARITA", 460, 484, 170, 48, Color("#2d4056"), WHITE, 14)
	_button("QAYTA JANG", 650, 484, 170, 48, Color("#2e8390"), WHITE, 14)
	_label("G'ALABALAR  %d" % wins, 640, 601, 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_header(title: String, subtitle: String) -> void:
	_panel(48, 116, 490, 78, Color("#172436"))
	_label(title, 74, 148, 23, WHITE)
	_label(subtitle, 74, 176, 14, MUTED)


func _draw_wallet(x: float, y: float) -> void:
	_panel(x, y, 330, 54, Color("#172436"))
	_label("G  %s" % ("∞" if infinite_gold else str(gold)), x + 20, y + 34, 17, GOLD)
	_label("CR  %d" % crystals, x + 126, y + 34, 16, ICE)
	_label("LV  %d" % player_level, x + 246, y + 34, 16, WHITE)


func _draw_badge(x: float, y: float, tint: Color, active: bool) -> void:
	draw_circle(Vector2(x + 30, y + 30), 29, Color("#101a27"))
	draw_circle(Vector2(x + 30, y + 30), 23, tint if active else Color("#536072"))
	draw_circle(Vector2(x + 30, y + 30), 13, Color(0.08, 0.12, 0.17, 0.8))
	draw_line(Vector2(x + 30, y + 15), Vector2(x + 30, y + 44), Color("#f3ead5"), 3)
	draw_line(Vector2(x + 19, y + 23), Vector2(x + 41, y + 23), Color("#f3ead5"), 3)


func _draw_hero(x: float, y: float, tint: Color, facing: float) -> void:
	draw_circle(Vector2(x, y - 38), 13, Color("#141d28"))
	draw_circle(Vector2(x, y - 38), 10, Color("#dbc49e"))
	draw_line(Vector2(x, y - 24), Vector2(x, y + 10), tint, 7)
	draw_line(Vector2(x, y - 12), Vector2(x + 21 * facing, y + 1), tint, 5)
	draw_line(Vector2(x, y - 12), Vector2(x - 16 * facing, y + 4), tint, 5)
	draw_line(Vector2(x, y + 10), Vector2(x + 14 * facing, y + 34), tint, 6)
	draw_line(Vector2(x, y + 10), Vector2(x - 12 * facing, y + 34), tint, 6)
	draw_line(Vector2(x + 22 * facing, y + 1), Vector2(x + 35 * facing, y - 20), GOLD, 3)


func _draw_castle(x: float, y: float, tint: Color, allied: bool) -> void:
	var width := 100.0
	draw_rect(Rect2(x, y, width, 198), Color("#263647"))
	draw_rect(Rect2(x + 12, y + 32, width - 24, 166), Color("#34465a"))
	for i in range(4):
		draw_rect(Rect2(x - 3 + i * 28, y - 19, 22, 26), Color("#3f5366"))
	draw_rect(Rect2(x + 38, y + 116, 27, 82), Color("#172432"))
	draw_line(Vector2(x + 52, y - 18), Vector2(x + 52, y - 55), tint, 3)
	draw_colored_polygon(PackedVector2Array([Vector2(x + 55, y - 53), Vector2(x + 86, y - 43), Vector2(x + 55, y - 32)]), tint)
	for j in range(3):
		draw_rect(Rect2(x + 18 + j * 25, y + 61, 9, 22), Color("#172432"))
	if allied and shield_time > 0:
		draw_arc(Vector2(x + 50, y + 101), 71, PI, TAU, 28, Color(0.48, 0.88, 1, 0.7), 4)


func _draw_stage_props() -> void:
	match selected_level:
		1:
			for x in [252.0, 390.0, 545.0, 746.0, 906.0, 1038.0]:
				_draw_tree(x, 455.0, 64.0 + float(int(x) % 3) * 12.0, Color("#527a60"))
		2:
			for x in [230.0, 404.0, 575.0, 760.0, 954.0]:
				draw_arc(Vector2(x, 464), 105, PI + 0.18, TAU - 0.18, 28, Color(0.96, 0.74, 0.46, 0.30), 3)
			draw_colored_polygon(PackedVector2Array([Vector2(814, 454), Vector2(840, 408), Vector2(866, 454)]), Color("#9d7451"))
		3:
			for x in [265.0, 495.0, 810.0, 1010.0]:
				_draw_crystal(x, 455.0, 60.0, Color("#8ecad8"))
			draw_line(Vector2(210, 472), Vector2(1060, 472), Color(0.70, 0.91, 1.0, 0.19), 3)
		4:
			for x in [234.0, 350.0, 585.0, 774.0, 1020.0]:
				for j in range(4):
					var rx := x + float(j) * 9.0
					draw_line(Vector2(rx, 454), Vector2(rx - 4, 420 + float(j % 2) * 10), Color("#9da96d"), 2)
			var pond := PackedVector2Array()
			for point in range(24):
				var angle := TAU * float(point) / 24.0
				pond.append(Vector2(880 + cos(angle) * 118, 463 + sin(angle) * 11))
			draw_colored_polygon(pond, Color(0.39, 0.69, 0.58, 0.28))
		5:
			for x in [290.0, 478.0, 700.0, 930.0]:
				draw_colored_polygon(PackedVector2Array([Vector2(x - 66, 454), Vector2(x - 18, 423), Vector2(x + 22, 454)]), Color("#49383d"))
				draw_line(Vector2(x - 28, 454), Vector2(x - 8, 438), Color(1.0, 0.46, 0.25, 0.76), 3)
				draw_line(Vector2(x - 8, 438), Vector2(x + 18, 454), Color(1.0, 0.46, 0.25, 0.76), 3)
		6:
			for x in [270.0, 450.0, 845.0, 1010.0]:
				draw_rect(Rect2(x, 374, 20, 80), Color("#736b93"))
				draw_rect(Rect2(x - 7, 368, 34, 12), Color("#9489b2"))
				draw_rect(Rect2(x - 7, 445, 34, 12), Color("#9489b2"))
				draw_rect(Rect2(x + 6, 391, 8, 24), Color("#39344e"))
		7:
			for x in [244.0, 432.0, 696.0, 1002.0]:
				draw_rect(Rect2(x, 410, 42, 45), Color("#705a51"))
				draw_rect(Rect2(x - 6, 402, 54, 12), Color("#927666"))
				draw_colored_polygon(PackedVector2Array([Vector2(x + 10, 409), Vector2(x + 18, 383), Vector2(x + 31, 409)]), Color("#705a51"))
		8:
			for x in [286.0, 506.0, 790.0, 996.0]:
				_draw_crystal(x, 455.0, 54.0, Color("#777ca8"))
				draw_circle(Vector2(x - 28, 372), 2, Color("#e8d5a1"))
				draw_circle(Vector2(x + 38, 395), 2, Color("#e8d5a1"))
		9:
			for x in [304.0, 506.0, 776.0, 980.0]:
				draw_arc(Vector2(x, 422), 38, 0.15, 5.8, 24, Color(0.81, 0.61, 1.0, 0.75), 3)
				draw_arc(Vector2(x, 422), 23, 0.6, 5.1, 24, Color(0.55, 0.42, 0.85, 0.65), 2)
				draw_circle(Vector2(x, 422), 5, Color("#d4b9ff"))


func _draw_tree(x: float, ground_y: float, height: float, tint: Color) -> void:
	draw_rect(Rect2(x - 5, ground_y - height * 0.35, 10, height * 0.38), Color("#574637"))
	for i in range(3):
		var y := ground_y - height + float(i) * height * 0.24
		var half_width := height * (0.32 - float(i) * 0.055)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, y),
			Vector2(x + half_width, y + height * 0.38),
			Vector2(x - half_width, y + height * 0.38)
		]), tint.darkened(float(i) * 0.06))


func _draw_crystal(x: float, ground_y: float, height: float, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(x, ground_y - height),
		Vector2(x + 16, ground_y - height * 0.52),
		Vector2(x + 10, ground_y),
		Vector2(x - 12, ground_y),
		Vector2(x - 17, ground_y - height * 0.48)
	]), tint)
	draw_line(Vector2(x, ground_y - height + 4), Vector2(x - 2, ground_y - 5), Color(0.9, 0.96, 1.0, 0.7), 2)


func _draw_unit(unit: Dictionary) -> void:
	var x: float = unit["x"]
	var y := 452.0
	var allied: bool = unit["team"] == "ally"
	var facing := 1.0 if allied else -1.0
	var kind: String = unit["kind"]
	var tint: Color = ICE if allied else RED
	if kind == "archer":
		tint = Color("#87dda8") if allied else Color("#f19b69")
	elif kind == "giant":
		tint = Color("#bd94ee") if allied else Color("#d47a9a")
	var scale := 1.35 if kind == "giant" else 1.0
	var head := 9.0 * scale
	var stride := sin(battle_clock * 9.0 + x * 0.07) * 4.0
	draw_circle(Vector2(x, y - 40 * scale), head, Color("#111820"))
	draw_circle(Vector2(x, y - 40 * scale), head - 2, Color("#dfc9a3"))
	draw_line(Vector2(x, y - 28 * scale), Vector2(x, y + 2), tint, 6 * scale)
	draw_line(Vector2(x, y - 20 * scale), Vector2(x + 16 * facing * scale, y - 10 * scale), tint, 4 * scale)
	draw_line(Vector2(x, y - 19 * scale), Vector2(x - 13 * facing * scale, y - 6 * scale), tint, 4 * scale)
	draw_line(Vector2(x, y + 2), Vector2(x + 12 * facing * scale + stride, y + 22 * scale), tint, 5 * scale)
	draw_line(Vector2(x, y + 2), Vector2(x - 10 * facing * scale - stride, y + 22 * scale), tint, 5 * scale)
	if kind == "archer":
		draw_arc(Vector2(x + 18 * facing * scale, y - 16 * scale), 12 * scale, -1.2, 1.2, 16, GOLD, 2)
	else:
		draw_line(Vector2(x + 18 * facing * scale, y - 10 * scale), Vector2(x + 31 * facing * scale, y - 33 * scale), GOLD, 3)
	_draw_bar(x - 19 * scale, y - 62 * scale, 38 * scale, 4, float(unit["hp"]) / float(unit["max_hp"]), GREEN if allied else RED)


func _draw_bar(x: float, y: float, width: float, height: float, ratio: float, tint: Color) -> void:
	_panel(x, y, width, height, Color("#101722"))
	_panel(x, y, width * clampf(ratio, 0.0, 1.0), height, tint)


func _draw_medal(x: float, y: float, tint: Color) -> void:
	draw_circle(Vector2(x, y), 51, Color("#101925"))
	draw_circle(Vector2(x, y), 41, tint)
	draw_circle(Vector2(x, y), 28, Color("#253348"))
	draw_colored_polygon(PackedVector2Array([Vector2(x, y - 19), Vector2(x + 19, y + 17), Vector2(x, y + 10), Vector2(x - 19, y + 17)]), tint)


func _panel(x: float, y: float, width: float, height: float, color: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(11)
	draw_style_box(box, Rect2(x, y, width, height))


func _outline(x: float, y: float, width: float, height: float, color: Color, line_width: float) -> void:
	draw_rect(Rect2(x, y, width, height), color, false, line_width)


func _button(text: String, x: float, y: float, width: float, height: float, color: Color, text_color: Color, font_size: int = 17) -> void:
	_panel(x, y, width, height, color)
	_label(text, x + width / 2.0, y + height / 2.0 + font_size * 0.34, font_size, text_color, HORIZONTAL_ALIGNMENT_CENTER, width - 12)


func _label(text: String, x: float, baseline: float, font_size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> void:
	var draw_x := x
	var draw_align := align
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		if width > 0.0:
			draw_x -= width / 2.0
		else:
			draw_x -= ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x / 2.0
			draw_align = HORIZONTAL_ALIGNMENT_LEFT
	draw_string(ThemeDB.fallback_font, Vector2(draw_x, baseline), text, draw_align, width, font_size, color)


func _level_position(level: int) -> Vector2:
	var index := level - 1
	return Vector2(165 + (index % 4) * 268, 310 if index < 4 else 450)


func _input(event: InputEvent) -> void:
	var pressed := false
	var position := Vector2.ZERO
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pressed = true
		position = get_global_transform_with_canvas().affine_inverse() * event.position
	elif event is InputEventScreenTouch and event.pressed:
		pressed = true
		position = get_global_transform_with_canvas().affine_inverse() * event.position
	if pressed:
		_handle_tap(position)


func _handle_tap(point: Vector2) -> void:
	var x := point.x
	var y := point.y
	if _inside(x, y, 430, 42, 150, 48):
		_toggle_music()
		return
	if state == "menu":
		if _inside(x, y, 465, 354, 350, 66):
			state = "map"
		elif _inside(x, y, 465, 435, 350, 58):
			state = "shop"
	elif state == "map":
		if _inside(x, y, 48, 42, 110, 50):
			state = "menu"
		elif _inside(x, y, 906, 612, 280, 62):
			_start_battle()
		else:
			for i in range(8):
				var p := _level_position(i + 1)
				if _inside(x, y, p.x - 97, p.y - 51, 194, 108):
					if i + 1 <= unlocked_level:
						selected_level = i + 1
					else:
						_show_toast("Bu maydonni ochish uchun avvalgi jangda g'alaba qiling.")
					return
			if secret_unlocked and _inside(x, y, 983, 437, 194, 108):
				selected_level = 9
	elif state == "shop":
		if _inside(x, y, 48, 42, 110, 50):
			state = "menu"
			promo_input.hide()
		elif _inside(x, y, 865, 552, 137, 48):
			_redeem_promo(promo_input.text)
		else:
			var keys := ["blade", "fort", "income", "crystal"]
			for i in range(4):
				var x0 := 63 + i * 306
				if _inside(x, y, x0, 388, 230, 46):
					if keys[i] == "crystal":
						_buy_crystal_cache()
					else:
						_buy_upgrade(keys[i])
					return
	elif state == "battle":
		if paused:
			if _inside(x, y, 520, 330, 240, 56):
				paused = false
			elif _inside(x, y, 520, 401, 240, 52):
				paused = false
				state = "map"
			return
		if _inside(x, y, 1121, 647, 112, 45):
			paused = true
		elif _inside(x, y, 42, 664, 124, 32):
			_deploy("sword")
		elif _inside(x, y, 175, 664, 138, 32):
			_deploy("archer")
		elif _inside(x, y, 322, 664, 134, 32):
			_deploy("giant")
		elif _inside(x, y, 520, 664, 150, 32):
			_fortify()
		elif _inside(x, y, 682, 664, 142, 32):
			_speed_up()
	elif state == "result":
		if _inside(x, y, 460, 484, 170, 48):
			state = "map"
		elif _inside(x, y, 650, 484, 170, 48):
			_start_battle()
	if state == "shop":
		promo_input.show()
	queue_redraw()


func _inside(px: float, py: float, x: float, y: float, width: float, height: float) -> bool:
	return px >= x and px <= x + width and py >= y and py <= y + height


func _toggle_music() -> void:
	music_on = not music_on
	if music_on:
		music_player.play()
	else:
		music_player.stop()
	_save_progress()
	queue_redraw()


func _on_music_finished() -> void:
	if music_on and is_instance_valid(music_player):
		music_player.play()


func _start_battle() -> void:
	units.clear()
	battle_gold = 999999999.0 if infinite_gold else 520.0 + float(upgrades["income"]) * 60.0
	ally_base_hp = 700.0 + float(upgrades["fort"]) * 120.0
	enemy_base_max = 700.0 + float(selected_level - 1) * 125.0 + (380.0 if selected_level == 9 else 0.0)
	enemy_base_hp = enemy_base_max
	spawn_clock = 2.2
	battle_clock = 0.0
	shield_time = 0.0
	paused = false
	state = "battle"
	promo_input.hide()


func _update_battle(delta: float) -> void:
	battle_clock += delta
	battle_gold += delta * (12.0 + float(upgrades["income"]) * 4.0)
	spawn_clock += delta
	if spawn_clock > maxf(2.1, 5.8 - float(selected_level) * 0.25):
		spawn_clock = 0.0
		var enemy_kind := "sword"
		if selected_level >= 3 and randi() % 3 == 0:
			enemy_kind = "archer"
		elif selected_level >= 5 and randi() % 4 == 0:
			enemy_kind = "giant"
		_add_unit("enemy", enemy_kind)
	if shield_time > 0.0:
		shield_time = maxf(0.0, shield_time - delta)
	for i in range(units.size() - 1, -1, -1):
		var unit: Dictionary = units[i]
		unit["cooldown"] = maxf(0.0, float(unit["cooldown"]) - delta)
		var target_index := _find_target(unit)
		if target_index >= 0:
			var target: Dictionary = units[target_index]
			if float(unit["cooldown"]) <= 0.0:
				var strength := 19.0 + float(upgrades["blade"]) * 4.0 + float(player_level - 1) * 2.0
				if unit["kind"] == "giant":
					strength *= 2.1
				if unit["kind"] == "archer":
					strength *= 0.8
				target["hp"] = float(target["hp"]) - strength
				unit["cooldown"] = 0.85 if unit["kind"] == "giant" else 0.72
			unit["x"] = float(unit["x"]) + float(unit["team_dir"]) * delta * 3.0
		else:
			unit["x"] = float(unit["x"]) + float(unit["team_dir"]) * float(unit["speed"]) * delta
		if float(unit["hp"]) <= 0.0:
			if unit["team"] == "ally":
				battle_gold += 20.0
			units.remove_at(i)
			continue
		if unit["team"] == "ally" and float(unit["x"]) >= 1090.0:
			enemy_base_hp -= 25.0 if unit["kind"] != "giant" else 55.0
			units.remove_at(i)
		elif unit["team"] == "enemy" and float(unit["x"]) <= 190.0:
			ally_base_hp -= (0.0 if shield_time > 0.0 else 25.0 if unit["kind"] != "giant" else 50.0)
			units.remove_at(i)
	if enemy_base_hp <= 0.0:
		_finish_battle(true)
	elif ally_base_hp <= 0.0:
		_finish_battle(false)


func _find_target(unit: Dictionary) -> int:
	var best := -1
	var nearest := float(unit["reach"])
	for i in range(units.size()):
		var other: Dictionary = units[i]
		if other["team"] == unit["team"]:
			continue
		var distance := absf(float(other["x"]) - float(unit["x"]))
		if distance < nearest:
			nearest = distance
			best = i
	return best


func _add_unit(team: String, kind: String) -> void:
	var allied := team == "ally"
	var x := 190.0 if allied else 1090.0
	var hp := 110.0
	var speed := 49.0
	var reach := 70.0
	if kind == "archer":
		hp = 78.0
		speed = 34.0
		reach = 210.0
	elif kind == "giant":
		hp = 270.0
		speed = 23.0
		reach = 86.0
	units.append({"team": team, "team_dir": 1.0 if allied else -1.0, "kind": kind, "x": x, "hp": hp, "max_hp": hp, "speed": speed, "reach": reach, "cooldown": 0.2})


func _deploy(kind: String) -> void:
	var cost := 90 if kind == "sword" else 130 if kind == "archer" else 220
	if not infinite_gold and battle_gold < cost:
		_show_toast("Jang uchun oltin yetarli emas.")
		return
	if not infinite_gold:
		battle_gold -= cost
	_add_unit("ally", kind)


func _fortify() -> void:
	if not infinite_gold and battle_gold < 100.0:
		_show_toast("Jang uchun oltin yetarli emas.")
		return
	if not infinite_gold:
		battle_gold -= 100.0
	ally_base_hp = minf(_ally_base_max(), ally_base_hp + 155.0)
	shield_time = 5.0


func _speed_up() -> void:
	if not infinite_gold and battle_gold < 60.0:
		_show_toast("Jang uchun oltin yetarli emas.")
		return
	if not infinite_gold:
		battle_gold -= 60.0
	for unit in units:
		if unit["team"] == "ally":
			unit["speed"] = minf(float(unit["speed"]) * 1.55, 90.0)
	_show_toast("Qo'shin tez oldinga yurmoqda!")


func _ally_base_max() -> float:
	return 700.0 + float(upgrades["fort"]) * 120.0


func _finish_battle(won: bool) -> void:
	last_outcome = "victory" if won else "defeat"
	if won:
		gold += 250 + selected_level * 75
		crystals += 5 + int(selected_level / 3)
		wins += 1
		player_level = mini(50, player_level + 1)
		if selected_level < 8:
			unlocked_level = maxi(unlocked_level, selected_level + 1)
	_save_progress()
	state = "result"


func _buy_upgrade(kind: String) -> void:
	var level: int = int(upgrades[kind])
	if level >= 5:
		_show_toast("Bu kuchaytirish eng yuqori darajada.")
		return
	var cost := 180 + level * 150 if kind == "blade" else 220 + level * 170 if kind == "fort" else 200 + level * 160
	if not infinite_gold and gold < cost:
		_show_toast("Oltin olish uchun kampaniya janglarida g'alaba qozoning.")
		return
	if not infinite_gold:
		gold -= cost
	upgrades[kind] = level + 1
	_save_progress()
	_show_toast("Kuchaytirish xarid qilindi.")


func _buy_crystal_cache() -> void:
	if infinite_gold:
		_show_toast("Oltin allaqachon cheksiz.")
		return
	if crystals < 20:
		_show_toast("Yoriq sandig'i uchun 20 ta kristall kerak.")
		return
	crystals -= 20
	gold += 450
	_save_progress()
	_show_toast("Yoriq sandig'i ochildi.  +450 oltin")


func _redeem_promo(code: String = "") -> void:
	if code.strip_edges().to_upper() == "DIYORBEK":
		secret_unlocked = true
		promo_redeemed = true
		infinite_gold = true
		player_level += 10
		unlocked_level = 8
		upgrades["blade"] = maxi(int(upgrades["blade"]), 2)
		upgrades["fort"] = maxi(int(upgrades["fort"]), 2)
		upgrades["income"] = maxi(int(upgrades["income"]), 2)
		gold += 300
		crystals += 15
		selected_level = 9
		_save_progress()
		_show_toast("Daraja +10! Barcha maydonlar ochildi. Oltin cheksiz!")
		promo_input.clear()
	else:
		_show_toast("Promo kod topilmadi.")


func _show_toast(message: String) -> void:
	toast = message
	toast_time = 2.8


func _load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	gold = int(parsed.get("gold", gold))
	crystals = int(parsed.get("crystals", crystals))
	unlocked_level = int(parsed.get("unlocked_level", unlocked_level))
	wins = int(parsed.get("wins", wins))
	secret_unlocked = bool(parsed.get("secret_unlocked", secret_unlocked))
	music_on = bool(parsed.get("music_on", music_on))
	promo_redeemed = bool(parsed.get("promo_redeemed", promo_redeemed))
	player_level = int(parsed.get("player_level", player_level))
	infinite_gold = bool(parsed.get("infinite_gold", infinite_gold))
	var saved_upgrades = parsed.get("upgrades", {})
	if typeof(saved_upgrades) == TYPE_DICTIONARY:
		for key in upgrades.keys():
			upgrades[key] = int(saved_upgrades.get(key, 0))
	if promo_redeemed and not infinite_gold:
		infinite_gold = true
		player_level = maxi(player_level, 11)
		unlocked_level = maxi(unlocked_level, 8)
		upgrades["blade"] = maxi(int(upgrades["blade"]), 2)
		upgrades["fort"] = maxi(int(upgrades["fort"]), 2)
		upgrades["income"] = maxi(int(upgrades["income"]), 2)
		_save_progress()


func _save_progress() -> void:
	var data := {
		"gold": gold,
		"crystals": crystals,
		"unlocked_level": unlocked_level,
		"wins": wins,
		"player_level": player_level,
		"secret_unlocked": secret_unlocked,
		"promo_redeemed": promo_redeemed,
		"infinite_gold": infinite_gold,
		"music_on": music_on,
		"upgrades": upgrades
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

