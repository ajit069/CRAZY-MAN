extends Path2D

@export var loop = true
@export var speed = 2.0 
@export var speed_scale = 1.0

@onready var path = $PathFollow2D
@onready var animation = $AnimationPlayer

var is_active: bool = false
var has_triggered: bool = false

func _ready():
	# Add this spike to a group so the player can easily reset all spikes on respawn
	add_to_group("resettable_traps")
	
	if not loop:
		animation.speed_scale = speed_scale
		set_process(false)

func _process(delta):
	if not is_active:
		return
	path.progress += speed * delta

# Called when the player presses a button to respawn
func reset() -> void:
	is_active = false
	has_triggered = false
	path.progress = 0.0
	
	if not loop:
		animation.stop()
		animation.seek(0.0, true)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
		
func _on_trigger_body_entered(body: Node2D) -> void:
	if has_triggered:
		return
		
	if (body.is_in_group("player") or body.name == "Player") and not body.get("is_dead"):
		has_triggered = true
		is_active = true
		
		if not loop and not animation.is_playing():
			animation.play("move right")
