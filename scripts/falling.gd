extends RigidBody2D

@onready var trigger_area: Area2D = $TriggerArea
@onready var collision_shape: CollisionShape2D = $CollisionShape2D # Reference to the platform's collider
@export var fall_delay: float = 0.05

@onready var initial_position: Vector2 = global_position
@onready var initial_rotation: float = global_rotation

func _ready() -> void:
	# Ensure the platform starts frozen and connected correctly
	reset_platform()

func _on_trigger_body_entered(body: Node2D) -> void:
	if body.has_method("die") or body.is_in_group("player"):
		# Disconnect the trigger immediately so it doesn't try to double-fire
		if trigger_area.body_entered.is_connected(_on_trigger_body_entered):
			trigger_area.body_entered.disconnect(_on_trigger_body_entered)
		
		# Wait for the fall delay cleanly
		await get_tree().create_timer(fall_delay).timeout
		
		# Disable the solid collision shape so it passes through things/player
		collision_shape.set_deferred("disabled", true)
		
		# Enable physics simulation to fall down
		freeze = false
		
		# Tell the player node about this platform so it can be reset upon death
		if body.is_in_group("player"):
			var player = body
			if not player.has_meta("connected_platforms"):
				player.set_meta("connected_platforms", [])
			player.get_meta("connected_platforms").append(self)

# --- DEFERRED PHYSICS SAFE RESET ---
func reset_platform() -> void:
	# Bypasses the C++ flushing queries physics server error by scheduling the reset safely
	call_deferred("_do_reset_logic")

func _do_reset_logic() -> void:
	# Freeze it up top
	freeze = true
	
	# Re-enable the solid collision shape
	collision_shape.disabled = false
	
	# Reset movement momentum
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	
	# Snap exactly back to its initial level coords
	global_position = initial_position
	global_rotation = initial_rotation
	
	# Reconnect the trigger zone
	if not trigger_area.body_entered.is_connected(_on_trigger_body_entered):
		trigger_area.body_entered.connect(_on_trigger_body_entered)
