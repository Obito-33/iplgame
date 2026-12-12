extends Node3D

const GOLD := Color("#E9C46A")
const WHITE := Color("#F5F7FA")
const MUTED := Color("#A9B6C8")
const NAVY := Color("#07111F")
const PANEL := Color("#101E30")

var status_label: Label

func _ready() -> void:
	_build_stadium()
	_build_hud()

func _build_stadium() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#07111F")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#7890B0")
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 34, 76)
	camera.fov = 48.0
	camera.look_at(Vector3(0, 2, 0), Vector3.UP)
	camera.current = true
	add_child(camera)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_color = Color("#D8E6FF")
	sun.light_energy = 0.75
	sun.shadow_enabled = true
	add_child(sun)

	_add_box("Stadium Ground", Vector3(0, -1.2, 0), Vector3(120, 1, 120), Color("#172B25"))
	_add_cylinder("Outfield", Vector3(0, -0.55, 0), 31.0, 0.35, Color("#2D7049"))
	_add_torus("Boundary Rope", 27.0, 0.18, 0.0, Color("#E6E9E2"))
	_add_box("Central Pitch", Vector3(0, -0.31, 0), Vector3(3.8, 0.12, 22), Color("#B99A69"))
	_add_box("Pitch Strip", Vector3(0, -0.22, 0), Vector3(2.5, 0.08, 20), Color("#CBB58A"))
	_add_pitch_markings()
	_add_stadium_bowl()
	_add_floodlights()

func _add_stadium_bowl() -> void:
	var colors := [Color("#243A57"), Color("#304D70"), Color("#182B43"), Color("#40566D")]
	for i in range(4):
		_add_torus("Tier %d" % i, 35.0 + i * 4.0, 2.1, 2.5 + i * 3.0, colors[i])
		_add_torus("Tier Edge %d" % i, 35.0 + i * 4.0, 0.16, 4.0 + i * 3.0, GOLD if i == 3 else Color("#8EA1B8"))
	for i in range(72):
		var angle := TAU * float(i) / 72.0
		var radius := 39.0
		var post := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.48, 1.2, 0.55)
		post.mesh = mesh
		post.position = Vector3(cos(angle) * radius, 5.5, sin(angle) * radius)
		post.rotation.y = -angle
		post.material_override = _mat(Color("#C5D0DB"))
		add_child(post)

func _add_floodlights() -> void:
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			var base := Vector3(x * 43.0, 0, z * 34.0)
			_add_cylinder("Floodlight Tower", base + Vector3(0, 15, 0), 0.32, 30.0, Color("#71839A"))
			_add_box("Floodlight Panel", base + Vector3(0, 30.3, 0), Vector3(4.5, 1.2, 1.0), Color("#EAF4FF"))
			var light := OmniLight3D.new()
			light.position = base + Vector3(0, 28, 0)
			light.light_color = Color("#BBD8FF")
			light.light_energy = 1.4
			light.omni_range = 48.0
			light.shadow_enabled = false
			add_child(light)

func _add_pitch_markings() -> void:
	for z in [-8.5, 8.5]:
		_add_box("Crease", Vector3(0, -0.14, z), Vector3(3.8, 0.035, 0.12), Color("#F4EBDD"))
		for x in [-0.38, 0.0, 0.38]:
			_add_cylinder("Stump", Vector3(x, 0.22, z), 0.055, 0.95, Color("#F5EBDD"))

func _add_box(label: String, pos: Vector3, dimensions: Vector3, color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color)
	add_child(node)

func _add_cylinder(label: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 48
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color)
	add_child(node)

func _add_torus(label: String, radius: float, thickness: float, height: float, color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - thickness
	mesh.outer_radius = radius + thickness
	mesh.rings = 96
	mesh.ring_segments = 12
	node.mesh = mesh
	node.position.y = height
	node.material_override = _mat(color)
	add_child(node)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var top := _panel(root, Vector2(28, 22), Vector2(1224, 76), Color(0.025, 0.055, 0.09, 0.88))
	var brand := _label("JESUS TYSON", 25, WHITE)
	brand.position = Vector2(28, 12)
	top.add_child(brand)
	var edition := _label("IPL GAME 2026  /  SEASON ONE", 11, GOLD)
	edition.position = Vector2(30, 43)
	top.add_child(edition)
	var season := _label("3D STADIUM EXPERIENCE     •     EARLY ACCESS", 11, MUTED)
	season.position = Vector2(790, 29)
	season.size = Vector2(400, 24)
	season.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(season)

	var left := _panel(root, Vector2(36, 132), Vector2(330, 510), Color(0.025, 0.055, 0.09, 0.91))
	var eyebrow := _label("WELCOME TO THE BIG LEAGUE", 11, GOLD)
	eyebrow.position = Vector2(24, 24)
	left.add_child(eyebrow)
	var heading := _label("OWN THE\nGAME.", 43, WHITE)
	heading.position = Vector2(22, 54)
	heading.size = Vector2(280, 116)
	left.add_child(heading)
	var line := _label("Build your squad. Set your strategy.\nTake your team to the trophy.", 13, MUTED)
	line.position = Vector2(24, 176)
	line.size = Vector2(280, 48)
	left.add_child(line)

	var actions := [
		["PLAY MATCH", "Start a new match"],
		["TOURNAMENT", "Chase the championship"],
		["TEAMS & SQUADS", "Explore all ten teams"],
		["FIXTURES", "Your custom match calendar"],
		["PLAYER HUB", "Profiles and player stats"]
	]
	var y := 246.0
	for item in actions:
		var button := Button.new()
		button.text = item[0] + "     ›"
		button.position = Vector2(20, y)
		button.size = Vector2(286, 42)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 14)
		button.add_theme_color_override("font_color", WHITE)
		button.add_theme_color_override("font_hover_color", GOLD)
		button.add_theme_stylebox_override("normal", _style(Color("#14263B"), Color("#30445D")))
		button.add_theme_stylebox_override("hover", _style(Color("#233C59"), GOLD))
		button.pressed.connect(_on_action.bind(item[0]))
		left.add_child(button)
		y += 49.0

	status_label = _label("FOUNDATION BUILD  •  MODULES IN DEVELOPMENT", 10, MUTED)
	status_label.position = Vector2(24, 492)
	status_label.size = Vector2(280, 20)
	left.add_child(status_label)

	var bottom := _panel(root, Vector2(390, 610), Vector2(850, 48), Color(0.025, 0.055, 0.09, 0.78))
	var footer := _label("JESUS TYSON IPL GAME 2026     |     ORIGINAL FAN-MADE CRICKET PROJECT", 10, MUTED)
	footer.position = Vector2(18, 14)
	footer.size = Vector2(810, 20)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom.add_child(footer)

func _panel(parent: Control, pos: Vector2, dimensions: Vector2, color: Color) -> Panel:
	var panel := Panel.new()
	panel.position = pos
	panel.size = dimensions
	panel.add_theme_stylebox_override("panel", _style(color, Color(0.32, 0.42, 0.55, 0.45)))
	parent.add_child(panel)
	return panel

func _style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _on_action(action_name: String) -> void:
	if status_label:
		status_label.text = action_name + "  •  FEATURE MODULE IN DEVELOPMENT"
