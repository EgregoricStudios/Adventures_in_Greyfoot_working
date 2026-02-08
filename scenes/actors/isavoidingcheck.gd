extends RayCast3D

@onready var monster: CharacterBody3D = $".."
@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")
var hitting = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var target = player.global_position + Vector3(0, 1, 0)
	look_at(target)
	if is_colliding() and !get_collider().has_method("hurt"):
		hitting = true
	if !is_colliding() and hitting:
		monster.stop_obstacle_avoidance = true
	if !is_colliding() or is_colliding() and get_collider().has_method("hurt"):
		hitting = false
