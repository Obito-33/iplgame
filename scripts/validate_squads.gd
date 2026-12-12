extends SceneTree

const DATABASE_PATH := "res://data/ipl_2027_squads.json"
const EXPECTED_TEAMS := 10
const EXPECTED_PLAYERS := 247

func _initialize() -> void:
	call_deferred("_validate_database")

func _validate_database() -> void:
	if not FileAccess.file_exists(DATABASE_PATH):
		push_error("Squad database file is missing: " + DATABASE_PATH)
		quit(1)
		return

	var file := FileAccess.open(DATABASE_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not open squad database.")
		quit(1)
		return

	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Squad database contains invalid JSON.")
		quit(1)
		return

	var teams: Array = parsed.get("teams", [])
	var seen := {}
	var total := 0
	var errors := 0
	var role_count := 0
	var role_source_count := 0
	var number_count := 0
	var number_source_count := 0
	var style_count := 0
	var style_source_count := 0
	var profile_count := 0
	var complete_profile_count := 0
	var profile_source_count := 0
	var stats_count := 0
	var stats_source_count := 0
	var photo_count := 0
	var photo_source_count := 0

	print("JESUS TYSON 2027 - SQUAD DATABASE CHECK")
	for team in teams:
		if typeof(team) != TYPE_DICTIONARY:
			push_error("A team entry is not an object.")
			errors += 1
			continue

		var short_name := str(team.get("short_name", "UNKNOWN"))
		var players: Array = team.get("players", [])
		print(short_name + ": " + str(players.size()) + " players")
		if players.size() < 24 or players.size() > 25:
			push_error(short_name + " must contain 24-25 players; found " + str(players.size()))
			errors += 1

		for player in players:
			total += 1
			if typeof(player) != TYPE_DICTIONARY:
				push_error(short_name + " contains an invalid player entry.")
				errors += 1
				continue

			var player_name := str(player.get("name", "")).strip_edges()
			if player_name.is_empty():
				push_error(short_name + " contains a player with no name.")
				errors += 1
			elif seen.has(player_name.to_lower()):
				push_error("Duplicate player name: " + player_name)
				errors += 1
			else:
				seen[player_name.to_lower()] = true

			if not ["retained", "bought", "possible"].has(str(player.get("roster_status", ""))):
				push_error("Invalid roster status for " + player_name)
				errors += 1

			if not player.has("profile") or typeof(player.get("profile")) != TYPE_DICTIONARY:
				push_error("Profile schema missing for " + player_name)
				errors += 1
				continue
			if not player.has("career_stats") or typeof(player.get("career_stats")) != TYPE_DICTIONARY:
				push_error("Career stats schema missing for " + player_name)
				errors += 1
				continue
			if not player.has("ratings") or typeof(player.get("ratings")) != TYPE_DICTIONARY:
				push_error("Ratings schema missing for " + player_name)
				errors += 1
				continue

			var profile: Dictionary = player.get("profile", {})
			var stats: Dictionary = player.get("career_stats", {})
			var role := str(player.get("role", ""))
			var number = player.get("jersey_number", null)
			var has_styles := not str(profile.get("batting_style", "")).is_empty() and not str(profile.get("bowling_style", "")).is_empty()
			var has_profile := not str(profile.get("nationality", "")).is_empty() and not str(profile.get("date_of_birth", "")).is_empty() and profile.get("height_cm", null) != null
			var has_stats := stats.get("matches", null) != null and stats.get("runs", null) != null and stats.get("wickets", null) != null
			var photo_url := str(player.get("photo_url", ""))
			var photo_path := str(player.get("photo", ""))

			if not role.is_empty():
				role_count += 1
				if str(player.get("role_source_url", "")).is_empty():
					push_error("Role source missing for " + player_name)
					errors += 1
				else:
					role_source_count += 1
			if number != null:
				var numeric_number := float(number)
				if typeof(number) not in [TYPE_INT, TYPE_FLOAT] or not is_equal_approx(numeric_number, round(numeric_number)) or numeric_number < 0.0 or numeric_number > 999.0:
					push_error("Invalid jersey number for " + player_name)
					errors += 1
				else:
					number_count += 1
					if str(player.get("jersey_number_source", "")).is_empty():
						push_error("Jersey number source missing for " + player_name)
						errors += 1
					else:
						number_source_count += 1
			if has_styles:
				style_count += 1
				if str(player.get("profile_style_source", "")).is_empty():
					push_error("Batting/bowling style source missing for " + player_name)
					errors += 1
				else:
					style_source_count += 1
			var has_any_profile := not str(profile.get("nationality", "")).is_empty() or not str(profile.get("date_of_birth", "")).is_empty() or profile.get("height_cm", null) != null
			if has_any_profile:
				profile_count += 1
				if str(player.get("profile_source_url", "")).is_empty():
					push_error("Biography source missing for " + player_name)
					errors += 1
				else:
					profile_source_count += 1
			if has_profile:
				complete_profile_count += 1
			if has_stats:
				stats_count += 1
				if str(player.get("career_stats_source_url", "")).is_empty():
					push_error("Career statistics source missing for " + player_name)
					errors += 1
				else:
					stats_source_count += 1
			if not photo_url.is_empty() or not photo_path.is_empty():
				photo_count += 1
				if str(player.get("photo_source_url", "")).is_empty() and str(player.get("photo_credit", "")).is_empty():
					push_error("Photo attribution missing for " + player_name)
					errors += 1
				else:
					photo_source_count += 1
				if not photo_url.is_empty() and not photo_url.begins_with("https://"):
					push_error("Photo URL must use HTTPS for " + player_name)
					errors += 1

	if teams.size() != EXPECTED_TEAMS:
		push_error("Expected " + str(EXPECTED_TEAMS) + " teams, found " + str(teams.size()))
		errors += 1
	if total != EXPECTED_PLAYERS:
		push_error("Expected " + str(EXPECTED_PLAYERS) + " players, found " + str(total))
		errors += 1

	print("TOTAL PLAYERS: " + str(total))
	print("ROLES / SOURCES: " + str(role_count) + "/" + str(role_source_count))
	print("JERSEY NUMBERS / SOURCES: " + str(number_count) + "/" + str(number_source_count))
	print("BATTING + BOWLING STYLES / SOURCES: " + str(style_count) + "/" + str(style_source_count))
	print("BIO DETAILS / SOURCES: " + str(profile_count) + "/" + str(profile_source_count))
	print("COMPLETE BIO PROFILES: " + str(complete_profile_count) + "/" + str(total))
	print("CAREER STATS / SOURCES: " + str(stats_count) + "/" + str(stats_source_count))
	print("PLAYER PHOTOS / ATTRIBUTION: " + str(photo_count) + "/" + str(photo_source_count))
	print("VALIDATION ERRORS: " + str(errors))
	quit(1 if errors > 0 else 0)
