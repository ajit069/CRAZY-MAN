extends Node2D

var has_triggered: bool = false

func _ready() -> void:
	add_to_group("resettable_traps")
	visible = false

func reset() -> void:
	has_triggered = false
	visible = false

func _on_trigger_body_entered(body: Node2D) -> void:
	if has_triggered:
		return
	if (body.is_in_group("player") or body.name == "Player") and not body.get("is_dead"):
		has_triggered = true
		visible = true

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
