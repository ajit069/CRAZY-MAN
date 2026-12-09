extends CharacterBody2D

@export var speed: int = 220
@export var acceleration: int = 150
@export var jump_speed: float = -speed * 1.5
@export var gravity: int = speed * 5 
@export var down_gravity_factor: float = 2

@onready var sfx_respawn: AudioStreamPlayer2D = $sfx_respawn
@onready var sfx_dead: AudioStreamPlayer2D = $sfx_dead
@onready var sfx_jump: AudioStreamPlayer2D = $sfx_jump
@onready var animations: AnimatedSprite2D = $Node2D/AnimatedSprite2D 
@onready var jump_buffer_time: Timer = $jumpBufferTime 
@onready var coyote_timer: Timer = $CoyoteTimer 
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

# --- RESPAWN & SPAWN ANIMATION STATE ---
enum State {IDLE, WALK, JUMP, DOWN, SPAWN}
var current_state: State = State.IDLE 
var is_dead: bool = false
var waiting_for_respawn: bool = false
@onready var spawn_position: Vector2 = global_position

func _ready() -> void:
	pass

func _input(event: InputEvent) -> void:
	if waiting_for_respawn:
		# Checks for any keyboard key, mouse click, or gamepad button press
		if (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) and event.pressed and not event.is_echo():
			waiting_for_respawn = false
			start_respawn_sequence()

func _physics_process(delta: float) -> void: 
	if is_dead:
		velocity = Vector2.ZERO
		return 

	handled_input() 
	update_movement(delta) 
	update_states() 
	update_animation() 
	move_and_slide() 

func handled_input() -> void: 
	if Input.is_action_just_pressed("jump"): 
		jump_buffer_time.start() 
		
	var direction := Input.get_axis("left", "right") 
	if direction == 0: 
		velocity.x = move_toward(velocity.x, 0, acceleration) 
	else: 
		velocity.x = move_toward(velocity.x, speed * direction, acceleration) 

func update_movement(delta: float) -> void: 
	if (is_on_floor() || coyote_timer.time_left > 0) && jump_buffer_time.time_left > 0: 
		velocity.y = jump_speed 
		current_state = State.JUMP 
		jump_buffer_time.stop() 
		coyote_timer.stop() 
		sfx_jump.play()
		
	if current_state == State.JUMP: 
		velocity.y += gravity * delta 
	else: 
		velocity.y += gravity * down_gravity_factor * delta 

func update_states() -> void: 
	match current_state: 
		State.IDLE:
			if velocity.x != 0: 
				current_state = State.WALK 
			if not is_on_floor() && velocity.y > 0:
				current_state = State.DOWN
				coyote_timer.start()
				
		State.WALK: 
			if velocity.x == 0: 
				current_state = State.IDLE 
			if not is_on_floor() && velocity.y > 0: 
				current_state = State.DOWN 
				coyote_timer.start() 
				
		State.JUMP:
			if velocity.y > 0: 
				current_state = State.DOWN 
				
		State.DOWN:
			if is_on_floor(): 
				if velocity.x == 0: 
					current_state = State.IDLE 
				else: 
					current_state = State.WALK 

func update_animation() -> void: 
	if not is_dead:
		var facing_dir = sign(velocity.x)
		if facing_dir != 0: 
			animations.scale.x = facing_dir 

	match current_state: 
		State.IDLE: 
			animations.play("idle") 
		State.WALK: 
			animations.play("walk") 
		State.JUMP: 
			animations.play("jump_up") 
		State.DOWN: 
			animations.play("jump_down")
		State.SPAWN:
			animations.play("spawn")

# --- RESPAWN SYSTEM FUNCTIONS ---
func die() -> void:
	if is_dead:
		return
	
	is_dead = true
	sfx_dead.play()
	velocity = Vector2.ZERO
	
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
	
	# Hide player at the spawn point while waiting for the sound & input
	visible = false
	global_position = spawn_position
	
	# Wait until the death sound completely finishes before allowing input
	await sfx_dead.finished
	
	waiting_for_respawn = true

func start_respawn_sequence() -> void:
	# Reset connected platforms and traps right when the player respawns
	if has_meta("connected_platforms"):
		for platform in get_meta("connected_platforms"):
			if is_instance_valid(platform) and platform.has_method("reset_platform"):
				platform.reset_platform()
		set_meta("connected_platforms", [])
		
	get_tree().call_group("resettable_traps", "reset")
	
	visible = true
	current_state = State.SPAWN
	animations.play("spawn")
	sfx_respawn.play()
	
	# Wait 1.0 second for the spawn animation to finish
	await get_tree().create_timer(1.0).timeout
	respawn()

func respawn() -> void:
	is_dead = false
	current_state = State.IDLE
	velocity = Vector2.ZERO
	
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", false)
		
