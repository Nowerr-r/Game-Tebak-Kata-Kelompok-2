extends Control

const COLOR_BLUE = Color("#2563EB")
const COLOR_CREAM = Color("#FFF8E7")
const COLOR_YELLOW = Color("#FBBF24")
const COLOR_GREEN = Color("#15803D")
const COLOR_RED = Color("#B91C1C")
const COLOR_DARK = Color("#1F2937")
const MENU_MUSIC = preload("res://Audio/cozy_puzzle_title_bpm95.ogg")
const GAME_MUSIC = preload("res://Audio/cozy_puzzle_in-game_2_bpm90.ogg")
const CLEAR_JINGLE = preload("res://Audio/ogg_Cozy Puzzle Jingle & Result/Cozy Puzzle Clear (Jingle).ogg")
const CLEAR_MUSIC = preload("res://Audio/ogg_Cozy Puzzle Jingle & Result/Cozy Puzzle Clear (Loop)_BPM85.ogg")
const FAILURE_JINGLE = preload("res://Audio/ogg_Cozy Puzzle Jingle & Result/Cozy Puzzle Failure (Jingle).ogg")
const FAILURE_MUSIC = preload("res://Audio/ogg_Cozy Puzzle Jingle & Result/Cozy Puzzle Failure (Loop)_BPM80.ogg")

var levels = [
	{
		"name": "Level 1 - Pemula",
		"questions": [
			{"answer": "BUKU", "clue": "Lembaran berjilid yang berisi tulisan", "letters": "UKBU"},
			{"answer": "MEJA", "clue": "Perabot berkaki untuk meletakkan barang", "letters": "AEMJ"},
			{"answer": "HUJAN", "clue": "Air yang turun dari awan", "letters": "NAJHU"},
			{"answer": "PASAR", "clue": "Tempat penjual dan pembeli bertransaksi", "letters": "RSAPA"},
			{"answer": "SEPEDA", "clue": "Kendaraan roda dua yang dikayuh", "letters": "PDASEE"},
		]
	},
	{
		"name": "Level 2 - Menengah",
		"questions": [
			{"answer": "PELANGI", "clue": "Lengkung warna-warni yang muncul setelah gerimis", "letters": "GILEPAN"},
			{"answer": "KOMPAS", "clue": "Alat penunjuk arah", "letters": "SAMPOK"},
			{"answer": "JEMBATAN", "clue": "Penghubung dua tepi yang terpisah", "letters": "NATEBJMA"},
			{"answer": "TELADAN", "clue": "Sosok yang patut ditiru", "letters": "DALETAN"},
			{"answer": "MUSEUM", "clue": "Tempat menyimpan benda bersejarah", "letters": "SUMEMU"},
		]
	},
	{
		"name": "Level 3 - Lanjutan",
		"questions": [
			{"answer": "CAKRAWALA", "clue": "Garis tempat langit seolah bertemu bumi", "letters": "ALARWAKCA"},
			{"answer": "MERCUSUAR", "clue": "Menara pemandu kapal pada malam hari", "letters": "RUSUMCARE"},
			{"answer": "SEMBOYAN", "clue": "Kalimat singkat yang menjadi pedoman", "letters": "YAMBONES"},
			{"answer": "KHATULISTIWA", "clue": "Garis khayal yang membelah bumi utara dan selatan", "letters": "TISWAUHLAKIT"},
			{"answer": "GOTONGROYONG", "clue": "Bekerja bersama untuk kepentingan bersama (tanpa spasi)", "letters": "GOGNOGRYOOTN"},
		]
	},
	{
		"name": "Level 4 - Mahir",
		"questions": [
			{"answer": "GUNUNG", "clue": "Bentuk alam menjulang tinggi di atas wilayah sekitarnya", "letters": "NGUGUN"},
			{"answer": "SAMUDRA", "clue": "Lautan yang sangat luas", "letters": "RUSAMAD"},
			{"answer": "LENTERA", "clue": "Alat penerangan yang dibawa saat gelap", "letters": "RETANEL"},
			{"answer": "NUSANTARA", "clue": "Sebutan bagi wilayah kepulauan Indonesia", "letters": "TARANUSAN"},
			{"answer": "KEBUDAYAAN", "clue": "Hasil cipta, rasa, dan karsa manusia", "letters": "YAAKNEUBAD"},
		]
	}
]

