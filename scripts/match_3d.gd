extends Node3D

const MAX_OVERS := 2
const BALL_START := Vector3(0.0, 1.15, 14.0)
const BALL_END_Z := -7.15
const BATTER_HIT_ZONE := -5.8

var runs := 0
var wickets := 0
var balls := 0
var ball_active := false
var swing_requested := false
var swing_timer := 0.0
var innings_over := false
var team_name := "JESUS TYSON XI"
var score_label: Label
var event_label: Label
var status_label: Label
var bowl_button: Button
var swing_button: Button
var ball: MeshInstance3D
var bat_pivot: Node3D
var imported_batter_loaded := false
var imported_bowler_loaded := false
var match_number := 1
var playing_option := 0
var match_participants: Array = []
var match_full_player := ""
var match_shared_first := ""
var match_shared_second := ""
var match_batter := ""
var match_bowler := ""

func _ready() -> void:
	var root := get_tree().root
	var setup = root.get_meta("active_match_setup", {})
	if typeof(setup) == TYPE_DICTIONARY and not setup.is_empty():
		team_name = str(setup.get("team_name", root.get_meta("selected_team_name", "JESUS TYSON XI")))
		match_number = maxi(1, int(setup.get("match_number", 1)))
		playing_option = clampi(int(setup.get("playing_option", 0)), 0, 2)
		match_participants = setup.get("participants", []).duplicate()
		match_batter = str(setup.get("batting_player", ""))
		match_bowler = str(setup.get("bowling_player", ""))
		match_full_player = str(setup.get("full_match_player", ""))
		match_shared_first = str(setup.get("shared_first_player", ""))
		match_shared_second = str(setup.get("shared_second_player", ""))
	else:
		team_name = str(root.get_meta("selected_team_name", "JESUS TYSON XI"))
	_build_stadium()
	_build_hud()
	_refresh_score()
	event_label.text = "MATCH %d • %s INNINGS • 2 OVERS" % [match_number, team_name]
	status_label.text = _build_assignment_status() + "  |  Press BOWL, then SWING."
	set_process(true)

func _build_assignment_status() -> String:
	match playing_option:
		0:
			return "Full-match player: " + (match_full_player if not match_full_player.is_empty() else "Not assigned")
		1:
			return "Overs 1–10: " + (match_shared_first if not match_shared_first.is_empty() else "Not assigned") + "  •  Overs 11–20: " + (match_shared_second if not match_shared_second.is_empty() else "Not assigned")
		2:
			return "Batting: " + (match_batter if not match_batter.is_empty() else "Not assigned") + "  •  Bowling: " + (match_bowler if not match_bowler.is_empty() else "Not assigned")
	return "No participant assignment"

