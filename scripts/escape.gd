extends Button

@onready var click: AudioStreamPlayer2D = $click

func _ready() -> void:
	if not pressed.is_connected(_on_pressed):
		pressed.connect(_on_pressed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_pressed()

func _on_pressed() -> void:
	play_click()
	SceneTransition.change_scene("res://Others/main_menu.tscn")

func play_click() -> void:
	if click and click.stream:
		# Move the audio player to root so it survives the scene change
		click.reparent(get_tree().root)
		click.play()
		click.finished.connect(click.queue_free)
