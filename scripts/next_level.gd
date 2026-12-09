extends Area2D

@export_file("*.tscn") var target_scene: String
@export var portal_sound: AudioStream # Drag your sound file here in the Inspector!
@export var is_troll_portal: bool = false
@export var custom_target_position: Vector2 = Vector2.ZERO
@export var move_duration: float = 0.8

@onready var initial_position: Vector2 = global_position
var has_moved: bool = false
var active_tween: Tween

func _ready() -> void:
	add_to_group("resettable_traps")

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not body.get("is_dead"):
		# 1. Troll portal moves silently
		if is_troll_portal and not has_moved:
			has_moved = true
			move_portal_to_position(custom_target_position)
			return
		
		# 2. Real portal plays sound and teleports
		set_deferred("monitoring", false)
		teleport.call_deferred()

func move_portal_to_position(target_pos: Vector2) -> void:
	if active_tween:
		active_tween.kill()
	if move_duration <= 0.0:
		global_position = target_pos
	else:
		active_tween = create_tween()
		active_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		active_tween.tween_property(self, "global_position", target_pos, move_duration)

func reset() -> void:
	if active_tween:
		active_tween.kill()
	has_moved = false
	global_position = initial_position
	set_deferred("monitoring", true)

func teleport() -> void:
	if target_scene != "":
		play_persistent_sound()
		SceneTransition.change_scene(target_scene)
	
	else:
		print("Warning: No target scene assigned to this portal!")

func play_persistent_sound() -> void:
	if portal_sound == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = portal_sound
	player.bus = "SFX" # Route this dynamic player to the SFX bus
	get_tree().root.add_child(player)
	player.play()
	player.finished.connect(player.queue_free)
