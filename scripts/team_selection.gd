extends Control

const NAVY := Color("#07152D")
const PANEL := Color("#10294B")
const BLUE := Color("#1477E8")
const GOLD := Color("#FFC928")
var selected_team := "MUMBAI INDIANS"
var status_label: Label
var mi_button: Button
var rcb_button: Button

func _ready() -> void:
	_build_screen()

func _build_screen() -> void:
	var bg := ColorRect.new()
	bg.color = NAVY
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 22)
	root.add_theme_constant_override("margin_left", 56)
	root.add_theme_constant_override("margin_right", 56)
	root.add_theme_constant_override("margin_top", 36)
	root.add_theme_constant_override("margin_bottom", 32)
	add_child(root)

	var top := HBoxContainer.new()
	root.add_child(top)
	var back := Button.new()
	back.text = "‹  BACK"
	back.custom_minimum_size = Vector2(130, 46)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	top.add_child(back)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var brand := Label.new()
	brand.text = "JESUS TYSON  •  IPL 2026"
	brand.add_theme_color_override("font_color", GOLD)
	brand.add_theme_font_size_override("font_size", 18)
	top.add_child(brand)

	var heading := Label.new()
	heading.text = "SELECT YOUR TEAM"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color.WHITE)
	heading.add_theme_font_size_override("font_size", 38)
	root.add_child(heading)

	var sub := Label.new()
	sub.text = "CHOOSE YOUR SIDE TO BEGIN THE MATCH"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color("#A9BED8"))
	sub.add_theme_font_size_override("font_size", 15)
	root.add_child(sub)

	var cards := HBoxContainer.new()
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	cards.add_theme_constant_override("separation", 34)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(cards)

	mi_button = _team_card("MUMBAI INDIANS", "MI", "BLUE • GOLD", Color("#0756B8"))
	rcb_button = _team_card("ROYAL CHALLENGERS BENGALURU", "RCB", "RED • GOLD", Color("#8E1825"))
	cards.add_child(mi_button)
	cards.add_child(rcb_button)
	_refresh_selection()

	status_label = Label.new()
	status_label.text = "YOUR TEAM: MUMBAI INDIANS"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", GOLD)
	status_label.add_theme_font_size_override("font_size", 18)
	root.add_child(status_label)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(bottom)
	var continue_button := Button.new()
	continue_button.text = "CONTINUE  →"
	continue_button.custom_minimum_size = Vector2(250, 58)
	continue_button.add_theme_font_size_override("font_size", 20)
	continue_button.pressed.connect(_continue_selection)
	bottom.add_child(continue_button)

func _team_card(team_name: String, short_name: String, colors: String, accent: Color) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(440, 300)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.text = short_name + "\n\n" + team_name + "\n" + colors + "\n\nSELECT TEAM"
	button.add_theme_font_size_override("font_size", 23)
	button.add_theme_color_override("font_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL
	normal.border_color = accent
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(18)
	normal.content_margin_left = 22
	normal.content_margin_right = 22
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = accent.darkened(0.35)
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(func():
		selected_team = team_name
		_refresh_selection()
	)
	return button

func _refresh_selection() -> void:
	if mi_button == null or rcb_button == null:
		return
	mi_button.modulate = Color.WHITE if selected_team == "MUMBAI INDIANS" else Color(0.58, 0.64, 0.74)
	rcb_button.modulate = Color.WHITE if selected_team == "ROYAL CHALLENGERS BENGALURU" else Color(0.58, 0.64, 0.74)
	if is_instance_valid(status_label):
		status_label.text = "YOUR TEAM: " + selected_team

func _continue_selection() -> void:
	status_label.text = selected_team + " SELECTED  •  MATCH SETUP IS THE NEXT DEVELOPMENT STEP"
