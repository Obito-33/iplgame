extends Control

const NAVY := Color("#07152D")
const PANEL := Color("#10294B")
const GOLD := Color("#FFC928")

var team_data: Dictionary = {}
var selected_player: Dictionary = {}
var player_list: VBoxContainer
var jersey_name: Label
var jersey_number: Label
var selected_info: Label
var player_portrait: TextureRect
var portrait_fallback: Label
var count_label: Label
var search_input: LineEdit
var filter_status := "all"
var all_players: Array = []
var confirm_button: Button
var confirmed_players_by_team: Dictionary = {}

func _ready() -> void:
	_load_team()
	confirmed_players_by_team = get_tree().root.get_meta("confirmed_players_by_team", {})
	_build_screen()
	_refresh_players()
	_refresh_confirm_button()

func _load_team() -> void:
	var selected_short := str(get_tree().root.get_meta("selected_team_short", "MI"))
	var file := FileAccess.open("res://data/ipl_2027_squads.json", FileAccess.READ)
	if file == null:
		push_error("Could not open IPL squad database.")
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("IPL squad database JSON is invalid.")
		return
	for team in parsed.get("teams", []):
		if str(team.get("short_name", "")) == selected_short:
			team_data = team
			all_players = team.get("players", [])
			break
	if team_data.is_empty():
		push_warning("Selected team was not found in squad database: " + selected_short)

