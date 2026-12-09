extends Control

@onready var buttons: VBoxContainer = $Buttons
@onready var set_panel: Panel = $Set_Panel
@onready var click: AudioStreamPlayer2D = $click


# Add this line at the top to declare the variable
@onready var quit_confirmation_dialog: ConfirmationDialog = $ConfirmationDialog

func _ready():
	buttons.visible = true
	set_panel.visible = false
	
func _on_play_pressed() -> void:
	SceneTransition.change_scene("res://Levels/level1.tscn")
	click.play()



func _on_quit_pressed() -> void:
	quit_confirmation_dialog.popup_centered()
	click.play()

func _on_confirmation_dialog_confirmed() -> void:
	get_tree().quit()
	click.play()


func _on_settings_pressed() -> void:
	buttons.visible = false
	set_panel.visible = true
	click.play()
	

func _on_button_pressed() -> void:
	_ready()