var state = "menu"
var current_level = 0
var question_index = 0
var lives = 3
var score = 0
var answer_slots: Array[String] = []
var letter_buttons: Array[Button] = []
var used_letter_indices: Array[int] = []
var used_letter_indices_per_slot: Array[int] = []
var hint_used = false
var completed_levels: Array[bool] = [false, false, false, false]
var correct_answers = 0
var answer_check_pending = false
var music_enabled = true
var music_player: AudioStreamPlayer
var jingle_player: AudioStreamPlayer
var result_music: AudioStreamOggVorbis
var music_toggle_button: Button

var content: VBoxContainer
var title_label: Label
var message_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	music_player = AudioStreamPlayer.new()
	music_player.name = "BackgroundMusic"
	music_player.volume_db = -14.0
	add_child(music_player)
	jingle_player = AudioStreamPlayer.new()
	jingle_player.name = "ResultJingle"
	jingle_player.volume_db = -8.0
	jingle_player.finished.connect(_play_result_music)
	add_child(jingle_player)
	_build_menu()

func _clear_screen() -> void:
	for child in get_children():
		if child == music_player or child == jingle_player:
			continue
		child.queue_free()
	await get_tree().process_frame

func _make_label(text: String, size: int = 24, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label = Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", COLOR_DARK)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

func _make_button(text: String, primary: bool = true) -> Button:
	var button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(180, 54)
	button.add_theme_font_size_override("font_size", 20)
	var base = _make_style(COLOR_BLUE if primary else Color.WHITE, COLOR_BLUE if primary else Color("#CBD5E1"))
	var hover = _make_style(Color("#1D4ED8") if primary else Color("#EFF6FF"), COLOR_BLUE)
	var pressed = _make_style(Color("#1E40AF") if primary else Color("#DBEAFE"), COLOR_BLUE)
	var disabled = _make_style(Color("#E2E8F0"), Color("#CBD5E1"))
	button.add_theme_stylebox_override("normal", base)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", Color.WHITE if primary else COLOR_DARK)
	button.add_theme_color_override("font_hover_color", Color.WHITE if primary else COLOR_BLUE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE if primary else COLOR_DARK)
	button.add_theme_color_override("font_disabled_color", Color("#64748B"))
	return button

func _make_style(background: Color, border: Color) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _add_card(position: Vector2, size: Vector2, border: Color = Color("#D6D3C8")) -> PanelContainer:
	var card = PanelContainer.new()
	card.position = position
	card.size = size
	var style = _make_style(Color("#FFFEFA"), border)
	style.set_border_width_all(2)
	style.shadow_color = Color(0.12, 0.16, 0.23, 0.10)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 5)
	card.add_theme_stylebox_override("panel", style)
	add_child(card)
	return card

func _make_hud_chip(text: String, label_name: String, width: float, accent: Color = Color("#2563EB")) -> PanelContainer:
	var chip = PanelContainer.new()
	chip.custom_minimum_size = Vector2(width, 54)
	chip.add_theme_stylebox_override("panel", _make_style(Color("#FFFEFA"), accent))
	var label = _make_label(text, 19)
	label.name = label_name
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip.add_child(label)
	return chip