func _build_screen() -> void:
	var bg := ColorRect.new()
	bg.color = NAVY
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)

	var top := HBoxContainer.new()
	layout.add_child(top)
	var back := Button.new()
	back.text = "‹  BACK TO JERSEY"
	back.custom_minimum_size = Vector2(170, 42)
	back.pressed.connect(_back_to_jersey)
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
	heading.text = str(team_data.get("name", "TEAM")).to_upper() + "  •  PLAYER SQUAD"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color.WHITE)
	heading.add_theme_font_size_override("font_size", 27)
	layout.add_child(heading)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	layout.add_child(body)

	var left := PanelContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.custom_minimum_size = Vector2(570, 0)
	var left_style := StyleBoxFlat.new()
	left_style.bg_color = PANEL
	left_style.set_corner_radius_all(14)
	left.add_theme_stylebox_override("panel", left_style)
	body.add_child(left)

	var left_box := VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 9)
	left.add_child(left_box)
	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 6)
	left_box.add_child(filters)
	for item in [{"id":"all","label":"ALL"},{"id":"retained","label":"RETAINED"},{"id":"unconfirmed","label":"UNCONFIRMED"}]:
		var filter_button := Button.new()
		filter_button.text = item["label"]
		filter_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		filter_button.pressed.connect(func(): _set_filter(item["id"]))
		filters.add_child(filter_button)

	search_input = LineEdit.new()
	search_input.placeholder_text = "Search player name..."
	search_input.clear_button_enabled = true
	search_input.text_changed.connect(_on_search_changed)
	left_box.add_child(search_input)

	count_label = Label.new()
	count_label.add_theme_color_override("font_color", GOLD)
	left_box.add_child(count_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_box.add_child(scroll)
	player_list = VBoxContainer.new()
	player_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_list.add_theme_constant_override("separation", 5)
	scroll.add_child(player_list)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(360, 0)
	right.add_theme_constant_override("separation", 10)
	body.add_child(right)
	var preview_title := Label.new()
	preview_title.text = "SELECTED PLAYER • JERSEY PREVIEW"
	preview_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_title.add_theme_color_override("font_color", GOLD)
	right.add_child(preview_title)

	var jersey_panel := PanelContainer.new()
	jersey_panel.custom_minimum_size = Vector2(0, 270)
	jersey_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var jersey_style := StyleBoxFlat.new()
	jersey_style.bg_color = Color(str(team_data.get("colors", {}).get("primary", "#1477E8")))
	jersey_style.border_color = Color(str(team_data.get("colors", {}).get("secondary", "#F5C542")))
	jersey_style.set_border_width_all(4)
	jersey_style.set_corner_radius_all(24)
	jersey_panel.add_theme_stylebox_override("panel", jersey_style)
	right.add_child(jersey_panel)

	var jersey_box := VBoxContainer.new()
	jersey_box.alignment = BoxContainer.ALIGNMENT_CENTER
	jersey_box.add_theme_constant_override("separation", 15)
	jersey_panel.add_child(jersey_box)
	player_portrait = TextureRect.new()
	player_portrait.custom_minimum_size = Vector2(112, 112)
	player_portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	player_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	player_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	jersey_box.add_child(player_portrait)
	portrait_fallback = Label.new()
	portrait_fallback.text = "PLAYER"
	portrait_fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_fallback.add_theme_color_override("font_color", Color.WHITE)
	portrait_fallback.add_theme_font_size_override("font_size", 16)
	jersey_box.add_child(portrait_fallback)

	var team_code := Label.new()
	team_code.text = str(team_data.get("short_name", ""))
	team_code.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	team_code.add_theme_color_override("font_color", Color.WHITE)
	team_code.add_theme_font_size_override("font_size", 30)
	jersey_box.add_child(team_code)
	jersey_name = Label.new()
	jersey_name.text = "SELECT PLAYER"
	jersey_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	jersey_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	jersey_name.add_theme_color_override("font_color", Color.WHITE)
	jersey_name.add_theme_font_size_override("font_size", 20)
	jersey_box.add_child(jersey_name)
	jersey_number = Label.new()
	jersey_number.text = "--"
	jersey_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	jersey_number.add_theme_color_override("font_color", Color(str(team_data.get("colors", {}).get("secondary", "#F5C542"))))
	jersey_number.add_theme_font_size_override("font_size", 66)
	jersey_box.add_child(jersey_number)

	var detail_panel := PanelContainer.new()
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_panel.custom_minimum_size = Vector2(0, 150)
	var detail_style := StyleBoxFlat.new()
	detail_style.bg_color = PANEL
	detail_style.set_corner_radius_all(12)
	detail_style.content_margin_left = 12
	detail_style.content_margin_right = 12
	detail_style.content_margin_top = 10
	detail_style.content_margin_bottom = 10
	detail_panel.add_theme_stylebox_override("panel", detail_style)
	right.add_child(detail_panel)

	var detail_scroll := ScrollContainer.new()
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_panel.add_child(detail_scroll)

	selected_info = Label.new()
	selected_info.text = "Choose a player from the squad list."
	selected_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selected_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	selected_info.add_theme_color_override("font_color", Color("#B8C7DA"))
	detail_scroll.add_child(selected_info)

	confirm_button = Button.new()
	confirm_button.text = "CONFIRM PLAYER"
	confirm_button.custom_minimum_size = Vector2(0, 48)
	confirm_button.pressed.connect(_confirm_player)
	right.add_child(confirm_button)

	var participation_button := Button.new()
	participation_button.text = "TEAM PARTICIPATION SETUP  →"
	participation_button.custom_minimum_size = Vector2(0, 46)
	participation_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/team_participation.tscn"))
	right.add_child(participation_button)

func _set_filter(value: String) -> void:
	filter_status = value
	_refresh_players()

func _refresh_players() -> void:
	if not is_instance_valid(player_list):
		return
	for child in player_list.get_children():
		child.queue_free()
	var shown := 0
	for player in all_players:
		var status := str(player.get("roster_status", ""))
		if filter_status != "all" and status != filter_status:
			continue
		var query := search_input.text.strip_edges().to_lower() if is_instance_valid(search_input) else ""
		var player_name := str(player.get("name", "")).to_lower()
		if not query.is_empty() and not player_name.contains(query):
			continue
		shown += 1
		var row := Button.new()
		row.custom_minimum_size = Vector2(0, 48)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var role := str(player.get("role", ""))
		var role_text := role if not role.is_empty() else "Role not verified"
		var number_value = player.get("jersey_number", null)
		var number_text := "#" + str(number_value) if _has_verified_jersey_number(player) else "Number unverified"
		var label := str(player.get("name", "Unknown")) + "  •  " + role_text + "  •  " + number_text
		label += "     [" + status.to_upper() + "]"
		row.text = label
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.pressed.connect(func(): _select_player(player))
		player_list.add_child(row)
	count_label.text = str(shown) + " PLAYERS SHOWN  •  " + str(all_players.size()) + " TOTAL"

func _on_search_changed(_value: String) -> void:
	_refresh_players()

func _select_player(player: Dictionary) -> void:
	selected_player = player
	jersey_name.text = str(player.get("name", "PLAYER")).to_upper()
	var number = player.get("jersey_number", null)
	jersey_number.text = str(number) if _has_verified_jersey_number(player) else "--"
	var status := str(player.get("roster_status", "unknown")).to_upper()
	var role := str(player.get("role", "")).strip_edges()
	var profile: Dictionary = player.get("profile", {})
	var stats: Dictionary = player.get("career_stats", {})
	var details: Array[String] = []
	details.append(status + ("  •  " + role if not role.is_empty() else ""))
	if status == "UNCONFIRMED":
		details.append("Candidate only — not an official 2027 team member.")
	_append_detail(details, "Nationality", profile.get("nationality", null))
	_append_detail(details, "Date of birth", profile.get("date_of_birth", null))
	_append_detail(details, "Batting", profile.get("batting_style", null))
	_append_detail(details, "Bowling", profile.get("bowling_style", null))
	var height = profile.get("height_cm", null)
	if height != null and str(height).strip_edges() != "":
		details.append("Height: " + str(height) + " cm")
	var career_parts: Array[String] = []
	for stat_key in ["matches", "runs", "wickets"]:
		var stat_value = stats.get(stat_key, null)
		if stat_value != null:
			var stat_label := "matches" if stat_key == "matches" else ("runs" if stat_key == "runs" else "wickets")
			career_parts.append(str(stat_value) + " " + stat_label)
	if not career_parts.is_empty():
		details.append("Career: " + "  •  ".join(career_parts))
	var batting_average = stats.get("batting_average", null)
	var strike_rate = stats.get("strike_rate", null)
	if batting_average != null or strike_rate != null:
		var batting_details: Array[String] = []
		if batting_average != null:
			batting_details.append("Average " + str(batting_average))
		if strike_rate != null:
			batting_details.append("Strike rate " + str(strike_rate))
		details.append("Batting: " + "  •  ".join(batting_details))
	var economy = stats.get("economy", null)
	if economy != null:
		details.append("Bowling economy: " + str(economy))
	var ratings: Dictionary = player.get("ratings", {})
	var rating_parts: Array[String] = []
	for rating_key in ["batting", "bowling", "fielding"]:
		var rating_value = ratings.get(rating_key, null)
		if rating_value != null:
			rating_parts.append(rating_key.capitalize() + " " + str(rating_value))
	if not rating_parts.is_empty():
		details.append("Ratings: " + "  •  ".join(rating_parts))
	if _has_verified_jersey_number(player):
		details.append("Verified jersey number (" + str(player.get("jersey_number_season", "")) + "): " + jersey_number.text)
	var photo_available := not str(player.get("photo_url", "")).is_empty() or not str(player.get("photo", "")).is_empty()
	if photo_available:
		details.append("Player photo: listed")
	var photo_credit := str(player.get("photo_credit", "")).strip_edges()
	if not photo_credit.is_empty():
		details.append("Photo credit: " + photo_credit)
	selected_info.text = "\n".join(details)
	_refresh_confirm_button()
	_update_portrait(player)


func _append_detail(details: Array[String], label: String, value) -> void:
	if value == null:
		return
	var clean_value := str(value).strip_edges()
	if clean_value.is_empty():
		return
	details.append(label + ": " + clean_value)

func _has_verified_jersey_number(player: Dictionary) -> bool:
	var number = player.get("jersey_number", null)
	var source := str(player.get("jersey_number_source", "")).strip_edges()
	return number != null and not str(number).is_empty() and not source.is_empty()

func _refresh_confirm_button() -> void:
	if not is_instance_valid(confirm_button):
		return
	if selected_player.is_empty():
		confirm_button.text = "CONFIRM PLAYER"
		confirm_button.disabled = true
		return
	var team_short := str(team_data.get("short_name", ""))
	var team_confirmations: Dictionary = confirmed_players_by_team.get(team_short, {})
	var player_name := str(selected_player.get("name", ""))
	var is_confirmed := bool(team_confirmations.get(player_name, false))
	confirm_button.text = "PLAYER CONFIRMED ✓" if is_confirmed else "CONFIRM PLAYER"
	confirm_button.disabled = is_confirmed

func _profile_value(profile: Dictionary, key: String) -> String:
	var value = profile.get(key, "")
	return str(value) if value != null and not str(value).is_empty() else "Not verified"

func _stat_value(stats: Dictionary, key: String, suffix: String) -> String:
	var value = stats.get(key, null)
	return str(value) if value != null else "--"

func _update_portrait(player: Dictionary) -> void:
	var player_name := str(player.get("name", "Player"))
	var name_parts := player_name.split(" ", false)
	var initials := ""
	for part in name_parts:
		if not part.is_empty():
			initials += part.substr(0, 1).to_upper()
			if initials.length() >= 2:
				break
	portrait_fallback.text = initials if not initials.is_empty() else "?"
	player_portrait.texture = null
	player_portrait.visible = false
	portrait_fallback.visible = true

	var photo_path := str(player.get("photo", ""))
	if not photo_path.is_empty() and ResourceLoader.exists(photo_path):
		var texture = load(photo_path)
		if texture is Texture2D:
			player_portrait.texture = texture
			player_portrait.visible = true
			portrait_fallback.visible = false
			return

	var photo_url := str(player.get("photo_url", ""))
	if not (photo_url.begins_with("https://") or photo_url.begins_with("http://")):
		return

	# Reuse a locally cached copy so this player's portrait opens instantly next time.
	var cache_dir := "user://player_portraits"
	var cache_file := cache_dir + "/" + str(hash(photo_url)) + ".img"
	if FileAccess.file_exists(cache_file):
		var cached_bytes := FileAccess.get_file_as_bytes(cache_file)
		_apply_portrait_bytes(cached_bytes, player_name)
		return

	var request := HTTPRequest.new()
	request.timeout = 25.0
	request.max_redirects = 8
	add_child(request)
	var requested_player_name := player_name
	request.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
		request.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
			return
		if body.is_empty():
			return
		var directory := DirAccess.open("user://")
		if directory != null:
			if not directory.dir_exists("player_portraits"):
				directory.make_dir("player_portraits")
			var cache_path := cache_dir + "/" + str(hash(photo_url)) + ".img"
			var cache := FileAccess.open(cache_path, FileAccess.WRITE)
			if cache != null:
				cache.store_buffer(body)
				cache.close()
		_apply_portrait_bytes(body, requested_player_name)
	)
	var request_error := request.request(photo_url)
	if request_error != OK:
		request.queue_free()

