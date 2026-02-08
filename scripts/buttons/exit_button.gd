extends StaticBody3D


var tbatest = preload("res://scenes/worldstba/node_2d.tscn").instantiate()
@onready var world: Node3D = $".."

func interact():
	get_tree().root.add_child(tbatest)
	world.queue_free()