func _build_stadium() -> void:
	var environment := WorldEnvironment.new()
	environment.name = "WorldEnvironment"
	var world := Environment.new()
	world.background_mode = Environment.BG_COLOR
	world.background_color = Color("#07152D")
	world.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.ambient_light_color = Color("#B8D7FF")
	world.ambient_light_energy = 0.7
	environment.environment = world
	add_child(environment)

	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-52, -24, 0)
	sunlight.light_energy = 1.25
	add_child(sunlight)

	var has_stadium_asset := false
	# The currently downloaded stadium GLB failed structural review; keep the procedural stadium until a verified replacement is installed.
	if false and ResourceLoader.exists("res://assets/3d/cricket-stadium.glb"):
		var stadium_scene := load("res://assets/3d/cricket-stadium.glb") as PackedScene
		if stadium_scene != null:
			var stadium_model := stadium_scene.instantiate() as Node3D
			if stadium_model != null:
				stadium_model.name = "Imported CC0 Cricket Stadium"
				stadium_model.scale = Vector3.ONE
				add_child(stadium_model)
				_fit_stadium_model(stadium_model, 76.0)
				has_stadium_asset = true
	if not has_stadium_asset:
		_add_box("Outfield", Vector3(0, -0.45, 0), Vector3(82, 0.8, 82), Color("#187A43"))
		_add_box("Pitch", Vector3(0, 0.025, 0), Vector3(5.2, 0.08, 26), Color("#BDA477"))
		_add_box("Pitch strip", Vector3(0, 0.07, 0), Vector3(2.2, 0.035, 25.5), Color("#CDB88F"))
	
		for z in [-7.5, 7.5]:
			_add_box("Crease", Vector3(0, 0.13, z), Vector3(6.2, 0.035, 0.12), Color.WHITE)
		for x in [-2.8, 2.8]:
			_add_box("Return crease", Vector3(x, 0.13, -7.5), Vector3(0.1, 0.035, 2.0), Color.WHITE)
			_add_box("Return crease", Vector3(x, 0.13, 7.5), Vector3(0.1, 0.035, 2.0), Color.WHITE)
	
		_add_box("North grandstand", Vector3(0, 5.0, 39), Vector3(78, 10, 7), Color("#193A69"))
		_add_box("South grandstand", Vector3(0, 5.0, -39), Vector3(78, 10, 7), Color("#193A69"))
		_add_box("East grandstand", Vector3(39, 5.0, 0), Vector3(7, 10, 78), Color("#214978"))
		_add_box("West grandstand", Vector3(-39, 5.0, 0), Vector3(7, 10, 78), Color("#214978"))
		for row in range(3):
			var y := 2.0 + row * 2.2
			_add_box("North seating row", Vector3(0, y, 34.8), Vector3(72, 0.32, 0.45), Color("#D14C48") if row % 2 == 0 else Color("#E3B94D"))
			_add_box("South seating row", Vector3(0, y, -34.8), Vector3(72, 0.32, 0.45), Color("#D14C48") if row % 2 == 0 else Color("#E3B94D"))
			_add_box("East seating row", Vector3(34.8, y, 0), Vector3(0.45, 72, 0.32), Color("#D14C48") if row % 2 == 0 else Color("#E3B94D"))
			_add_box("West seating row", Vector3(-34.8, y, 0), Vector3(0.45, 72, 0.32), Color("#D14C48") if row % 2 == 0 else Color("#E3B94D"))
	

	_add_stumps(Vector3(0, 0.12, -7.5))
	_add_stumps(Vector3(0, 0.12, 7.5))
	_add_player(Vector3(0, 0, -10.0), Color("#1676D2"), true)
	_add_player(Vector3(0, 0, 12.0), Color("#E7E7E7"), false)
	for position in [Vector3(-13, 0, -5), Vector3(13, 0, -5), Vector3(-19, 0, 7), Vector3(19, 0, 7), Vector3(-8, 0, 22), Vector3(8, 0, 22)]:
		_add_player(position, Color("#1676D2"), false)

	bat_pivot = Node3D.new()
	bat_pivot.position = Vector3(0.65, 1.25, -9.65)
	add_child(bat_pivot)
	if not imported_batter_loaded:
		var bat_mesh := MeshInstance3D.new()
		var bat_shape := BoxMesh.new()
		bat_shape.size = Vector3(0.24, 1.7, 0.12)
		bat_mesh.mesh = bat_shape
		bat_mesh.position = Vector3(0, 0.65, -0.25)
		bat_mesh.material_override = _material(Color("#D9B36C"))
		bat_pivot.add_child(bat_mesh)

	ball = MeshInstance3D.new()
	var ball_shape := SphereMesh.new()
	ball_shape.radius = 0.19
	ball_shape.height = 0.38
	ball.mesh = ball_shape
	ball.material_override = _material(Color("#D93636"))
	ball.position = BALL_START
	ball.visible = false
	add_child(ball)

	var boundary := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 30.5
	ring.outer_radius = 30.8
	boundary.mesh = ring
	boundary.position.y = 0.04
	boundary.material_override = _material(Color("#F5D46A"))
	add_child(boundary)

	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0, 4.8, -19.5)
	camera.fov = 68
	add_child(camera)
	camera.look_at(Vector3(0, 1.8, 2.0), Vector3.UP)
	camera.make_current()

