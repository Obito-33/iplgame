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
	button.text = team["short"] + "\n\n" + team["name"] + "\n" + team["colors"] + "\n\nSELECT"
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color.WHITE)

	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL
	normal.border_color = team["accent"]
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	normal.content_margin_top = 12
	normal.content_margin_bottom = 12
	button.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = team["accent"].darkened(0.55)
	hover.border_color = team["accent"].lightened(0.25)
	button.add_theme_stylebox_override("hover", hover)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = team["accent"].darkened(0.35)
	button.add_theme_stylebox_override("pressed", pressed)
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
