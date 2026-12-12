extends Control

const GOLD := Color("#FFC928")
const NAVY := Color("#07152D")
const PANEL := Color("#10294B")

var feature_title := "GAME MODE"
var feature_description := ""
var status_label: Label

func _ready() -> void:
	feature_title = str(get_tree().root.get_meta("feature_title", "GAME MODE"))
	feature_description = str(get_tree().root.get_meta("feature_description", "This section is being prepared."))
	_build_screen()

func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = NAVY
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 32)
	margin.add_theme_constant_override("margin_bottom", 32)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 22)
	margin.add_child(layout)

	var brand := Label.new()
	brand.text = "JESUS TYSON 2027  •  GAME CENTER"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_color_override("font_color", GOLD)
	brand.add_theme_font_size_override("font_size", 16)
	layout.add_child(brand)

	var heading := Label.new()
	heading.text = feature_title
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color.WHITE)
	heading.add_theme_font_size_override("font_size", 38)
	layout.add_child(heading)

	var description := Label.new()
	description.text = feature_description
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_color_override("font_color", Color("#B8C7DA"))
	description.add_theme_font_size_override("font_size", 17)
	description.custom_minimum_size = Vector2(620, 0)
	description.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_child(description)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 150)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = Color("#52657D")
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	panel.add_theme_stylebox_override("panel", style)
	layout.add_child(panel)

	var panel_text := Label.new()
	panel_text.text = "This menu is now connected and opens correctly. The full gameplay system for this section has not been built yet. No fake match data or online features are shown."
	panel_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	panel_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_text.add_theme_color_override("font_color", Color("#E5ECF5"))
	panel_text.add_theme_font_size_override("font_size", 15)
	panel.add_child(panel_text)

	status_label = Label.new()
	status_label.text = "MODULE STATUS  •  FOUNDATION PENDING"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", GOLD)
	layout.add_child(status_label)

	var back := Button.new()
	back.text = "‹  BACK TO MAIN MENU"
	back.custom_minimum_size = Vector2(250, 52)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	layout.add_child(back)
