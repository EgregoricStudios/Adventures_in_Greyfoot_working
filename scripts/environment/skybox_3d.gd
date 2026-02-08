extends MeshInstance3D

@onready var player: CharacterBody3D = $"../../player"

func _ready() -> void:
	show()
	
func _process(_delta: float) -> void:
	global_position = player.global_position
