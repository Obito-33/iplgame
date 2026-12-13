extends Control

const NAVY := Color("#07152D")
const PANEL := Color("#10294B")
const GOLD := Color("#FFC928")
const SAVE_PATH := "user://team_participation.json"
const OPTIONS := ["FULL_MATCH_ROTATION", "SHARED_10_OVERS", "SEPARATE_BATTING_BOWLING"]
const OPTION_LABELS := [
	"OPTION 1 — INDIVIDUAL FULL MATCH",
	"OPTION 2 — SHARED BATTING & BOWLING (10 OVERS EACH)",
	"OPTION 3 — SEPARATE BATTING & BOWLING"
]

var team_short := "MI"
var team_name := "MUMBAI INDIANS"
var participants: Array[String] = []
var selected_option := 0
var match_number := 1
var name_input: LineEdit
var participant_list: VBoxContainer
var option_select: OptionButton
var match_spin: SpinBox
var assignment_label: Label
var status_label: Label
var add_button: Button
var save_button: Button

func _ready() -> void:
	team_short = str(get_tree().root.get_meta("selected_team_short", "MI"))
	team_name = str(get_tree().root.get_meta("selected_team_name", "MUMBAI INDIANS"))
	_load_team_setup()
	_build_ui()
	_refresh_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = NAVY
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 38)
	margin.add_theme_constant_override("margin_right", 38)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var top := HBoxContainer.new()
	root.add_child(top)
	var back := Button.new()
	back.text = "‹  BACK TO PLAYER SQUAD"
	back.custom_minimum_size = Vector2(205, 42)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/player_squad.tscn"))
	top.add_child(back)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var brand := Label.new()
	brand.text = "JESUSTYSON  •  IPL 2027"
	brand.add_theme_color_override("font_color", GOLD)
	brand.add_theme_font_size_override("font_size", 17)
	top.add_child(brand)

	var heading := Label.new()
	heading.text = team_name + "  •  TEAM PARTICIPATION"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color.WHITE)
	heading.add_theme_font_size_override("font_size", 29)
	root.add_child(heading)

	var subtitle := Label.new()
	subtitle.text = "REGISTER 1–5 MEMBERS • CHOOSE HOW YOUR TEAM PLAYS"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", Color("#A9BED8"))
	root.add_child(subtitle)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	root.add_child(body)

	var left := PanelContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left_style := StyleBoxFlat.new()
	left_style.bg_color = PANEL
	left_style.set_corner_radius_all(14)
	left_style.content_margin_left = 18
	left_style.content_margin_right = 18
	left_style.content_margin_top = 16
	left_style.content_margin_bottom = 16
	left.add_theme_stylebox_override("panel", left_style)
	body.add_child(left)

	var left_box := VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 10)
	left.add_child(left_box)
	var members_heading := Label.new()
	members_heading.text = "TEAM MEMBERS  •  MAXIMUM 5"
	members_heading.add_theme_color_override("font_color", GOLD)
	members_heading.add_theme_font_size_override("font_size", 18)
	left_box.add_child(members_heading)

	name_input = LineEdit.new()
	name_input.placeholder_text = "Enter participant name..."
	name_input.custom_minimum_size = Vector2(0, 42)
	name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_box.add_child(name_input)

	add_button = Button.new()
	add_button.text = "+ ADD PARTICIPANT"
	add_button.custom_minimum_size = Vector2(0, 42)
	add_button.pressed.connect(_add_participant)
	left_box.add_child(add_button)

	var member_scroll := ScrollContainer.new()
	member_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	member_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_box.add_child(member_scroll)
	participant_list = VBoxContainer.new()
	participant_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	participant_list.add_theme_constant_override("separation", 7)
	member_scroll.add_child(participant_list)

	var right := PanelContainer.new()
	right.custom_minimum_size = Vector2(490, 0)
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var right_style := left_style.duplicate() as StyleBoxFlat
	right.add_theme_stylebox_override("panel", right_style)
	body.add_child(right)

	var right_box := VBoxContainer.new()
	right_box.add_theme_constant_override("separation", 12)
	right.add_child(right_box)

	var options_heading := Label.new()
	options_heading.text = "PLAYING FORMAT"
	options_heading.add_theme_color_override("font_color", GOLD)
	options_heading.add_theme_font_size_override("font_size", 18)
	right_box.add_child(options_heading)

	option_select = OptionButton.new()
	option_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for label in OPTION_LABELS:
		option_select.add_item(label)
	option_select.select(selected_option)
	option_select.item_selected.connect(_on_option_selected)
	right_box.add_child(option_select)

	var match_row := HBoxContainer.new()
	right_box.add_child(match_row)
	var match_label := Label.new()
	match_label.text = "MATCH NUMBER"
	match_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	match_row.add_child(match_label)
	match_spin = SpinBox.new()
	match_spin.min_value = 1
	match_spin.max_value = 999
	match_spin.step = 1
	match_spin.value = match_number
	match_spin.value_changed.connect(_on_match_changed)
	match_row.add_child(match_spin)

	var assignment_heading := Label.new()
	assignment_heading.text = "MATCH ASSIGNMENT PREVIEW"
	assignment_heading.add_theme_color_override("font_color", GOLD)
	assignment_heading.add_theme_font_size_override("font_size", 18)
	right_box.add_child(assignment_heading)

	assignment_label = Label.new()
	assignment_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	assignment_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	assignment_label.add_theme_color_override("font_color", Color("#D8E4F2"))
	right_box.add_child(assignment_label)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", GOLD)
	root.add_child(status_label)

	save_button = Button.new()
	save_button.text = "SAVE TEAM PARTICIPATION  ✓"
	save_button.custom_minimum_size = Vector2(300, 48)
	save_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	save_button.pressed.connect(_save_team_setup)
	root.add_child(save_button)

