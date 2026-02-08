extends RayCast3D
@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")

func _process(_delta: float) -> void:
	look_at_player()

func look_at_player():
	var target = player.position
	look_at(target)
