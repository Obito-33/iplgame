extends SceneTree

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	root.set_meta("selected_team_short", "MI")
	root.set_meta("selected_team_name", "MUMBAI INDIANS")
	var packed = load("res://scenes/team_participation.tscn")
	if packed == null:
		push_error("Could not load team participation scene.")
		quit(1)
		return
	var screen = packed.instantiate()
	root.add_child(screen)
	await process_frame

	screen.name_input.text = "Member One"
	screen.call("_add_participant")
	screen.name_input.text = "Member Two"
	screen.call("_add_participant")
	screen.name_input.text = "Member Three"
	screen.call("_add_participant")
	if screen.participants.size() != 3:
		push_error("Participant registration did not add three members.")
		quit(1)
		return
	screen.call("_on_option_selected", 1)
	screen.call("_on_match_changed", 2.0)
	screen.call("_refresh_assignment")
	if not screen.assignment_label.text.contains("Overs 1–10") or not screen.assignment_label.text.contains("Overs 11–20"):
		push_error("Shared 10-over assignment preview is missing.")
		quit(1)
		return
	screen.call("_on_option_selected", 2)
	screen.call("_refresh_assignment")
	if not screen.assignment_label.text.contains("Full batting") or not screen.assignment_label.text.contains("Full bowling"):
		push_error("Separate batting/bowling assignment preview is missing.")
		quit(1)
		return
	screen.call("_on_option_selected", 0)
	screen.call("_refresh_assignment")
	if not screen.assignment_label.text.contains("complete match"):
		push_error("Full match rotation preview is missing.")
		quit(1)
		return
	screen.call("_save_team_setup")
	if not FileAccess.file_exists("user://team_participation.json"):
		push_error("Team participation setup was not saved locally.")
		quit(1)
		return
	var saved_file := FileAccess.open("user://team_participation.json", FileAccess.READ)
	var saved_data = JSON.parse_string(saved_file.get_as_text()) if saved_file != null else null
	if typeof(saved_data) != TYPE_DICTIONARY or not saved_data.get("teams", {}).has("MI"):
		push_error("Saved team participation data could not be reloaded.")
		quit(1)
		return

	print("TEAM PARTICIPATION LOGIC CHECK PASSED")
	screen.queue_free()
	quit(0)
