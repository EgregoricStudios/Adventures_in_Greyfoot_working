@tool
extends Node3D
var forward_dir :Vector3 
@onready var mesh_instance_3d_2: MeshInstance3D = $MeshInstance3D2

func _on_timer_timeout() -> void:
	start_spinning()

func start_spinning():
	forward_dir = transform.basis.z.normalized()
	mesh_instance_3d_2.rotate(forward_dir, -1.5708)
