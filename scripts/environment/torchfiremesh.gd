@tool
extends Node3D
var forward_dir :Vector3

func _physics_process(delta: float) -> void:
	spin(delta)

func spin(delta):
	forward_dir = transform.basis.y.normalized()
	rotate(forward_dir, -3 * delta)
