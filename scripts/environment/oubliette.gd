extends RayCast3D

var oldtime: String
var save_me = true
# Called when the node enters the scene tree for the first time.

func _process(_delta: float) -> void:
	if is_colliding() and get_collider().has_signal("playerkill"):
		get_collider().kill()
