extends Control

const NAVY := Color("#07152D")
const PANEL := Color("#10294B")
const GOLD := Color("#FFC928")
const SAVE_PATH := "user://team_participation.json"
const OWNER_PIN_PATH := "user://owner_access.json"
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
var pin_input: LineEdit
var unlock_button: Button
var full_match_select: OptionButton
var shared_first_select: OptionButton
var shared_second_select: OptionButton
var batting_select: OptionButton
var bowling_select: OptionButton
var assignments_unlocked := false
var owner_pin_salt := ""
var owner_pin_hash := ""
var full_match_player := ""
var shared_first_player := ""
var shared_second_player := ""
var batting_player := ""
var bowling_player := ""

func _ready() -> void:
	team_short = str(get_tree().root.get_meta("selected_team_short", "MI"))
	team_name = str(get_tree().root.get_meta("selected_team_name", "MUMBAI INDIANS"))
	_load_team_setup()
	_load_owner_pin()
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
	subtitle.text = "REGISTER 1–6 MEMBERS • CHOOSE HOW YOUR TEAM PLAYS"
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
	members_heading.text = "TEAM MEMBERS  •  MAXIMUM 6"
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

	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	right.add_child(right_scroll)

	var right_box := VBoxContainer.new()
	right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_box.add_theme_constant_override("separation", 12)
	right_scroll.add_child(right_box)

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

	var pin_row := HBoxContainer.new()
	var pin_title := Label.new()
	pin_title.text = "OWNER PIN"
	pin_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pin_row.add_child(pin_title)
	pin_input = LineEdit.new()
	pin_input.placeholder_text = "Create owner PIN (4+ digits)" if owner_pin_hash.is_empty() else "Enter owner PIN"
	pin_input.secret = true
	pin_input.custom_minimum_size = Vector2(130, 38)
	pin_row.add_child(pin_input)
	unlock_button = Button.new()
	unlock_button.text = "SET OWNER PIN" if owner_pin_hash.is_empty() else "UNLOCK EDIT"
	unlock_button.pressed.connect(_handle_owner_access)
	pin_row.add_child(unlock_button)
	right_box.add_child(pin_row)

	var full_match_title := Label.new()
	full_match_title.text = "OPTION 1 — FULL MATCH PLAYER"
	full_match_title.add_theme_color_override("font_color", GOLD)
	right_box.add_child(full_match_title)
	full_match_select = OptionButton.new()
	full_match_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	full_match_select.item_selected.connect(func(index: int): _on_assignment_changed("full_match", index))
	right_box.add_child(full_match_select)

	var shared_label := Label.new()
	shared_label.text = "OPTION 2 — OVERS ASSIGNMENT"
	shared_label.add_theme_color_override("font_color", GOLD)
	right_box.add_child(shared_label)
	var shared_first_title := Label.new()
	shared_first_title.text = "OVERS 1–10 PLAYER"
	right_box.add_child(shared_first_title)
	shared_first_select = OptionButton.new()
	shared_first_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shared_first_select.item_selected.connect(func(index: int): _on_assignment_changed("shared_first", index))
	right_box.add_child(shared_first_select)
	var shared_second_title := Label.new()
	shared_second_title.text = "OVERS 11–20 PLAYER"
	right_box.add_child(shared_second_title)
	shared_second_select = OptionButton.new()
	shared_second_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shared_second_select.item_selected.connect(func(index: int): _on_assignment_changed("shared_second", index))
	right_box.add_child(shared_second_select)

	var separate_label := Label.new()
	separate_label.text = "OPTION 3 — ROLE ASSIGNMENT"
	separate_label.add_theme_color_override("font_color", GOLD)
	right_box.add_child(separate_label)
	var batting_title := Label.new()
	batting_title.text = "FULL MATCH BATTING PLAYER"
	right_box.add_child(batting_title)
	batting_select = OptionButton.new()
	batting_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	batting_select.item_selected.connect(func(index: int): _on_assignment_changed("batting", index))
	right_box.add_child(batting_select)
	var bowling_title := Label.new()
	bowling_title.text = "FULL MATCH BOWLING PLAYER"
	right_box.add_child(bowling_title)
	bowling_select = OptionButton.new()
	bowling_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bowling_select.item_selected.connect(func(index: int): _on_assignment_changed("bowling", index))
	right_box.add_child(bowling_select)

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

	var experience_button := Button.new()
	experience_button.text = "OPEN MATCH EXPERIENCE PREVIEW  →"
	experience_button.custom_minimum_size = Vector2(340, 44)
	experience_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	experience_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/match_experience.tscn"))
	root.add_child(experience_button)

	var start_match_button := Button.new()
	start_match_button.text = "START 3D CRICKET MATCH  🏏"
	start_match_button.custom_minimum_size = Vector2(340, 54)
	start_match_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_match_button.pressed.connect(_start_3d_match)
	root.add_child(start_match_button)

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
	full_match_player = str(setup.get("full_match_player", ""))
	shared_first_player = str(setup.get("shared_first_player", ""))
	shared_second_player = str(setup.get("shared_second_player", ""))
	batting_player = str(setup.get("batting_player", ""))
	bowling_player = str(setup.get("bowling_player", ""))
	for value in loaded_names:
		var clean := str(value).strip_edges()
		if not clean.is_empty() and not participants.has(clean) and participants.size() < 6:
			participants.append(clean)
	selected_option = clampi(int(setup.get("playing_option", 0)), 0, 2)
	match_number = maxi(1, int(setup.get("match_number", 1)))

