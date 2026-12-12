extends SceneTree

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	root.set_meta("selected_team_name", "MUMBAI INDIANS")
	root.set_meta("selected_team_short", "MI")

	var packed_scene = load("res://scenes/team_selection.tscn")
	if packed_scene == null:
		push_error("Could not load team selection scene.")
		quit(1)
		return

	var first_scene = packed_scene.instantiate()
	root.add_child(first_scene)
	await process_frame

	first_scene.call("_select_team", "CHENNAI SUPER KINGS")
	if str(root.get_meta("selected_team_name", "")) != "CHENNAI SUPER KINGS":
		push_error("Selected team name was not persisted.")
		quit(1)
		return
	if str(root.get_meta("selected_team_short", "")) != "CSK":
		push_error("Selected team short code was not persisted.")
		quit(1)
		return

	first_scene.queue_free()
	await process_frame

	var returned_scene = packed_scene.instantiate()
	root.add_child(returned_scene)
	await process_frame

	if str(returned_scene.get("selected_team")) != "CHENNAI SUPER KINGS":
		push_error("Team selection did not survive returning to the team screen.")
		quit(1)
		return

	returned_scene.call("_show_jersey_preview")
	await process_frame
	if str(returned_scene.get("selected_team")) != "CHENNAI SUPER KINGS":
		push_error("Jersey preview lost the selected team.")
		quit(1)
		return

	print("TEAM SELECTION PERSISTENCE CHECK PASSED")
	returned_scene.queue_free()
	quit(0)
