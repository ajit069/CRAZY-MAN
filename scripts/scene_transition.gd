extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect

func _ready() -> void:
	# Force the ColorRect and its child Label to be invisible at the start
	color_rect.modulate.a = 0.0

func change_scene(target_path: String, duration: float = 1.0) -> void:
	# 1. Fade to black
	var tween := create_tween()
	tween.tween_property(color_rect, "modulate:a", 1.4, duration)
	await tween.finished
	
	# 2. Switch to the new scene
	get_tree().change_scene_to_file(target_path)
	if target_path.contains("main_menu"): # Replace with your main menu file name
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# 3. Fade back into the new scene
	var fade_in := create_tween()
	fade_in.tween_property(color_rect, "modulate:a", 0.0, duration)