func _build_menu() -> void:
	await _clear_screen()
	state = "menu"
	set_background(COLOR_CREAM)
	_play_background_music(MENU_MUSIC)

	_add_card(Vector2(300, 58), Vector2(680, 600), Color("#93C5FD"))
	content = VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	content.position = Vector2(360, 92)
	content.size = Vector2(560, 530)
	content.add_theme_constant_override("separation", 14)
	add_child(content)

	var mark = _make_label("PUZZLE KATA • SINGLE PLAYER", 15)
	mark.add_theme_color_override("font_color", COLOR_BLUE)
	content.add_child(mark)
	title_label = _make_label("MISI TEBAK KATA", 42)
	content.add_child(title_label)
	content.add_child(_make_label("Susun huruf, pecahkan petunjuk,\ndan taklukkan empat level!", 21))

	var start_button = _make_button("MULAI", true)
	start_button.pressed.connect(func(): _start_level(0))
	content.add_child(start_button)

	var level_button = _make_button("PILIH LEVEL", true)
	level_button.pressed.connect(_open_level_select)
	content.add_child(level_button)

	var exit_button = _make_button("KELUAR", false)
	exit_button.pressed.connect(func(): get_tree().quit())
	content.add_child(exit_button)

	music_toggle_button = _make_button(_music_toggle_text(), false)
	music_toggle_button.pressed.connect(_toggle_music)
	content.add_child(music_toggle_button)

	var controls = _make_label("Mouse / Ketik huruf  |  Enter: Periksa  |  Backspace: Hapus  |  F1: Hint  |  F2: Musik  |  Esc: Menu", 16)
	content.add_child(controls)

func _music_toggle_text() -> String:
	return "Musik: Aktif" if music_enabled else "Musik: Mati"

func _toggle_music() -> void:
	music_enabled = not music_enabled
	music_player.stream_paused = not music_enabled
	jingle_player.stream_paused = not music_enabled
	if is_instance_valid(music_toggle_button):
		music_toggle_button.text = _music_toggle_text()

func _play_background_music(track: AudioStreamOggVorbis) -> void:
	jingle_player.stop()
	result_music = null
	if music_player.stream == track and music_player.playing:
		return
	track.loop = true
	music_player.stream = track
	music_player.play()
	music_player.stream_paused = not music_enabled

func _play_result_audio(won: bool) -> void:
	music_player.stop()
	result_music = CLEAR_MUSIC if won else FAILURE_MUSIC
	var jingle = CLEAR_JINGLE if won else FAILURE_JINGLE
	result_music.loop = true
	jingle_player.stream = jingle
	jingle_player.play()
	jingle_player.stream_paused = not music_enabled

func _play_result_music() -> void:
	if result_music == null or state != "result":
		return
	music_player.stream = result_music
	music_player.play()
	music_player.stream_paused = not music_enabled

func set_background(color: Color) -> void:
	var bg = ColorRect.new()
	bg.color = color
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.z_index = -1
	add_child(bg)

func _open_level_select() -> void:
	await _clear_screen()
	state = "level_select"
	set_background(COLOR_CREAM)

	_add_card(Vector2(280, 46), Vector2(720, 628), Color("#93C5FD"))
	var panel = VBoxContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(320, 72)
	panel.size = Vector2(640, 570)
	panel.add_theme_constant_override("separation", 12)
	add_child(panel)
	panel.add_child(_make_label("PILIH MISI", 36))
	panel.add_child(_make_label("Selesaikan level sebelumnya untuk membuka tantangan berikutnya.", 17))

	for i in levels.size():
		var unlocked = i == 0 or completed_levels[i - 1]
		var question_count = levels[i]["questions"].size()
		var status = "  ✓ SELESAI" if completed_levels[i] else ("  • TERKUNCI" if not unlocked else "")
		var button = _make_button("%s  |  %d teka-teki%s" % [levels[i]["name"], question_count, status], unlocked)
		button.disabled = not unlocked
		var level_index = i
		button.pressed.connect(func(): _start_level(level_index))
		panel.add_child(button)

	var menu_button = _make_button("KEMBALI", false)
	menu_button.pressed.connect(_build_menu)
	panel.add_child(menu_button)

