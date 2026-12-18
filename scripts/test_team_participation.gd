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

	if not screen.add_button.disabled or not screen.option_select.disabled:
		push_error("All team editing controls must start locked.")
		quit(1)
		return

	# Wrong PIN must not unlock controls.
	screen.owner_pin_salt = "test-salt"
	screen.owner_pin_hash = screen.call("_hash_owner_pin", "1234")
	screen.pin_input.text = "9999"
	screen.call("_handle_owner_access")
	if screen.assignments_unlocked or not screen.add_button.disabled:
		push_error("Wrong owner PIN unlocked team editing.")
		quit(1)
		return

	# Correct PIN unlocks all setup controls.
	screen.pin_input.text = "1234"
	screen.call("_handle_owner_access")
	if not screen.assignments_unlocked or screen.add_button.disabled or screen.option_select.disabled:
		push_error("Correct owner PIN did not unlock all setup controls.")
		quit(1)
		return

	# Empty names and case-insensitive duplicates must be rejected.
	screen.name_input.text = "   "
	screen.call("_add_participant")
	if not screen.participants.is_empty():
		push_error("Blank participant name was accepted.")
		quit(1)
		return
	screen.name_input.text = "Member One"
	screen.call("_add_participant")
	screen.name_input.text = " member one "
	screen.call("_add_participant")
	if screen.participants.size() != 1:
		push_error("Case-insensitive duplicate participant was accepted.")
		quit(1)
		return
	for member_name in ["Member Two", "Member Three", "Member Four", "Member Five", "Member Six"]:
		screen.name_input.text = member_name
		screen.call("_add_participant")
	if screen.participants.size() != 6:
		push_error("Six participant registration failed.")
		quit(1)
		return
	screen.name_input.text = "Member Seven"
	screen.call("_add_participant")
	if screen.participants.size() != 6:
		push_error("The six-member maximum was not enforced.")
		quit(1)
		return
	screen.call("_remove_participant", 5)
	if screen.participants.size() != 5:
		push_error("Participant removal failed.")
		quit(1)
		return
	screen.name_input.text = "Member Six"
	screen.call("_add_participant")
	if screen.participants.size() != 6:
		push_error("Participant re-registration after removal failed.")
		quit(1)
		return

	# Option 2: selected pair rotates together on the next match.
	screen.call("_on_option_selected", 1)
	screen.shared_first_select.select(5)
	screen.call("_on_assignment_changed", "shared_first", 5)
	screen.shared_second_select.select(1)
	screen.call("_on_assignment_changed", "shared_second", 1)
	screen.call("_on_match_changed", 2.0)
	screen.call("_refresh_assignment")
	if not screen.assignment_label.text.contains("Overs 1–10 (batting + bowling): Member One") or not screen.assignment_label.text.contains("Overs 11–20 (batting + bowling): Member Three"):
		push_error("Option 2 automatic match-to-match rotation failed.")
		quit(1)
		return

	# Option 3: set Match 1, choose the initial role players, then verify automatic rotation.
	screen.call("_on_match_changed", 1.0)
	screen.call("_on_option_selected", 2)
	screen.batting_select.select(4)
	screen.call("_on_assignment_changed", "batting", 4)
	screen.bowling_select.select(5)
	screen.call("_on_assignment_changed", "bowling", 5)
	screen.call("_on_match_changed", 1.0)
	screen.call("_refresh_assignment")
	if not screen.assignment_label.text.contains("Full match batting: Member Five") or not screen.assignment_label.text.contains("Full match bowling: Member Six"):
		push_error("Option 3 batting/bowling assignment preview failed.")
		quit(1)
		return
	screen.call("_on_match_changed", 2.0)
	screen.call("_refresh_assignment")
	if not screen.assignment_label.text.contains("Full match batting: Member Six") or not screen.assignment_label.text.contains("Full match bowling: Member One"):
		push_error("Option 3 automatic match-to-match rotation failed.")
		quit(1)
		return

	# Option 1 exposes a dedicated player selector and rotates from that chosen base.
	screen.call("_on_match_changed", 1.0)
	screen.call("_on_option_selected", 0)
	if screen.full_match_select.item_count != 6 or screen.full_match_select.disabled:
		push_error("Option 1 full-match player selector is missing or disabled after owner unlock.")
		quit(1)
		return
	screen.full_match_select.select(0)
	screen.call("_on_assignment_changed", "full_match", 0)
	screen.call("_on_match_changed", 1.0)
	screen.call("_refresh_assignment")
	if not screen.assignment_label.text.contains("Full match player: Member One"):
		push_error("Option 1 selected player was not assigned to Match 1.")
		quit(1)
		return
	screen.call("_on_match_changed", 2.0)
	screen.call("_refresh_assignment")
	if not screen.assignment_label.text.contains("Full match player: Member Two"):
		push_error("Option 1 full-match player did not rotate to Match 2.")
		quit(1)
		return

	# Save, reload, and verify the team-specific record.
	screen.call("_save_team_setup")
	if not FileAccess.file_exists("user://team_participation.json"):
		push_error("Team participation setup was not saved locally.")
		quit(1)
		return
	screen.participants.clear()
	screen.call("_load_team_setup")
	if screen.participants.size() != 6 or screen.selected_option != 0 or screen.match_number != 2:
		push_error("Saved team participation setup did not reload correctly.")
		quit(1)
		return

	# Lock must disable every edit surface and preserve the saved data.
	screen.call("_handle_owner_access")
	if screen.assignments_unlocked or not screen.add_button.disabled or not screen.option_select.disabled or not screen.save_button.disabled:
		push_error("LOCK EDIT did not lock all team setup controls.")
		quit(1)
		return
	var locked_count: int = int(screen.participants.size())
	screen.name_input.text = "Blocked Member"
	screen.call("_add_participant")
	if screen.participants.size() != locked_count:
		push_error("A participant was added while the owner lock was active.")
		quit(1)
		return

	# Another franchise must not inherit MI participants.
	screen.team_short = "GT"
	screen.participants.clear()
	screen.call("_load_team_setup")
	if not screen.participants.is_empty():
		push_error("Team participation data leaked between franchises.")
		quit(1)
		return

	print("TEAM PARTICIPATION FULL REGRESSION CHECK PASSED")
	screen.queue_free()
	quit(0)