func _fit_stadium_model(root: Node3D, target_field_width: float) -> void:
	# Normalize unknown-source GLB dimensions instead of applying a guessed scale.
	var bounds := _collect_model_bounds(root, root)
	if bounds.size.x <= 0.001 or bounds.size.z <= 0.001:
		push_warning("Imported stadium has no measurable 3D mesh bounds; using default scale.")
		root.scale = Vector3.ONE * 10.0
		return
	var horizontal_size := maxf(bounds.size.x, bounds.size.z)
	var factor := target_field_width / horizontal_size
	root.scale = Vector3.ONE * factor
	root.position = Vector3(
		-bounds.get_center().x * factor,
		-bounds.position.y * factor - 0.08,
		-bounds.get_center().z * factor
	)

func _collect_model_bounds(root: Node3D, current: Node) -> AABB:
	var combined := AABB()
	var has_bounds := false
	for child in current.get_children():
		if child is MeshInstance3D and child.mesh != null:
			var mesh_bounds: AABB = child.mesh.get_aabb()
			var relative_transform: Transform3D = root.global_transform.affine_inverse() * child.global_transform
			mesh_bounds = relative_transform * mesh_bounds
			if not has_bounds:
				combined = mesh_bounds
				has_bounds = true
			else:
				combined = combined.merge(mesh_bounds)
		elif child is Node3D:
			var child_bounds := _collect_model_bounds(root, child)
			if child_bounds.size.length() > 0.001:
				if not has_bounds:
					combined = child_bounds
					has_bounds = true
				else:
					combined = combined.merge(child_bounds)
	return combined

func _fit_character_model(root: Node3D, target_height: float) -> void:
	# GLB sources use different authoring units and pivots. Normalize to a 2.15m player.
	var bounds := _collect_model_bounds(root, root)
	if bounds.size.y <= 0.001:
		push_warning("Imported cricket character has no measurable mesh bounds: " + root.name)
		return
	var factor := target_height / bounds.size.y
	var original_position := root.position
	root.scale = Vector3.ONE * factor
	root.position = Vector3(
		original_position.x - bounds.get_center().x * factor,
		original_position.y - bounds.position.y * factor,
		original_position.z - bounds.get_center().z * factor
	)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var header := PanelContainer.new()
	header.position = Vector2(24, 18)
	header.size = Vector2(510, 104)
	layer.add_child(header)
	var header_box := VBoxContainer.new()
	header.add_child(header_box)
	var title := Label.new()
	title.text = "JESUS TYSON 2027  •  MATCH %d  •  3D" % match_number
	title.add_theme_color_override("font_color", Color("#FFC928"))
	title.add_theme_font_size_override("font_size", 18)
	header_box.add_child(title)
	score_label = Label.new()
	score_label.add_theme_font_size_override("font_size", 26)
	header_box.add_child(score_label)
	event_label = Label.new()
	event_label.position = Vector2(24, 135)
	event_label.size = Vector2(650, 44)
	event_label.add_theme_font_size_override("font_size", 22)
	event_label.add_theme_color_override("font_color", Color("#FFC928"))
	layer.add_child(event_label)
	status_label = Label.new()
	status_label.position = Vector2(24, 184)
	status_label.size = Vector2(760, 34)
	status_label.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(status_label)

	var controls := HBoxContainer.new()
	controls.position = Vector2(24, 620)
	controls.add_theme_constant_override("separation", 14)
	layer.add_child(controls)
	bowl_button = Button.new()
	bowl_button.text = "BOWL  [ENTER]"
	bowl_button.custom_minimum_size = Vector2(190, 62)
	bowl_button.pressed.connect(_on_bowl_pressed)
	controls.add_child(bowl_button)
	swing_button = Button.new()
	swing_button.text = "SWING  [SPACE]"
	swing_button.custom_minimum_size = Vector2(190, 62)
	swing_button.pressed.connect(_on_swing_pressed)
	controls.add_child(swing_button)
	var reset_button := Button.new()
	reset_button.text = "RESET INNINGS"
	reset_button.custom_minimum_size = Vector2(190, 62)
	reset_button.pressed.connect(_on_reset_pressed)
	controls.add_child(reset_button)
	var back_button := Button.new()
	back_button.text = "BACK"
	back_button.custom_minimum_size = Vector2(130, 62)
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/team_participation.tscn"))
	controls.add_child(back_button)

