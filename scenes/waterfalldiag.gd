@tool
extends MeshInstance3D

var scroll :Vector3 = Vector3(0,0,0)

func _process(delta):
	scroll.y += 0.3 * delta 
	scroll.x -= 0.3 * delta 
	get_active_material(0).set_uv1_offset(scroll)
