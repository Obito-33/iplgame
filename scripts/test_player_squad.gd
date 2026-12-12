extends SceneTree

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	root.set_meta("selected_team_short", "MI")
	root.set_meta("selected_team_name", "MUMBAI INDIANS")

	var packed_scene = load("res://scenes/player_squad.tscn")
	if packed_scene == null:
		push_error("Could not load player squad scene.")
		quit(1)
		return

	var squad = packed_scene.instantiate()
	root.add_child(squad)
	await process_frame

	if squad.all_players.size() != 25:
		push_error("MI squad should contain 25 players; found " + str(squad.all_players.size()))
		quit(1)
		return

	var player: Dictionary = squad.all_players[0].duplicate(true)
	player.erase("photo_url")
	player.erase("photo")
	squad.call("_select_player", player)
	await process_frame

	if str(squad.selected_player.get("name", "")) != str(player.get("name", "")):
		push_error("Selected player state did not update.")
		quit(1)
		return
	if squad.jersey_name.text != str(player.get("name", "")).to_upper():
		push_error("Jersey preview name did not update.")
		quit(1)
		return
	if squad.jersey_number.text != str(player.get("jersey_number", "--")):
		push_error("Jersey preview number did not update.")
		quit(1)
		return
	if not squad.selected_info.text.contains("Career:"):
		push_error("Player profile details were not rendered.")
		quit(1)
		return

	squad.call("_set_filter", "retained")
	if not squad.count_label.text.begins_with("16 PLAYERS SHOWN"):
		push_error("Retained filter should show 16 official MI players; got: " + squad.count_label.text)
		quit(1)
		return
	squad.call("_set_filter", "unconfirmed")
	if not squad.count_label.text.begins_with("9 PLAYERS SHOWN"):
		push_error("Unconfirmed filter should show 9 MI candidates; got: " + squad.count_label.text)
		quit(1)
		return
	squad.call("_set_filter", "all")
	if not squad.count_label.text.begins_with("25 PLAYERS SHOWN"):
		push_error("All filter should show all 25 MI records; got: " + squad.count_label.text)
		quit(1)
		return

	print("PLAYER SQUAD INTERACTION CHECK PASSED")
	squad.queue_free()
	quit(0)
