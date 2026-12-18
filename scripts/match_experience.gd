extends Control

const NAVY := Color("#06142D")
const PANEL := Color("#10294B")
const GOLD := Color("#FFC928")
const CYAN := Color("#55D6FF")

var language_select: OptionButton
var commentary_label: Label
var status_label: Label
var score_label: Label
var event_label: Label
var cheer_label: Label
var fireworks_layer: Control
var dj_player: AudioStreamPlayer
var crowd_player: AudioStreamPlayer
var music_toggle: CheckButton
var commentary_toggle: CheckButton
var runs := 0
var wickets := 0
var balls := 0
var commentary_language := 0
var commentary_enabled := true
var music_enabled := false
var match_won := false
var _beat_stream: AudioStreamWAV
var _cheer_stream: AudioStreamWAV

const COMMENTARY := {
	"en": {
		"four": "FOUR! Cracked away to the boundary! What a shot!",
		"six": "SIX! That's gone all the way into the stands!",
		"win": "VICTORY! What a finish. The champions celebrate!",
		"start": "Welcome to JESUS TYSON 2027. Let the match begin!",
		"single": "One run! Good running between the wickets!",
		"wicket": "OUT! A big breakthrough. The fielding side strikes!"
	},
	"ta": {
		"four": "நான்கு ரன்கள்! எல்லைக்கோட்டுக்கு அற்புதமான ஷாட்!",
		"six": "சிக்ஸர்! பந்து மைதானத்திற்கு வெளியே பறக்கிறது!",
		"win": "வெற்றி! அற்புதமான முடிவு. சாம்பியன்கள் கொண்டாடுகிறார்கள்!",
		"start": "JESUS TYSON 2027 போட்டிக்கு உங்களை வரவேற்கிறோம்!",
		"single": "ஒரு ரன்! சிறப்பான ஓட்டம்!",
		"wicket": "அவுட்! முக்கியமான விக்கெட் வீழ்ச்சி!"
	}
}

func _ready() -> void:
	_build_ui()
	_refresh_score()
	_show_commentary("start")
	set_process(true)

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = NAVY
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_right", 34)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var top := HBoxContainer.new()
	root.add_child(top)
	var back := Button.new()
	back.text = "‹ BACK TO TEAM SETUP"
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/team_participation.tscn"))
	top.add_child(back)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var brand := Label.new()
	brand.text = "JESUS TYSON 2027  •  MATCH EXPERIENCE"
	brand.add_theme_color_override("font_color", GOLD)
	brand.add_theme_font_size_override("font_size", 18)
	top.add_child(brand)

	var heading := Label.new()
	heading.text = "STADIUM MATCH CENTER"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color.WHITE)
	heading.add_theme_font_size_override("font_size", 30)
	root.add_child(heading)

	var scoreboard := PanelContainer.new()
	scoreboard.custom_minimum_size = Vector2(0, 105)
	var score_style := StyleBoxFlat.new()
	score_style.bg_color = PANEL
	score_style.border_color = Color("#315783")
	score_style.set_border_width_all(2)
	score_style.set_corner_radius_all(16)
	scoreboard.add_theme_stylebox_override("panel", score_style)
	root.add_child(scoreboard)
	score_label = Label.new()
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	score_label.add_theme_color_override("font_color", GOLD)
	score_label.add_theme_font_size_override("font_size", 34)
	scoreboard.add_child(score_label)

	var settings := HBoxContainer.new()
	settings.alignment = BoxContainer.ALIGNMENT_CENTER
	settings.add_theme_constant_override("separation", 22)
	root.add_child(settings)
	var language_title := Label.new()
	language_title.text = "COMMENTARY"
	settings.add_child(language_title)
	language_select = OptionButton.new()
	language_select.add_item("English", 0)
	language_select.add_item("தமிழ்", 1)
	language_select.item_selected.connect(_on_language_changed)
	settings.add_child(language_select)
	commentary_toggle = CheckButton.new()
	commentary_toggle.text = "Commentary captions"
	commentary_toggle.button_pressed = true
	commentary_toggle.toggled.connect(func(value: bool): commentary_enabled = value)
	settings.add_child(commentary_toggle)
	music_toggle = CheckButton.new()
	music_toggle.text = "DJ Music"
	music_toggle.toggled.connect(_on_music_toggled)
	settings.add_child(music_toggle)

	var stage := PanelContainer.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.custom_minimum_size = Vector2(0, 230)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stage_style := StyleBoxFlat.new()
	stage_style.bg_color = Color("#0B3151")
	stage_style.set_corner_radius_all(18)
	stage.add_theme_stylebox_override("panel", stage_style)
	root.add_child(stage)
	var stage_box := VBoxContainer.new()
	stage_box.alignment = BoxContainer.ALIGNMENT_CENTER
	stage_box.add_theme_constant_override("separation", 10)
	stage.add_child(stage_box)
	event_label = Label.new()
	event_label.text = "MATCH IN PROGRESS"
	event_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	event_label.add_theme_color_override("font_color", CYAN)
	event_label.add_theme_font_size_override("font_size", 25)
	stage_box.add_child(event_label)
	cheer_label = Label.new()
	cheer_label.text = "🏏   🏟️   🏏"
	cheer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cheer_label.add_theme_font_size_override("font_size", 48)
	stage_box.add_child(cheer_label)
	commentary_label = Label.new()
	commentary_label.custom_minimum_size = Vector2(700, 54)
	commentary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	commentary_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	commentary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	commentary_label.add_theme_color_override("font_color", Color.WHITE)
	commentary_label.add_theme_font_size_override("font_size", 18)
	stage_box.add_child(commentary_label)

	var events_title := Label.new()
	events_title.text = "MATCH EVENT SIMULATOR  •  CONNECT THESE EVENTS TO GAMEPLAY"
	events_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	events_title.add_theme_color_override("font_color", GOLD)
	root.add_child(events_title)
	var events := HBoxContainer.new()
	events.alignment = BoxContainer.ALIGNMENT_CENTER
	events.add_theme_constant_override("separation", 12)
	root.add_child(events)
	_add_event_button(events, "RUNS +1", _on_single_run)
	_add_event_button(events, "BOUNDARY 4", _on_four)
	_add_event_button(events, "SIXER 6", _on_six)
	_add_event_button(events, "WICKET", _on_wicket)
	_add_event_button(events, "WIN MATCH", _on_win)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", Color("#A9BED8"))
	root.add_child(status_label)

	dj_player = AudioStreamPlayer.new()
	dj_player.stream = _make_dj_stream()
	dj_player.volume_db = -6.0
	dj_player.bus = "Master"
	dj_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dj_player)
	crowd_player = AudioStreamPlayer.new()
	crowd_player.stream = _make_crowd_stream()
	crowd_player.volume_db = -5.0
	crowd_player.bus = "Master"
	crowd_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(crowd_player)

