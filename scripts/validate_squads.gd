extends SceneTree

const DATABASE_PATH := "res://data/ipl_2027_squads.json"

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
	print("JESUS TYSON 2027 - SQUAD DATABASE CHECK")
	for team in teams:
		var short_name := str(team.get("short_name", "UNKNOWN"))
		var players: Array = team.get("players", [])
		print(short_name + ": " + str(players.size()) + " players")
		for player in players:
			total += 1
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
			if not player.has("profile") or not player.has("career_stats") or not player.has("ratings"):
				push_error("Profile schema missing for " + player_name)
				errors += 1
	print("TOTAL PLAYERS: " + str(total))
	print("VALIDATION ERRORS: " + str(errors))
	if teams.size() != 10:
		push_error("Expected 10 teams, found " + str(teams.size()))
		errors += 1
	quit(1 if errors > 0 else 0)