func _process(delta: float) -> void:
	if not ball_active:
		return
	ball.position.z -= 16.0 * delta
	if swing_requested:
		swing_timer -= delta
		if swing_timer > 0.0 and ball.position.z <= -4.0 and ball.position.z >= BALL_END_Z:
			_resolve_batted_ball()
			return
	if ball.position.z <= BALL_END_Z:
		_record_delivery(0, true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_on_bowl_pressed()
		elif event.keycode == KEY_SPACE:
			_on_swing_pressed()

func _on_bowl_pressed() -> void:
	if innings_over:
		status_label.text = "Innings complete. Press RESET INNINGS to play again."
		return
	if ball_active:
		status_label.text = "The ball is already in play."
		return
	ball.position = BALL_START
	ball.visible = true
	ball_active = true
	swing_requested = false
	swing_timer = 0.0
	bowl_button.disabled = true
	swing_button.disabled = false
	event_label.text = "BOWLER RUNS IN..."
	status_label.text = "Watch the ball. Swing as it reaches the batter!"

func _on_swing_pressed() -> void:
	if not ball_active:
		status_label.text = "Press BOWL first."
		return
	swing_requested = true
	swing_timer = 0.65
	var tween := create_tween()
	tween.tween_property(bat_pivot, "rotation:z", -1.0, 0.12)
	tween.tween_property(bat_pivot, "rotation:z", 0.0, 0.18)
	status_label.text = "SHOT! Timing decides the runs."

func _resolve_batted_ball() -> void:
	var timing_error := absf(ball.position.z - BATTER_HIT_ZONE)
	var scored := 1
	if timing_error < 0.35:
		scored = 6
	elif timing_error < 0.8:
		scored = 4
	elif timing_error < 1.35:
		scored = 2
	_record_delivery(scored, false)
	event_label.text = "SIX! PERFECT TIMING" if scored == 6 else ("FOUR! GREAT SHOT" if scored == 4 else str(scored) + " RUN(S)")

func _record_delivery(scored_runs: int, is_wicket: bool) -> void:
	if not ball_active and not is_wicket:
		return
	ball_active = false
	ball.visible = false
	bowl_button.disabled = false
	swing_button.disabled = true
	balls += 1
	if is_wicket:
		wickets += 1
		event_label.text = "WICKET! THE BATTER IS OUT"
		status_label.text = "Good bowling! Press BOWL for the next delivery."
	else:
		runs += scored_runs
		if scored_runs == 6:
			status_label.text = "SIX! The ball clears the boundary."
		elif scored_runs == 4:
			status_label.text = "FOUR! The ball reaches the boundary."
		else:
			status_label.text = str(scored_runs) + " run(s) added. Next ball ready."
	_refresh_score()
	if balls >= MAX_OVERS * 6 or wickets >= 10:
		innings_over = true
		event_label.text = "INNINGS COMPLETE"
		status_label.text = "2-over prototype innings complete. Reset to play again."

func _on_reset_pressed() -> void:
	runs = 0
	wickets = 0
	balls = 0
	ball_active = false
	swing_requested = false
	innings_over = false
	ball.visible = false
	bowl_button.disabled = false
	swing_button.disabled = true
	_refresh_score()
	event_label.text = "NEW INNINGS"
	status_label.text = "Press BOWL, then SWING when the ball reaches the batter."

func _refresh_score() -> void:
	score_label.text = team_name + "  •  M%d   %d/%d   •   %d.%d / %d OVERS" % [match_number, runs, wickets, int(balls / 6), balls % 6, MAX_OVERS]

func _add_box(node_name: String, position_value: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = node_name
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_node.mesh = box
	mesh_node.position = position_value
	mesh_node.material_override = _material(color)
	add_child(mesh_node)
	return mesh_node

func _add_stumps(position_value: Vector3) -> void:
	for offset in [-0.22, 0.0, 0.22]:
		var stump := MeshInstance3D.new()
		var shape := CylinderMesh.new()
		shape.top_radius = 0.055
		shape.bottom_radius = 0.055
		shape.height = 0.95
		stump.mesh = shape
		stump.position = position_value + Vector3(offset, 0.48, 0)
		stump.material_override = _material(Color("#F7EED5"))
		add_child(stump)
	for offset in [-0.11, 0.11]:
		_add_box("Bail", position_value + Vector3(offset, 0.98, 0), Vector3(0.2, 0.055, 0.09), Color("#F7EED5"))

func _add_player(position_value: Vector3, shirt_color: Color, is_batter: bool) -> void:
	# Prefer downloaded CC0 cricket models. Keep a fallback so the project opens before assets are installed.
	var asset_path := "res://assets/3d/cricket-batsman.glb" if is_batter else "res://assets/3d/cricket-bowler.glb"
	# Current downloaded character GLBs have only one joint/channel and unknown animation targets; do not display them as finished players.
	var should_use_imported := false
	if should_use_imported and ResourceLoader.exists(asset_path):
		var packed := load(asset_path) as PackedScene
		if packed != null:
			var imported_player := packed.instantiate() as Node3D
			if imported_player != null:
				imported_player.position = position_value
				imported_player.scale = Vector3.ONE
				if not is_batter:
					imported_player.rotation.y = PI
				add_child(imported_player)
				_fit_character_model(imported_player, 2.15)
				if is_batter:
					imported_batter_loaded = true
				else:
					imported_bowler_loaded = true
				return
	# Fallback blockout characters for missing assets and fielders.
	var player := Node3D.new()
	player.position = position_value
	add_child(player)
	var skin := _material(Color("#A96F4F"))
	var kit := _material(shirt_color)
	var dark_kit := _material(shirt_color.darkened(0.28))
	var torso := MeshInstance3D.new()
	var torso_shape := CapsuleMesh.new()
	torso_shape.radius = 0.34
	torso_shape.height = 1.12
	torso.mesh = torso_shape
	torso.position.y = 1.35
	torso.material_override = kit
	player.add_child(torso)
	_add_player_limb(player, Vector3(-0.39, 1.35, 0), Vector3(-0.53, 0.72, -0.04), 0.13, skin if is_batter else kit)
	_add_player_limb(player, Vector3(0.39, 1.35, 0), Vector3(0.53, 0.72, -0.04), 0.13, skin if is_batter else kit)
	_add_player_limb(player, Vector3(-0.18, 0.78, 0), Vector3(-0.2, 0.12, 0), 0.17, dark_kit)
	_add_player_limb(player, Vector3(0.18, 0.78, 0), Vector3(0.2, 0.12, 0), 0.17, dark_kit)
	var head := MeshInstance3D.new()
	var head_shape := SphereMesh.new()
	head_shape.radius = 0.235
	head_shape.height = 0.47
	head.mesh = head_shape
	head.position.y = 2.12
	head.material_override = skin
	player.add_child(head)
	if is_batter:
		var helmet := MeshInstance3D.new()
		var helmet_shape := SphereMesh.new()
		helmet_shape.radius = 0.29
		helmet_shape.height = 0.25
		helmet.mesh = helmet_shape
		helmet.position.y = 2.31
		helmet.material_override = _material(Color("#123D72"))
		player.add_child(helmet)
		_add_box("Batter pad", position_value + Vector3(-0.2, 0.62, -0.27), Vector3(0.2, 0.78, 0.18), Color("#F1F0E8"))
		_add_box("Batter pad", position_value + Vector3(0.2, 0.62, -0.27), Vector3(0.2, 0.78, 0.18), Color("#F1F0E8"))

func _add_player_limb(parent: Node3D, start: Vector3, finish: Vector3, radius: float, material: Material) -> void:
	var limb := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = radius * 0.78
	shape.bottom_radius = radius
	shape.height = start.distance_to(finish)
	limb.mesh = shape
	limb.position = (start + finish) * 0.5
	limb.material_override = material
	parent.add_child(limb)
	# look_at() requires the node to be inside the SceneTree.
	limb.look_at(limb.position + (finish - start), Vector3.UP)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material
