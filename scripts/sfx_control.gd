extends HSlider

@export var audio_bus_name: String = "SFX"
var audio_bus_id: int

func _ready() -> void:
	audio_bus_id = AudioServer.get_bus_index(audio_bus_name)
	
	# Sync the slider position without triggering _on_value_changed
	set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(audio_bus_id)))
	
	# Ensure the signal is connected
	if not value_changed.is_connected(_on_value_changed):
		value_changed.connect(_on_value_changed)

func _on_value_changed(new_value: float) -> void:
	var db = linear_to_db(new_value)
	AudioServer.set_bus_volume_db(audio_bus_id, db)
