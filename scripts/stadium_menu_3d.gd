extends Control

const GOLD := Color("#FFC928")
const WHITE := Color("#FFFFFF")
const BLUE := Color("#071B3D")

var status_label: Label

func _ready() -> void:
	_display_title_branding()
	_build_menu()

func _display_title_branding() -> void:
	get_window().title = "JESUS TYSON 2027"

func _build_menu() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := TextureRect.new()
	background.name = "MainMenuArtwork"
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.texture = _load_menu_artwork()
	add_child(background)

	# Branding overlay ensures the game title is visible over the existing splash art.
	var title_label := Label.new()
	title_label.name = "JesusTysonTitle"
	title_label.text = "JESUS TYSON 2027"
	title_label.position = Vector2(520, 22)
	title_label.size = Vector2(650, 54)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title_label.add_theme_font_size_override("font_size", 30)
	title_label.add_theme_color_override("font_color", GOLD)
	title_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	title_label.add_theme_constant_override("shadow_offset_x", 2)
	title_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(title_label)

	# Invisible hit areas sit over the labels already present in the artwork.
	_add_hit_button("PLAY NOW", Rect2(104, 306, 375, 69), "PLAY MATCH")
	_add_hit_button("TOURNAMENTS", Rect2(118, 386, 315, 49), "TOURNAMENTS")
	_add_hit_button("QUICK MATCH", Rect2(118, 435, 315, 49), "QUICK MATCH")
	_add_hit_button("WORLD CUP", Rect2(118, 484, 315, 49), "WORLD CUP")
	_add_hit_button("MULTIPLAYER", Rect2(118, 533, 315, 49), "MULTIPLAYER")
	_add_hit_button("CAREER MODE", Rect2(118, 582, 315, 49), "CAREER MODE")
	_add_hit_button("DAILY REWARDS", Rect2(52, 626, 110, 68), "DAILY REWARDS")
	_add_hit_button("EVENTS", Rect2(170, 626, 105, 68), "EVENTS")
	_add_hit_button("STORE", Rect2(280, 626, 105, 68), "STORE")
	_add_hit_button("MORE GAMES", Rect2(390, 626, 110, 68), "MORE GAMES")

	# Top-right controls
	_add_hit_button("SETTINGS", Rect2(1095, 8, 55, 58), "SETTINGS")
	_add_hit_button("STATISTICS", Rect2(1150, 8, 58, 58), "STATISTICS")
	_add_hit_button("EXIT", Rect2(1210, 8, 60, 58), "EXIT")

	status_label = Label.new()
	status_label.text = "WELCOME TO JESUS TYSON 2027"
	status_label.position = Vector2(520, 674)
	status_label.size = Vector2(650, 28)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", GOLD)
	status_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	status_label.add_theme_constant_override("shadow_offset_x", 1)
	status_label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(status_label)

func _add_hit_button(label_text: String, area: Rect2, action: String) -> void:
	var button := Button.new()
	button.name = label_text.replace(" ", "") + "HitArea"
	button.text = ""
	button.position = area.position
	button.size = area.size
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.0, 0.0, 0.0, 0.001)
	normal.set_corner_radius_all(12)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.12, 0.48, 0.95, 0.20)
	hover.border_color = Color(1.0, 0.79, 0.16, 0.9)
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.pressed.connect(_on_menu_action.bind(action))
	add_child(button)

func _on_menu_action(action: String) -> void:
	if action == "EXIT":
		get_tree().quit()
\telif action == "PLAY MATCH" or action == "QUICK MATCH":
		get_tree().change_scene_to_file("res://scenes/team_selection.tscn")
	elif action == "EXIT":
		get_tree().quit()
	else:
		_open_feature(action)

func _open_feature(action: String) -> void:
	var descriptions := {
		"TOURNAMENTS": "Tournament setup, league stages, playoffs and trophy progress.",
		"WORLD CUP": "International teams, World Cup groups and tournament fixtures.",
		"MULTIPLAYER": "Online rooms, player invitations and cross-device matches.",
		"CAREER MODE": "Build a player career, improve skills and track your season.",
		"DAILY REWARDS": "Daily login rewards and claim history.",
		"EVENTS": "Limited-time cricket challenges and special events.",
		"STORE": "Game cosmetics, kits and unlockable items.",
		"MORE GAMES": "More JESUS TYSON games and experiences.",
		"SETTINGS": "Game settings and accessibility options.",
		"STATISTICS": "Your match records, team statistics and career numbers."
	}
	get_tree().root.set_meta("feature_title", action)
	get_tree().root.set_meta("feature_description", str(descriptions.get(action, "This game section is being prepared.")))
	get_tree().change_scene_to_file("res://scenes/feature_hub.tscn")

func _load_menu_artwork() -> Texture2D:
	var directory := DirAccess.open("res://assets")
	if directory:
		directory.list_dir_begin()
		var filename := directory.get_next()
		while filename != "":
			if not directory.current_is_dir():
				var extension := filename.get_extension().to_lower()
				if extension in ["png", "jpg", "jpeg", "webp"]:
					var texture := load("res://assets/" + filename) as Texture2D
					if texture:
						directory.list_dir_end()
						return texture
			filename = directory.get_next()
		directory.list_dir_end()
	push_warning("No image found in res://assets. Add a PNG, JPG, or WEBP menu image.")
	return _make_fallback_texture()

func _make_fallback_texture() -> Texture2D:
	var image := Image.create(1280, 720, false, Image.FORMAT_RGBA8)
	for y in range(720):
		var t := float(y) / 720.0
		var shade := Color(0.015 + 0.01 * t, 0.035 + 0.025 * t, 0.12 + 0.12 * t, 1.0)
		for x in range(1280):
			image.set_pixel(x, y, shade)
	return ImageTexture.create_from_image(image)
