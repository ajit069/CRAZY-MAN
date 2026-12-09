extends AudioStreamPlayer2D

@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer

func fade_in(duration: float = 2.0) -> void:
	# Start from silence (-80 dB is functionally muted in Godot)
	audio_player.volume_db = -80.0
	audio_player.play()
	
	# Create a tween to animate volume_db to 0.0 dB (or your preferred max volume)
	var tween = create_tween()
	tween.tween_property(audio_player, "volume_db", 0.0, duration)
