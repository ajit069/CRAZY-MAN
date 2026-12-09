extends StaticBody2D

@export_group("Timings")
@export var stay_duration: float = 2.0
@export var respawn_delay: float = 3.0

@export_group("Behavior & Visuals")
@export var can_respawn: bool = true
@export var shake_intensity: float = 2.5
@export var warning_color: Color = Color(1.0, 0.4, 0.4)
@export var require_landing_on_top: bool = true

@onready var color_rect: ColorRect = $ColorRect
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var trigger_zone: Area2D = $TriggerZone

var is_triggered: bool = false
var original_rect_pos: Vector2
var original_color: Color

func _ready() -> void:
	add_to_group("resettable_traps")
	original_rect_pos = color_rect.position
	original_color = color_rect.color
	visible = false

func reset() -> void:
	is_triggered = false
	visible = false
	collision.set_deferred("disabled", false)
	color_rect.position = original_rect_pos
	color_rect.color = original_color

func _on_trigger_zone_body_entered(body: Node2D) -> void:
	if is_triggered:
		return
		
	if body.is_in_group("player") or body is CharacterBody2D:
		if require_landing_on_top and body.global_position.y > global_position.y:
			return
		start_countdown()

func start_countdown() -> void:
	is_triggered = true
	visible = true # Becomes visible when triggered
	
	var color_tween = create_tween()
	color_tween.tween_property(color_rect, "color", warning_color, stay_duration)
	
	if shake_intensity > 0.0 and stay_duration > 0.0:
		var shake_tween = create_tween()
		var steps = max(1, int(stay_duration * 15))
		var step_time = stay_duration / steps
		
		for i in range(steps):
			var offset = Vector2(
				randf_range(-shake_intensity, shake_intensity),
				randf_range(-shake_intensity * 0.5, shake_intensity * 0.5)
			)
			shake_tween.tween_property(color_rect, "position", original_rect_pos + offset, step_time)
		
		await shake_tween.finished
	else:
		await get_tree().create_timer(stay_duration).timeout
		
	color_rect.position = original_rect_pos
	color_rect.color = original_color
	break_platform()

func break_platform() -> void:
	if can_respawn:
		visible = false
		collision.set_deferred("disabled", true)
		
		await get_tree().create_timer(respawn_delay).timeout
		
		# Collision turns back on so the player can land on it again, 
		# while staying invisible until triggered.
		collision.set_deferred("disabled", false)
		is_triggered = false
	else:
		queue_free()