func _add_participant() -> void:
	if not assignments_unlocked:
		status_label.text = "Unlock owner editing before changing team members."
		return
	var clean := name_input.text.strip_edges()
	if clean.is_empty():
		status_label.text = "Enter a participant name first."
		return
	if participants.size() >= 6:
		status_label.text = "Maximum 6 participants allowed for each team."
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
	if not assignments_unlocked:
		status_label.text = "Unlock owner editing before changing team members."
		return
	if index < 0 or index >= participants.size():
		return
	participants.remove_at(index)
	_refresh_ui()
	status_label.text = "Participant removed. Save to keep this change."

func _on_option_selected(index: int) -> void:
	if not assignments_unlocked:
		return
	selected_option = clampi(index, 0, 2)
	_refresh_assignment()

func _on_match_changed(value: float) -> void:
	if not assignments_unlocked:
		# SpinBox arrow buttons can still change the displayed value while
		# its text editor is non-editable. Restore the authoritative value.
		if is_instance_valid(match_spin):
			match_spin.set_value_no_signal(match_number)
		return
	match_number = maxi(1, int(value))
	_refresh_assignment_controls()
	_refresh_assignment()
	if is_instance_valid(status_label):
		status_label.text = "Preview updated for Match " + str(match_number) + "."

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
		remove.disabled = not assignments_unlocked
		row.add_child(remove)
		participant_list.add_child(row)
	if is_instance_valid(add_button):
		add_button.disabled = participants.size() >= 6 or not assignments_unlocked
	if is_instance_valid(option_select):
		option_select.select(selected_option)
	_refresh_assignment_controls()
	if is_instance_valid(match_spin):
		match_spin.value = match_number
	_refresh_assignment()
	_refresh_owner_controls()

func _refresh_assignment() -> void:
	if not is_instance_valid(assignment_label):
		return
	if participants.is_empty():
		assignment_label.text = "Add participants to see match assignments."
		return

	var lines: Array[String] = []
	lines.append("ROTATION PREVIEW — CURRENT AND NEXT MATCH")
	lines.append("")
	lines.append_array(_build_assignment_lines(match_number))
	lines.append("")
	lines.append_array(_build_assignment_lines(match_number + 1))
	assignment_label.text = "\n".join(lines)