func _start_level(index: int) -> void:
	current_level = index
	question_index = 0
	correct_answers = 0
	lives = 3
	score = 0
	_build_gameplay()

func _build_gameplay() -> void:
	await _clear_screen()
	state = "gameplay"
	answer_check_pending = false
	set_background(COLOR_CREAM)
	_play_background_music(GAME_MUSIC)

	var question = levels[current_level]["questions"][question_index]

	var hud = HBoxContainer.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	hud.position = Vector2(38, 22)
	hud.size = Vector2(1204, 58)
	hud.add_theme_constant_override("separation", 12)
	add_child(hud)

	var question_count = levels[current_level]["questions"].size()
	hud.add_child(_make_hud_chip(levels[current_level]["name"], "LevelLabel", 310, Color("#93C5FD")))
	var spacer_one = Control.new()
	spacer_one.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.add_child(spacer_one)
	hud.add_child(_make_hud_chip("Soal %d/%d" % [question_index + 1, question_count], "ProgressLabel", 180, Color("#FBBF24")))
	var spacer_two = Control.new()
	spacer_two.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.add_child(spacer_two)
	hud.add_child(_make_hud_chip("Nyawa: %d" % lives, "LivesLabel", 170, Color("#FCA5A5")))
	var spacer_three = Control.new()
	spacer_three.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.add_child(spacer_three)
	hud.add_child(_make_hud_chip("Skor: %d" % score, "ScoreLabel", 180, Color("#86EFAC")))

	_add_card(Vector2(145, 105), Vector2(990, 570), Color("#93C5FD"))
	content = VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	content.position = Vector2(195, 132)
	content.size = Vector2(890, 510)
	content.add_theme_constant_override("separation", 14)
	add_child(content)

	var clue_panel = PanelContainer.new()
	clue_panel.add_theme_stylebox_override("panel", _make_style(Color("#EFF6FF"), Color("#93C5FD")))
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	var clue_label = _make_label("PETUNJUK\n" + question["clue"], 25)
	margin.add_child(clue_label)
	clue_panel.add_child(margin)
	content.add_child(clue_panel)

	answer_slots.clear()
	used_letter_indices.clear()
	used_letter_indices_per_slot.clear()
	hint_used = false
	for i in question["answer"].length():
		answer_slots.append("")
		used_letter_indices_per_slot.append(-1)

	var answer_panel = HBoxContainer.new()
	answer_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	answer_panel.add_theme_constant_override("separation", 8)
	content.add_child(answer_panel)

	for i in question["answer"].length():
		var slot = Label.new()
		slot.name = "Slot%d" % i
		slot.text = "_"
		slot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slot.custom_minimum_size = Vector2(58, 58)
		slot.add_theme_font_size_override("font_size", 30)
		slot.add_theme_color_override("font_color", COLOR_DARK)
		slot.add_theme_stylebox_override("normal", _make_style(Color.WHITE, Color("#93C5FD")))
		answer_panel.add_child(slot)

	letter_buttons.clear()
	var letters_panel = HBoxContainer.new()
	letters_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	letters_panel.add_theme_constant_override("separation", 8)
	content.add_child(letters_panel)

	var letters = question["letters"] as String
	for i in letters.length():
		var letter = letters[i]
		var button = Button.new()
		button.text = letter
		button.custom_minimum_size = Vector2(64, 64)
		button.add_theme_font_size_override("font_size", 26)
		button.add_theme_stylebox_override("normal", _make_style(Color.WHITE, Color("#CBD5E1")))
		button.add_theme_stylebox_override("hover", _make_style(Color("#FEF3C7"), COLOR_YELLOW))
		button.add_theme_stylebox_override("pressed", _make_style(Color("#FDE68A"), Color("#D97706")))
		button.add_theme_stylebox_override("disabled", _make_style(Color("#E2E8F0"), Color("#CBD5E1")))
		button.add_theme_color_override("font_color", COLOR_DARK)
		button.add_theme_color_override("font_hover_color", COLOR_DARK)
		button.add_theme_color_override("font_disabled_color", Color("#94A3B8"))
		var letter_index = i
		button.pressed.connect(func(): _select_letter(letter_index, letter))
		letter_buttons.append(button)
		letters_panel.add_child(button)

	message_label = _make_label("Pilih huruf atau ketik dari keyboard.", 18)
	content.add_child(message_label)

	var actions = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 14)
	content.add_child(actions)

	var hint_button = _make_button("Hint (-30)", false)
	hint_button.pressed.connect(_use_hint)
	actions.add_child(hint_button)

	var delete_button = _make_button("Hapus", false)
	delete_button.pressed.connect(_delete_letter)
	actions.add_child(delete_button)

	var check_button = _make_button("Periksa", true)
	check_button.pressed.connect(_check_answer)
	actions.add_child(check_button)

	var menu_button = _make_button("Menu", false)
	menu_button.pressed.connect(_build_menu)
	actions.add_child(menu_button)