func _apply_portrait_bytes(body: PackedByteArray, requested_player_name: String) -> void:
	if body.is_empty():
		return
	var image := Image.new()
	var image_error: int = ERR_UNAVAILABLE
	if body.size() >= 3 and body[0] == 0xFF and body[1] == 0xD8 and body[2] == 0xFF:
		image_error = image.load_jpg_from_buffer(body)
	elif body.size() >= 8 and body[0] == 0x89 and body[1] == 0x50 and body[2] == 0x4E and body[3] == 0x47:
		image_error = image.load_png_from_buffer(body)
	elif body.size() >= 12 and body[0] == 0x52 and body[1] == 0x49 and body[2] == 0x46 and body[3] == 0x46 and body[8] == 0x57 and body[9] == 0x45 and body[10] == 0x42 and body[11] == 0x50:
		image_error = image.load_webp_from_buffer(body)
	if image_error == OK and is_instance_valid(player_portrait) and str(selected_player.get("name", "")) == requested_player_name:
		player_portrait.texture = ImageTexture.create_from_image(image)
		player_portrait.visible = true
		portrait_fallback.visible = false

func _confirm_player() -> void:
	if selected_player.is_empty():
		selected_info.text = "Please select a player first."
		return
	var team_short := str(team_data.get("short_name", ""))
	var player_name := str(selected_player.get("name", ""))
	var team_confirmations: Dictionary = confirmed_players_by_team.get(team_short, {})
	if bool(team_confirmations.get(player_name, false)):
		_refresh_confirm_button()
		return
	team_confirmations[player_name] = true
	confirmed_players_by_team[team_short] = team_confirmations
	get_tree().root.set_meta("confirmed_players_by_team", confirmed_players_by_team)
	get_tree().root.set_meta("selected_player", selected_player)
	selected_info.text = player_name + " confirmed for " + team_short + "."
	_refresh_confirm_button()

func _back_to_jersey() -> void:
	get_tree().root.set_meta("return_to_jersey", true)
	get_tree().change_scene_to_file("res://scenes/team_selection.tscn")

