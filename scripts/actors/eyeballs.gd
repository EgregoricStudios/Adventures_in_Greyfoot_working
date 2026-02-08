extends RayCast3D
@onready var monster: CharacterBody3D = $".."
@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")

func _physics_process(_delta: float) -> void:
	lookit_player()

func lookit_player():
	var target = player.global_position + Vector3(0, 1, 0)
	look_at(target)
	if is_colliding():
		if get_collider().is_in_group("player"):
			if !monster.noticed_player:
				monster.notice()
			monster.can_see_player = true
		elif !get_collider().is_in_group("player"):
			monster.can_see_player = false