func _select_letter(index: int, letter: String) -> void:
	if state != "gameplay" or index in used_letter_indices:
		return
	for i in answer_slots.size():
		if answer_slots[i] == "":
			answer_slots[i] = letter
			used_letter_indices.append(index)
			used_letter_indices_per_slot[i] = index
			letter_buttons[index].disabled = true
			_update_answer_slots()
			return
	message_label.text = "Jawaban sudah terisi penuh."

func _delete_letter() -> void:
	if state != "gameplay":
		return
	for i in range(answer_slots.size() - 1, -1, -1):
		if answer_slots[i] != "":
			answer_slots[i] = ""
			var letter_index = used_letter_indices_per_slot[i]
			if letter_index >= 0:
				used_letter_indices.erase(letter_index)
				if letter_index < letter_buttons.size():
					letter_buttons[letter_index].disabled = false
				used_letter_indices_per_slot[i] = -1
			_update_answer_slots()
			return

func _use_hint() -> void:
	if state != "gameplay":
		return
	if hint_used:
		message_label.text = "Hint hanya dapat digunakan satu kali untuk soal ini."
		return
	var question = levels[current_level]["questions"][question_index]
	var answer = question["answer"] as String
	for i in answer_slots.size():
		if answer_slots[i] == "":
			answer_slots[i] = answer[i]
			var letters = question["letters"] as String
			for j in letters.length():
				if letters[j] == answer[i] and not j in used_letter_indices:
					used_letter_indices.append(j)
					used_letter_indices_per_slot[i] = j
					letter_buttons[j].disabled = true
					break
			hint_used = true
			score = maxi(0, score - 30)
			_update_answer_slots()
			message_label.text = "Hint digunakan. Skor dikurangi 30."
			_refresh_hud()
			return
	message_label.text = "Semua posisi sudah terisi."

func _check_answer() -> void:
	if state != "gameplay" or answer_check_pending:
		return
	var answer = "".join(answer_slots)
	var questions = levels[current_level]["questions"]
	var target = questions[question_index]["answer"]
	if answer.length() != target.length():
		message_label.text = "Jawaban belum lengkap."
		return
	answer_check_pending = true
	if answer == target:
		correct_answers += 1
		score += 100
		message_label.text = "✓ Benar! +100 poin"
		message_label.add_theme_color_override("font_color", COLOR_GREEN)
		_refresh_hud()
		await get_tree().create_timer(0.7).timeout
		if state != "gameplay":
			return
		question_index += 1
		if question_index >= questions.size():
			score += 50 * lives
			completed_levels[current_level] = true
			_show_level_result(true)
		else:
			_build_gameplay()
	else:
		lives -= 1
		message_label.text = "✗ Salah. Nyawa tersisa %d." % lives
		message_label.add_theme_color_override("font_color", COLOR_RED)
		if lives <= 0:
			await get_tree().create_timer(0.7).timeout
			if state != "gameplay":
				return
			_show_level_result(false)
		else:
			await get_tree().create_timer(0.7).timeout
			if state != "gameplay":
				return
			_reset_answer()