func _build_assignment_lines(for_match: int) -> Array[String]:
	var lines: Array[String] = []
	var match_index := maxi(0, for_match - 1)
	lines.append("MATCH " + str(for_match))

	if selected_option == 0:
		var full_match_base := full_match_player if participants.has(full_match_player) else participants[0]
		lines.append("Full match player: " + _rotate_member(full_match_base, match_index))
		return lines

	if participants.size() < 2:
		lines.append("This option needs at least 2 registered participants.")
		return lines

	if selected_option == 1:
		var first_base := shared_first_player if participants.has(shared_first_player) else participants[0]
		var second_base := shared_second_player if participants.has(shared_second_player) else participants[mini(1, participants.size() - 1)]
		lines.append("Overs 1–10 (batting + bowling): " + _rotate_member(first_base, match_index))
		lines.append("Overs 11–20 (batting + bowling): " + _rotate_member(second_base, match_index))
		return lines

	var batting_base := batting_player if participants.has(batting_player) else participants[0]
	var bowling_base := bowling_player if participants.has(bowling_player) else participants[mini(1, participants.size() - 1)]
	lines.append("Full match batting: " + _rotate_member(batting_base, match_index))
	lines.append("Full match bowling: " + _rotate_member(bowling_base, match_index))
	return lines

func _rotate_member(base_name: String, offset: int) -> String:
	if participants.is_empty():
		return ""
	var base_index := participants.find(base_name)
	if base_index < 0:
		base_index = 0
	return participants[(base_index + offset) % participants.size()]

func _load_owner_pin() -> void:
	if not FileAccess.file_exists(OWNER_PIN_PATH):
		return
	var file := FileAccess.open(OWNER_PIN_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		owner_pin_salt = str(parsed.get("salt", ""))
		owner_pin_hash = str(parsed.get("hash", ""))

func _hash_owner_pin(pin: String) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update((owner_pin_salt + pin).to_utf8_buffer())
	return context.finish().hex_encode()

func _save_owner_pin() -> bool:
	var file := FileAccess.open(OWNER_PIN_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"salt": owner_pin_salt, "hash": owner_pin_hash}))
	file.close()
	return true

func _handle_owner_access() -> void:
	if assignments_unlocked:
		_lock_assignments()
		return
	var entered_pin := pin_input.text.strip_edges()
	if entered_pin.length() < 4:
		status_label.text = "Owner PIN must contain at least 4 characters."
		return
	if owner_pin_hash.is_empty():
		owner_pin_salt = str(Time.get_ticks_usec()) + "-" + str(randi())
		owner_pin_hash = _hash_owner_pin(entered_pin)
		if not _save_owner_pin():
			owner_pin_hash = ""
			owner_pin_salt = ""
			status_label.text = "Could not save owner PIN on this device."
			return
		assignments_unlocked = true
		pin_input.clear()
		pin_input.placeholder_text = "Owner edit unlocked"
		unlock_button.text = "LOCK EDIT"
		_refresh_assignment_controls()
		_refresh_owner_controls()
		status_label.text = "Owner PIN created. All team setup editing is unlocked."
		return
	if _hash_owner_pin(entered_pin) == owner_pin_hash:
		assignments_unlocked = true
		pin_input.clear()
		pin_input.placeholder_text = "Owner edit unlocked"
		unlock_button.text = "LOCK EDIT"
		_refresh_assignment_controls()
		_refresh_owner_controls()
		status_label.text = "Owner editing unlocked on this device."
	else:
		pin_input.clear()
		status_label.text = "Incorrect owner PIN."

func _lock_assignments() -> void:
	assignments_unlocked = false
	unlock_button.text = "UNLOCK EDIT"
	_refresh_assignment_controls()
	_refresh_owner_controls()
	status_label.text = "All team setup editing locked."

func _refresh_owner_controls() -> void:
	if is_instance_valid(name_input):
		name_input.editable = assignments_unlocked
		name_input.placeholder_text = "Enter participant name..." if assignments_unlocked else "Unlock owner editing to add members"
	if is_instance_valid(add_button):
		add_button.disabled = not assignments_unlocked or participants.size() >= 6
	if is_instance_valid(option_select):
		option_select.disabled = not assignments_unlocked
	if is_instance_valid(match_spin):
		match_spin.editable = assignments_unlocked
		# Block the SpinBox arrows as well as text entry while locked.
		match_spin.mouse_filter = Control.MOUSE_FILTER_STOP if assignments_unlocked else Control.MOUSE_FILTER_IGNORE
	if is_instance_valid(save_button):
		save_button.disabled = not assignments_unlocked
	if is_instance_valid(participant_list):
		for row in participant_list.get_children():
			for child in row.get_children():
				if child is Button:
					child.disabled = not assignments_unlocked

