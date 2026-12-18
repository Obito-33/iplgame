extends SceneTree

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	root.set_meta("selected_team_short", "MI")
	root.set_meta("selected_team_name", "MUMBAI INDIANS")
	root.set_meta("active_match_setup", {
		"team_short": "MI",
		"team_name": "MUMBAI INDIANS",
		"participants": ["Jamal", "Sundar"],
		"playing_option": 2,
		"match_number": 7,
		"batting_player": "Jamal",
		"bowling_player": "Sundar"
	})
	var packed = load("res://scenes/match_3d.tscn")
	if packed == null:
		push_error("Could not load 3D match scene.")
		quit(1)
		return
	var screen = packed.instantiate()
	root.add_child(screen)
	await process_frame
	if screen.match_number != 7 or screen.team_name != "MUMBAI INDIANS":
		push_error("3D match did not load the selected franchise and match number.")
		quit(1)
		return
	if not screen.status_label.text.contains("Batting: Jamal") or not screen.status_label.text.contains("Bowling: Sundar"):
		push_error("3D match did not consume the saved participant role assignments.")
		quit(1)
		return
	if screen.get_node_or_null("Camera3D") == null:
		push_error("3D match camera was not created.")
		quit(1)
		return
	if screen.ball == null or screen.score_label == null or screen.bowl_button == null:
		push_error("3D match scene did not build its ball, HUD or controls.")
		quit(1)
		return
	if screen.get_node_or_null("WorldEnvironment") == null:
		push_error("3D stadium environment is missing.")
		quit(1)
		return
	screen.call("_on_bowl_pressed")
	if not screen.ball_active:
		push_error("BOWL button did not start a delivery.")
		quit(1)
		return
	screen.ball.position.z = -5.8
	screen.call("_on_swing_pressed")
	screen.call("_process", 0.01)
	if screen.balls != 1 or screen.runs < 1 or screen.ball_active:
		push_error("Batting input did not resolve a delivery and update the score.")
		quit(1)
		return
	screen.call("_on_reset_pressed")
	if screen.runs != 0 or screen.balls != 0 or screen.innings_over:
		push_error("Reset innings did not restore the match state.")
		quit(1)
		return
	print("3D MATCH GAMEPLAY SMOKE TEST PASSED")
	screen.queue_free()
	quit(0)
