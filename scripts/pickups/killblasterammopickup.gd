extends Node3D

func _ready() -> void:
	if Playerclass.playerclass == 2:
		queue_free()

func _on_area_3d_body_entered(body: Node3D) -> void:
	body.stambarpickup(20)
	queue_free()