func _add_event_button(parent: HBoxContainer, text_value: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(132, 48)
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.focus_mode = Control.FOCUS_ALL
	button.pressed.connect(callback)
	parent.add_child(button)

func _refresh_score() -> void:
	score_label.text = "JESUS TYSON XI     %d / %d     •     %d.%d OVERS" % [runs, wickets, int(balls / 6), balls % 6]

func _on_language_changed(index: int) -> void:
	commentary_language = index
	status_label.text = "Commentary language: " + ("தமிழ்" if index == 1 else "English")
	_show_commentary("start")

func _on_music_toggled(enabled: bool) -> void:
	music_enabled = enabled
	if enabled:
		if dj_player.stream == null or (dj_player.stream is AudioStreamWAV and dj_player.stream.data.is_empty()):
			status_label.text = "DJ music unavailable: audio stream could not be created."
			music_toggle.button_pressed = false
			music_enabled = false
			return
		if not dj_player.playing:
			dj_player.play(0.0)
		status_label.text = "DJ music ON • Master output • volume -6 dB"
	else:
		dj_player.stop()
		status_label.text = "DJ music muted."

func _show_commentary(event_key: String) -> void:
	if not commentary_enabled:
		commentary_label.text = "Commentary captions are off."
		return
	var locale := "ta" if commentary_language == 1 else "en"
	commentary_label.text = str(COMMENTARY[locale][event_key])

func _on_single_run() -> void:
	if match_won:
		return
	runs += 1
	balls += 1
	_refresh_score()
	event_label.text = "SINGLE!  •  +1 RUN"
	_show_commentary("single")
	status_label.text = "Single added. Score updated."

func _on_four() -> void:
	_apply_boundary(4)

func _on_six() -> void:
	_apply_boundary(6)

func _apply_boundary(value: int) -> void:
	if match_won:
		return
	runs += value
	balls += 1
	_refresh_score()
	if value == 4:
		event_label.text = "FOUR!  •  BOUNDARY CELEBRATION"
		_show_commentary("four")
		status_label.text = "FOUR! 4 runs added."
	else:
		event_label.text = "SIX!  •  SKY-HIGH CELEBRATION"
		_show_commentary("six")
		status_label.text = "SIX! 6 runs added."
	_play_crowd()
	_animate_cheer_squad(value)

func _on_wicket() -> void:
	if match_won:
		return
	wickets += 1
	balls += 1
	_refresh_score()
	event_label.text = "WICKET!  •  BATTER OUT"
	_show_commentary("wicket")
	_play_crowd()
	status_label.text = "Wicket added. Score updated."

func _on_win() -> void:
	if match_won:
		return
	match_won = true
	event_label.text = "🏆  MATCH WON!  VICTORY CELEBRATION  🏆"
	_show_commentary("win")
	_play_crowd()
	_launch_fireworks()
	status_label.text = "Victory fireworks launched! Start a new preview to reset the demo."

func _play_crowd() -> void:
	if crowd_player.playing:
		crowd_player.stop()
	crowd_player.play()

func _animate_cheer_squad(value: int) -> void:
	cheer_label.text = "💃  🎉  💃  🎊  💃" if value == 4 else "💃  ✨  💃  🏆  💃"
	var tween := create_tween().set_loops(3)
	tween.tween_property(cheer_label, "scale", Vector2(1.18, 1.18), 0.18)
	tween.tween_property(cheer_label, "scale", Vector2.ONE, 0.18)
	tween.tween_property(cheer_label, "rotation", 0.08, 0.18)
	tween.tween_property(cheer_label, "rotation", -0.08, 0.18)
	tween.tween_property(cheer_label, "rotation", 0.0, 0.18)

func _launch_fireworks() -> void:
	for burst in range(7):
		var spark := Label.new()
		spark.text = ["✦", "✧", "★", "✨"][burst % 4]
		spark.add_theme_font_size_override("font_size", randi_range(28, 54))
		spark.add_theme_color_override("font_color", [GOLD, CYAN, Color("#FF6B8A"), Color.WHITE][burst % 4])
		spark.position = Vector2(randf_range(90, size.x - 150), randf_range(100, size.y - 220))
		add_child(spark)
		var target := spark.position + Vector2(randf_range(-90, 90), randf_range(-120, 60))
		var tween := create_tween()
		tween.tween_property(spark, "position", target, 0.9)
		tween.parallel().tween_property(spark, "modulate:a", 0.0, 0.9)
		tween.tween_callback(spark.queue_free)

func _make_dj_stream() -> AudioStreamWAV:
	# Original stadium-style rhythm loop: eight beats at 120 BPM.
	var sample_rate := 22050
	var seconds := 4
	var frames := sample_rate * seconds
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var lead_notes := [220.0, 277.18, 329.63, 440.0, 329.63, 277.18, 246.94, 329.63]
	for i in range(frames):
		var t := float(i) / float(sample_rate)
		var beat_phase := fposmod(t, 0.5)
		var beat_index := int(floor(t / 0.5))
		var kick := sin(TAU * 58.0 * t) * exp(-beat_phase * 16.0) * 0.62
		var bass := sin(TAU * 55.0 * t) * 0.18
		var snare_phase := fposmod(t, 1.0)
		var snare_envelope := exp(-absf(snare_phase - 0.5) * 42.0)
		var snare := (randf_range(-1.0, 1.0) * 0.22 + sin(TAU * 190.0 * t) * 0.12) * snare_envelope
		var hat_phase := fposmod(t, 0.25)
		var hi_hat := randf_range(-1.0, 1.0) * exp(-hat_phase * 48.0) * 0.10
		var note_frequency: float = lead_notes[beat_index % lead_notes.size()]
		var lead := (sin(TAU * note_frequency * t) + 0.35 * sin(TAU * note_frequency * 2.0 * t)) * 0.10
		var sample := clampf(kick + bass + snare + hi_hat + lead, -0.92, 0.92)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	stream.data = bytes
	return stream

func _make_crowd_stream() -> AudioStreamWAV:
	var sample_rate := 22050
	var frames := sample_rate * 2
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / sample_rate
		var envelope := sin(PI * t / 2.0) * 0.28
		var noise := randf_range(-1.0, 1.0) * 0.22
		var chant := sin(TAU * 420.0 * t) * 0.12 + sin(TAU * 560.0 * t) * 0.08
		bytes.encode_s16(i * 2, int(clampf((noise + chant) * envelope, -0.8, 0.8) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	stream.data = bytes
	return stream
