extends Control

const NAVY := Color("#07152D")
const PANEL := Color("#10294B")
const GOLD := Color("#FFC928")

const TEAMS := [
	{"name": "CHENNAI SUPER KINGS", "short": "CSK", "colors": "YELLOW • BLUE", "accent": Color("#F5C400")},
	{"name": "DELHI CAPITALS", "short": "DC", "colors": "BLUE • RED", "accent": Color("#1767B2")},
	{"name": "GUJARAT TITANS", "short": "GT", "colors": "NAVY • BLUE", "accent": Color("#4A8CCB")},
	{"name": "KOLKATA KNIGHT RIDERS", "short": "KKR", "colors": "PURPLE • GOLD", "accent": Color("#713A91")},
	{"name": "LUCKNOW SUPER GIANTS", "short": "LSG", "colors": "BLUE • ORANGE", "accent": Color("#25A9D6")},
	{"name": "MUMBAI INDIANS", "short": "MI", "colors": "BLUE • GOLD", "accent": Color("#1477E8")},
	{"name": "PUNJAB KINGS", "short": "PBKS", "colors": "RED • SILVER", "accent": Color("#D62839")},
	{"name": "RAJASTHAN ROYALS", "short": "RR", "colors": "PINK • BLUE", "accent": Color("#E65B9A")},
	{"name": "ROYAL CHALLENGERS BENGALURU", "short": "RCB", "colors": "RED • GOLD", "accent": Color("#C62836")},
	{"name": "SUNRISERS HYDERABAD", "short": "SRH", "colors": "ORANGE • BLACK", "accent": Color("#F07822")}
]

var selected_team := "MUMBAI INDIANS"
var status_label: Label
var team_buttons: Array[Button] = []

func _ready() -> void:
	_build_screen()

func _build_screen() -> void:
	var bg := ColorRect.new()
	bg.color = NAVY
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 38)
	margin.add_theme_constant_override("margin_right", 38)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var top := HBoxContainer.new()
	root.add_child(top)
	var back := Button.new()
	back.text = "‹  BACK"
	back.custom_minimum_size = Vector2(120, 42)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	top.add_child(back)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)

	var brand := Label.new()
	brand.text = "JESUS TYSON  •  IPL 2026"
	brand.add_theme_color_override("font_color", GOLD)
	brand.add_theme_font_size_override("font_size", 17)
	top.add_child(brand)

	var heading := Label.new()
	heading.text = "SELECT YOUR TEAM"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color.WHITE)
	heading.add_theme_font_size_override("font_size", 34)
	root.add_child(heading)

	var sub := Label.new()
	sub.text = "10 FRANCHISES  •  CHOOSE YOUR SIDE"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color("#A9BED8"))
	sub.add_theme_font_size_override("font_size", 13)
	root.add_child(sub)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	root.add_child(grid)

	for team in TEAMS:
		var team_name: String = team["name"]
		var button := _team_card(team)
		button.pressed.connect(func(): _select_team(team_name))
		team_buttons.append(button)
		grid.add_child(button)

	status_label = Label.new()
	status_label.text = "YOUR TEAM: " + selected_team
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", GOLD)
	status_label.add_theme_font_size_override("font_size", 17)
	root.add_child(status_label)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(bottom)

	var continue_button := Button.new()
	continue_button.text = "CONTINUE  →"
	continue_button.custom_minimum_size = Vector2(230, 48)
	continue_button.add_theme_font_size_override("font_size", 18)
	continue_button.pressed.connect(_continue_selection)
	bottom.add_child(continue_button)

	_refresh_selection()

func _team_card(team: Dictionary) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(218, 190)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.text = ""
	button.add_theme_color_override("font_color", Color.WHITE)

	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL
	normal.border_color = team["accent"]
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	normal.content_margin_left = 8
	normal.content_margin_right = 8
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	button.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = team["accent"].darkened(0.55)
	hover.border_color = team["accent"].lightened(0.25)
	button.add_theme_stylebox_override("hover", hover)

	var selected_style := normal.duplicate() as StyleBoxFlat
	selected_style.bg_color = team["accent"].darkened(0.38)
	selected_style.border_color = team["accent"].lightened(0.3)
	button.add_theme_stylebox_override("pressed", selected_style)

	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_theme_constant_override("separation", 5)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(content)

	var badge_holder := CenterContainer.new()
	badge_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	badge_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(badge_holder)

	var badge := Label.new()
	badge.text = team["short"]
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.custom_minimum_size = Vector2(76, 76)
	badge.add_theme_font_size_override("font_size", 25)
	badge.add_theme_color_override("font_color", Color.WHITE)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = team["accent"]
	badge_style.set_corner_radius_all(38)
	badge_style.set_border_width_all(3)
	badge_style.border_color = Color.WHITE
	badge.add_theme_stylebox_override("normal", badge_style)
	badge_holder.add_child(badge)

	var name_label := Label.new()
	name_label.text = team["name"]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(name_label)

	var colors_label := Label.new()
	colors_label.text = team["colors"]
	colors_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colors_label.add_theme_font_size_override("font_size", 11)
	colors_label.add_theme_color_override("font_color", team["accent"].lightened(0.35))
	colors_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(colors_label)

	var select_label := Label.new()
	select_label.text = "SELECT TEAM"
	select_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	select_label.add_theme_font_size_override("font_size", 10)
	select_label.add_theme_color_override("font_color", Color("#B8C7DA"))
	select_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(select_label)

	return button

func _select_team(team_name: String) -> void:
	selected_team = team_name
	_refresh_selection()

func _refresh_selection() -> void:
	for i in range(team_buttons.size()):
		var team_name: String = TEAMS[i]["name"]
		team_buttons[i].modulate = Color.WHITE if team_name == selected_team else Color(0.68, 0.73, 0.82)
	if is_instance_valid(status_label):
		status_label.text = "YOUR TEAM: " + selected_team

func _continue_selection() -> void:
	status_label.text = selected_team + " SELECTED  •  MATCH SETUP IS THE NEXT DEVELOPMENT STEP"
