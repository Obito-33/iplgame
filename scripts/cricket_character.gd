extends Node3D
class_name CricketCharacter

## Reusable runtime wrapper for verified, rigged cricket character scenes.
## Assign a GLB/FBX-imported PackedScene only after its skeleton and clips are inspected.

@export var character_scene: PackedScene
@export_range(15, 128, 1) var minimum_bone_count := 15

var character_root: Node3D
var skeleton: Skeleton3D
var animation_player: AnimationPlayer
var available_actions: Dictionary = {}
var validation_message := "Character has not been loaded."

const ACTION_ALIASES := {
	"idle": ["idle", "standing", "breathing", "wait"],
	"run": ["run", "running", "jog"],
	"walk": ["walk", "walking"],
	"bat": ["bat", "batting", "shot", "swing", "cricket"],
	"bowl": ["bowl", "bowling", "delivery", "throw"],
	"celebrate": ["celebrate", "celebration", "cheer", "victory"],
	"catch": ["catch", "catching", "field", "dive"]
}

func _ready() -> void:
	if character_scene != null:
		load_character(character_scene)

func load_character(scene: PackedScene) -> bool:
	_clear_character()
	if scene == null:
		validation_message = "No character scene assigned."
		return false
	var instance := scene.instantiate()
	if not instance is Node3D:
		instance.free()
		validation_message = "Character root must inherit Node3D."
		return false
	character_root = instance as Node3D
	add_child(character_root)
	skeleton = _find_skeleton(character_root)
	animation_player = _find_animation_player(character_root)
	if skeleton == null:
		validation_message = "Rejected: no Skeleton3D found."
		_clear_character()
		return false
	if skeleton.get_bone_count() < minimum_bone_count:
		validation_message = "Rejected: only %d skeleton bones; need at least %d." % [skeleton.get_bone_count(), minimum_bone_count]
		_clear_character()
		return false
	if animation_player == null:
		validation_message = "Rejected: no AnimationPlayer found."
		_clear_character()
		return false
	available_actions.clear()
	var clip_names := animation_player.get_animation_list()
	for action in ACTION_ALIASES:
		var match_name := _find_clip(clip_names, ACTION_ALIASES[action])
		if not match_name.is_empty():
			available_actions[action] = match_name
	var action_names := PackedStringArray()
	for action in available_actions.keys():
		action_names.append(str(action))
	validation_message = "Rig accepted: %d bones, %d clips, actions: %s" % [
		skeleton.get_bone_count(), clip_names.size(), ", ".join(action_names)
	]
	return true

func play_action(action: String, blend_time := 0.18) -> bool:
	if animation_player == null or not available_actions.has(action):
		return false
	var clip: String = available_actions[action]
	animation_player.play(clip, blend_time)
	return true

func has_action(action: String) -> bool:
	return available_actions.has(action)

func _clear_character() -> void:
	if is_instance_valid(character_root):
		remove_child(character_root)
		character_root.queue_free()
	character_root = null
	skeleton = null
	animation_player = null
	available_actions.clear()

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _find_clip(clips: PackedStringArray, aliases: Array) -> String:
	for alias in aliases:
		for clip in clips:
			if clip.to_lower().contains(str(alias)):
				return clip
	return ""
