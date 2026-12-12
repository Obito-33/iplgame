extends Control

const GOLD := Color("#E8C66A")
const GOLD_BRIGHT := Color("#F7D98A")
const INK := Color("#080D17")
const PANEL := Color("#111B2B")
const MUTED := Color("#AAB7C9")
const BLUE := Color("#4D9DFF")

var status_label: Label

func _ready() -> void:
	_build_interface()
	queue_redraw()

func _draw() -> void:
	var size := get_viewport_rect().size
	# Deep night-sky gradient.
	for i in range(24):
		var t := float(i) / 23.0
		var c := INK.lerp(Color("#17283B"), t * 0.9)
		draw_rect(Rect2(0, size.y * t, size.x, size.y / 24.0 + 2.0), c)
	# Stadium glow and distant stands.
	draw_circle(Vector2(size.x * 0.76, size.y * 0.28), size.y * 0.42, Color(0.22, 0.42, 0.62, 0.10))
	draw_rect(Rect2(0, size.y * 0.54, size.x, size.y * 0.46), Color("#080C13"))
	for x in range(0, int(size.x), 42):
		var h := 28.0 + float((x * 17) % 75)
		draw_rect(Rect2(x, size.y * 0.55 - h, 28, h), Color(0.28, 0.39, 0.52, 0.22))
	# Floodlights.
	for x in [size.x * 0.12, size.x * 0.88]:
		draw_circle(Vector2(x, size.y * 0.20), 100, Color(0.55, 0.75, 1.0, 0.07))
		for n in range(4):
			draw_circle(Vector2(x + (n - 1.5) * 13, size.y * 0.20), 4, Color("#EAF4FF"))
	# Pitch horizon.
	draw_colored_polygon(PackedVector2Array([
		Vector2(size.x * 0.37, size.y * 0.69),
		Vector2(size.x * 0.63, size.y * 0.69),
		Vector2(size.x * 0.77, size.y),
		Vector2(size.x * 0.23, size.y)
	]), Color("#263B2D"))
	draw_line(Vector2(size.x * 0.37, size.y * 0.69), Vector2(size.x * 0.23, size.y), Color(0.78, 0.83, 0.72, 0.55), 2.0)

func _build_interface() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	add_child(root)

	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(0, 62)
	top.add_theme_constant_override("separation", 16)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(top)
	var top_spacer := Control.new()
	top.add_child(top_spacer)
	var edition := _label("SEASON 2026  •  THE ULTIMATE CRICKET EXPERIENCE", 12, MUTED)
	edition.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(edition)
	var top_spacer2 := Control.new()
	top.add_child(top_spacer2)
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var center := VBoxContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 12)
	root.add_child(center)

	var eyebrow := _label("WELCOME TO THE BIGGEST STAGE", 13, GOLD)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(eyebrow)

	var title := _label("JESUS TYSON", 54, Color.WHITE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	center.add_child(title)

	var subtitle := _label("IPL GAME 2026", 24, GOLD_BRIGHT)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(subtitle)

	var tagline := _label("PLAY BOLD. LEAD YOUR TEAM. OWN THE MOMENT.", 12, MUTED)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(tagline)

	var gap := Control.new()
	gap.custom_minimum_size.y = 22
	center.add_child(gap)

	var menu := GridContainer.new()
	menu.columns = 2
	menu.add_theme_constant_override("h_separation", 14)
	menu.add_theme_constant_override("v_separation", 12)
	menu.custom_minimum_size = Vector2(440, 0)
	menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center.add_child(menu)

	_add_menu_button(menu, "PLAY MATCH", "Choose teams and take the field")
	_add_menu_button(menu, "TOURNAMENT", "Build your road to the trophy")
	_add_menu_button(menu, "TEAMS & SQUADS", "Explore all ten team squads")
	_add_menu_button(menu, "FIXTURES", "View your custom match schedule")
	_add_menu_button(menu, "PLAYER HUB", "Discover player profiles and stats")
	_add_menu_button(menu, "SETTINGS", "Configure your game experience")

	status_label = _label("GAME FOUNDATION  •  EARLY DEVELOPMENT BUILD", 11, MUTED)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(status_label)

	var footer := HBoxContainer.new()
	footer.custom_minimum_size = Vector2(0, 48)
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(footer)
	var foot := _label("JESUS TYSON IPL GAME 2026     |     UNOFFICIAL FAN-MADE PROJECT", 10, Color("#75849A"))
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_child(foot)

func _label(text_value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return label

func _add_menu_button(parent: GridContainer, title_text: String, description: String) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(210, 68)
	button.text = title_text + "\n" + description
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", GOLD_BRIGHT)
	button.add_theme_color_override("font_pressed_color", GOLD)
	button.add_theme_stylebox_override("normal", _button_style(Color("#142236"), Color("#52657D")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#20344D"), GOLD))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#0C1726"), GOLD_BRIGHT))
	button.add_theme_stylebox_override("focus", _button_style(Color("#20344D"), BLUE))
	button.pressed.connect(_on_menu_pressed.bind(title_text))
	parent.add_child(button)

func _button_style(fill: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border_color
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	return style

func _on_menu_pressed(menu_name: String) -> void:
	if status_label:
		status_label.text = menu_name + "  •  MODULE COMING IN A FUTURE DEVELOPMENT STEP"