func _reset_answer() -> void:
	answer_check_pending = false
	answer_slots.fill("")
	used_letter_indices.clear()
	for i in used_letter_indices_per_slot.size():
		used_letter_indices_per_slot[i] = -1
	for button in letter_buttons:
		button.disabled = false
	_update_answer_slots()
	message_label.remove_theme_color_override("font_color")
	message_label.text = "Susun kembali huruf jawaban."
	_refresh_hud()

func _update_answer_slots() -> void:
	for i in answer_slots.size():
		var slot = content.find_child("Slot%d" % i, true, false)
		if slot:
			slot.text = answer_slots[i] if answer_slots[i] != "" else "_"

func _refresh_hud() -> void:
	var lives_label = find_child("LivesLabel", true, false)
	var score_label = find_child("ScoreLabel", true, false)
	if lives_label:
		lives_label.text = "Nyawa: %d" % lives
	if score_label:
		score_label.text = "Skor: %d" % score

func _show_level_result(won: bool) -> void:
	await _clear_screen()
	state = "result"
	set_background(COLOR_CREAM)
	_play_result_audio(won)

	var panel = VBoxContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(330, 145)
	panel.size = Vector2(620, 430)
	panel.add_theme_constant_override("separation", 16)
	_add_card(Vector2(300, 108), Vector2(680, 520), Color("#93C5FD"))
	add_child(panel)

	if won:
		panel.add_child(_make_label("LEVEL SELESAI!", 40))
		panel.add_child(_make_label("Skor akhir: %d" % score, 28))
		panel.add_child(_make_label("Soal benar: %d/%d" % [correct_answers, levels[current_level]["questions"].size()], 24))
		panel.add_child(_make_label("Bonus level: %d poin (sisa nyawa x 50)" % (50 * lives), 21))
	else:
		panel.add_child(_make_label("LEVEL GAGAL", 40))
		panel.add_child(_make_label("Nyawa habis. Coba lagi dari awal.", 24))
		panel.add_child(_make_label("Soal benar: %d/%d" % [correct_answers, levels[current_level]["questions"].size()], 24))
		panel.add_child(_make_label("Skor sesi: %d" % score, 28))

	var retry = _make_button("ULANGI LEVEL", false)
	retry.pressed.connect(func(): _start_level(current_level))
	panel.add_child(retry)

	if won and current_level < levels.size() - 1:
		var next = _make_button("LEVEL BERIKUTNYA", true)
		next.pressed.connect(func(): _start_level(current_level + 1))
		panel.add_child(next)

	var menu = _make_button("KEMBALI KE MENU", false)
	menu.pressed.connect(_build_menu)
	panel.add_child(menu)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed:
		return
	var key_event = event as InputEventKey
	if key_event.keycode == KEY_ESCAPE:
		_build_menu()
	elif state == "gameplay" and key_event.keycode == KEY_ENTER:
		_check_answer()
	elif state == "gameplay" and key_event.keycode == KEY_BACKSPACE:
		_delete_letter()
	elif state == "gameplay" and key_event.keycode == KEY_F1:
		_use_hint()
	elif key_event.keycode == KEY_F2:
		_toggle_music()
	elif state == "gameplay" and key_event.keycode >= KEY_A and key_event.keycode <= KEY_Z:
		var letter = char(key_event.keycode)
		var question = levels[current_level]["questions"][question_index]
		var letters = question["letters"] as String
		for i in letters.length():
			if letters[i] == letter and not i in used_letter_indices:
				_select_letter(i, letter)
				break
