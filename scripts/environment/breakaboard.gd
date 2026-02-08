extends StaticBody3D

@onready var breaksound: AudioStreamPlayer3D = $"../AudioStreamPlayer3D"

func hurt(_int):
	breaksound.play()
	queue_free()