func _refresh_assignment_controls() -> void:
	if not is_instance_valid(shared_first_select) or not is_instance_valid(full_match_select):
		return
	var controls: Array[OptionButton] = [full_match_select, shared_first_select, shared_second_select, batting_select, bowling_select]
	var saved_names := [full_match_player, shared_first_player, shared_second_player, batting_player, bowling_player]
	var labels := ["FULL MATCH PLAYER", "OVERS 1–10 PLAYER", "OVERS 11–20 PLAYER", "FULL BATTING PLAYER", "FULL BOWLING PLAYER"]
	for control_index in range(controls.size()):
		var control := controls[control_index]
		control.clear()
		for member_name in participants:
			control.add_item(member_name)
		if participants.size() > 0:
			var chosen := str(saved_names[control_index])
			var base_index := participants.find(chosen)
			if base_index < 0:
				base_index = mini(control_index % participants.size(), participants.size() - 1)
			# Dropdown shows the automatically rotated member for the selected match.
			# The owner can override that match; the saved base is adjusted so later matches keep rotating.
			var selected_index := (base_index + maxi(0, match_number - 1)) % participants.size()
			control.select(selected_index)
		control.disabled = not assignments_unlocked or participants.size() < 2
		control.tooltip_text = labels[control_index] + ("" if assignments_unlocked else " — enter owner PIN to edit")

func _selected_assignment_name(control: OptionButton, saved_name: String, fallback_index: int) -> String:
	if participants.is_empty():
		return ""
	if is_instance_valid(control) and control.item_count > 0 and control.selected >= 0:
		return control.get_item_text(control.selected)
	if participants.has(saved_name):
		return saved_name
	return participants[fallback_index]

func _on_assignment_changed(kind: String, index: int) -> void:
	if not assignments_unlocked or index < 0 or index >= participants.size():
		return
	var chosen_index := posmod(index - maxi(0, match_number - 1), participants.size())
	var chosen_base := participants[chosen_index]
	match kind:
		"full_match": full_match_player = chosen_base
		"shared_first": shared_first_player = chosen_base
		"shared_second": shared_second_player = chosen_base
		"batting": batting_player = chosen_base
		"bowling": bowling_player = chosen_base
	_refresh_assignment()
	status_label.text = "Assignment updated. Press SAVE to keep it."

func _save_team_setup() -> void:
	if not assignments_unlocked:
		status_label.text = "Unlock owner editing before saving changes."
		return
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
		"match_number": match_number,
		"full_match_player": full_match_player,
		"shared_first_player": shared_first_player,
		"shared_second_player": shared_second_player,
		"batting_player": batting_player,
		"bowling_player": bowling_player
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		status_label.text = "Could not save team setup. Check device storage."
		return
	file.store_string(JSON.stringify({"version": 1, "teams": teams}, "\t"))
	file.close()
	get_tree().root.set_meta("team_participation_setup_" + team_short, teams[team_short])
	status_label.text = "Saved! " + str(participants.size()) + " participant(s) registered for " + team_short + "."


func _start_3d_match() -> void:
	if participants.is_empty():
		status_label.text = "Register at least one participant before starting a match."
		return
	if selected_option != 0 and participants.size() < 2:
		status_label.text = "Selected playing option needs at least two participants."
		return
	var setup := {
		"team_short": team_short,
		"team_name": team_name,
		"participants": participants.duplicate(),
		"playing_option": selected_option,
		"match_number": match_number,
		"full_match_player": _selected_assignment_name(full_match_select, full_match_player, 0),
		"shared_first_player": _selected_assignment_name(shared_first_select, shared_first_player, 0),
		"shared_second_player": _selected_assignment_name(shared_second_select, shared_second_player, mini(1, participants.size() - 1)),
		"batting_player": _selected_assignment_name(batting_select, batting_player, 0),
		"bowling_player": _selected_assignment_name(bowling_select, bowling_player, mini(1, participants.size() - 1))
	}
	get_tree().root.set_meta("active_match_setup", setup)
	get_tree().root.set_meta("selected_team_short", team_short)
	get_tree().root.set_meta("selected_team_name", team_name)
	get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
