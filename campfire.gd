#@tool
#extends MeshInstance3D
#var forward_dir :Vector3 
#
#func _on_timer_timeout() -> void:
	#forward_dir = transform.basis.y.normalized()
	#global_rotate(forward_dir, -1.5708)
	#
