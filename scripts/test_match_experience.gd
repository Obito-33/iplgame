extends SceneTree

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var packed = load("res://scenes/match_experience.tscn")
	if packed == null:
		push_error("Could not load match experience scene.")
		quit(1)
		return
	var screen = packed.instantiate()
	root.add_child(screen)
	await process_frame

	if screen.dj_player.stream == null or screen.crowd_player.stream == null:
		push_error("Procedural DJ/crowd audio streams were not created.")
		quit(1)
		return
	if screen.language_select.item_count != 2:
		push_error("Tamil and English commentary choices are missing.")
		quit(1)
		return
	if screen.dj_player.stream.data.size() < 10000 or screen.crowd_player.stream.data.size() < 1000 or screen.dj_player.volume_db < -10.0:
		push_error("DJ stream is empty or configured too quietly.")
		quit(1)
		return
	screen.call("_on_music_toggled", true)
	if not screen.music_enabled or not screen.dj_player.playing:
		push_error("DJ music toggle did not start the audio player.")
		quit(1)
		return
	screen.call("_on_music_toggled", false)
	if screen.music_enabled or screen.dj_player.playing:
		push_error("DJ music toggle did not stop the audio player.")
		quit(1)
		return

	screen.call("_on_single_run")
	if screen.runs != 1 or screen.balls != 1 or not screen.commentary_label.text.contains("One run"):
		push_error("RUNS +1 event did not update score and English single-run commentary.")
		quit(1)
		return
	screen.call("_on_wicket")
	if screen.wickets != 1 or screen.balls != 2:
		push_error("WICKET event did not update wickets/balls.")
		quit(1)
		return
	screen.call("_on_four")
	if screen.runs != 5 or screen.balls != 3 or not screen.commentary_label.text.contains("FOUR") or not screen.crowd_player.playing:
		push_error("Four-run boundary event did not update score/commentary.")
		quit(1)
		return
	screen.call("_on_six")
	if screen.runs != 11 or screen.balls != 4 or not screen.commentary_label.text.contains("SIX"):
		push_error("Six-run boundary event did not update score/commentary.")
		quit(1)
		return

	screen.call("_on_language_changed", 1)
	screen.call("_show_commentary", "single")
	if not screen.commentary_label.text.contains("ஒரு ரன்"):
		push_error("Tamil single-run commentary caption did not display.")
		quit(1)
		return
	screen.call("_on_four")
	if not screen.commentary_label.text.contains("நான்கு"):
		push_error("Tamil boundary commentary caption did not display.")
		quit(1)
		return

	screen.call("_on_language_changed", 0)
	var child_count_before_victory: int = screen.get_child_count()
	screen.call("_on_win")
	if not screen.match_won or not screen.commentary_label.text.contains("VICTORY") or screen.get_child_count() < child_count_before_victory + 7:
		push_error("Victory event did not trigger victory commentary.")
		quit(1)
		return
	screen.commentary_enabled = false
	screen.call("_show_commentary", "single")
	if not screen.commentary_label.text.contains("off"):
		push_error("Commentary captions toggle state was not respected.")
		quit(1)
		return
	var prior_runs: int = screen.runs
	screen.call("_on_six")
	if screen.runs != prior_runs:
		push_error("Match score changed after the match was marked won.")
		quit(1)
		return

	print("MATCH EXPERIENCE REGRESSION CHECK PASSED")
	screen.queue_free()
	quit(0)
