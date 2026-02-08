extends RayCast3D
@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")

func _process(_delta: float) -> void:
	var target = player.position + Vector3(0, 1, 0)
	look_at(target)
