extends CollisionShape3D

@onready var killblasterammopickup: Node3D = $"../.."


func _on_pistolpickbox_area_entered(area: Area3D) -> void:
	area.stambarpickup(20)
	killblasterammopickup.queue_free()