func _load_team_setup() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var teams: Dictionary = parsed.get("teams", {})
	var setup: Dictionary = teams.get(team_short, {})
	var loaded_names = setup.get("participants", [])
	for value in loaded_names:
		var clean := str(value).strip_edges()
		if not clean.is_empty() and not participants.has(clean) and participants.size() < 5:
			participants.append(clean)
	selected_option = clampi(int(setup.get("playing_option", 0)), 0, 2)
	match_number = maxi(1, int(setup.get("match_number", 1)))

func _add_participant() -> void:
	var clean := name_input.text.strip_edges()
	if clean.is_empty():
		status_label.text = "Enter a participant name first."
		return
	if participants.size() >= 5:
		status_label.text = "Maximum 5 participants allowed for each team."
		return
	for existing in participants:
		if existing.to_lower() == clean.to_lower():
			status_label.text = "This participant is already registered."
			return
	participants.append(clean)
	name_input.clear()
	_refresh_ui()
	status_label.text = "Participant added. Remember to save your setup."

func _remove_participant(index: int) -> void:
	if index < 0 or index >= participants.size():
		return
	participants.remove_at(index)
	_refresh_ui()
	status_label.text = "Participant removed. Save to keep this change."

func _on_option_selected(index: int) -> void:
	selected_option = clampi(index, 0, 2)
	_refresh_assignment()

func _on_match_changed(value: float) -> void:
	match_number = maxi(1, int(value))
	_refresh_assignment()

func _refresh_ui() -> void:
	if not is_instance_valid(participant_list):
		return
	for child in participant_list.get_children():
		child.queue_free()
	for i in range(participants.size()):
		var row := HBoxContainer.new()
		var member := Label.new()
		member.text = str(i + 1) + ".  " + participants[i]
		member.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(member)
		var remove := Button.new()
		remove.text = "REMOVE"
		remove.pressed.connect(_remove_participant.bind(i))
		row.add_child(remove)
		participant_list.add_child(row)
	if is_instance_valid(add_button):
		add_button.disabled = participants.size() >= 5
	if is_instance_valid(option_select):
		option_select.select(selected_option)
	if is_instance_valid(match_spin):
		match_spin.value = match_number
	_refresh_assignment()

func _refresh_assignment() -> void:
	if not is_instance_valid(assignment_label):
		return
	if participants.is_empty():
		assignment_label.text = "Add participants to see who will play this match."
		return
	var first_index := (match_number - 1) % participants.size()
	var lines: Array[String] = []
	if selected_option == 0:
		lines.append("FULL MATCH PLAYER")
		lines.append(participants[first_index] + " plays the complete match.")
		lines.append("Other members rotate into later match numbers.")
	elif participants.size() < 2:
		lines.append("This option needs at least 2 registered participants.")
	else:
		var second_index := (first_index + 1) % participants.size()
		var first_name := participants[first_index]
		var second_name := participants[second_index]
		if selected_option == 1:
			lines.append("SHARED BATTTING & BOWLING")
			lines.append("Overs 1–10: " + first_name)
			lines.append("Overs 11–20: " + second_name)
			lines.append("The same split applies to batting and bowling.")
		else:
			lines.append("SEPARATE BATTING & BOWLING")
			lines.append("Full batting: " + first_name)
			lines.append("Full bowling: " + second_name)
			lines.append("Other members rotate into later matches.")
	assignment_label.text = "\n".join(lines)

func _save_team_setup() -> void:
	if participants.is_empty():
		status_label.text = "Register at least 1 participant before saving."
		return
	if selected_option != 0 and participants.size() < 2:
		status_label.text = "Options 2 and 3 need at least 2 participants."
		return
	var teams: Dictionary = {}
	if FileAccess.file_exists(SAVE_PATH):
		var existing_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if existing_file != null:
			var existing_data = JSON.parse_string(existing_file.get_as_text())
			if typeof(existing_data) == TYPE_DICTIONARY:
				teams = existing_data.get("teams", {})
	teams[team_short] = {
		"team_name": team_name,
		"participants": participants.duplicate(),
		"playing_option": selected_option,
		"playing_option_id": OPTIONS[selected_option],
		"match_number": match_number
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		status_label.text = "Could not save team setup. Check device storage."
		return
	file.store_string(JSON.stringify({"version": 1, "teams": teams}, "\t"))
	file.close()
	get_tree().root.set_meta("team_participation_setup_" + team_short, teams[team_short])
	status_label.text = "Saved! " + str(participants.size()) + " participant(s) registered for " + team_short + "."

