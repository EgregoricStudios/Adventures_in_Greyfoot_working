extends CollisionShape3D


func _on_area_3d_area_entered(area: Area3D) -> void:
	area.hurt(500)
