extends AnimatedSprite3D
@onready var node_3d: Node3D = $".."
var up :Vector3 = Vector3 (0,0.2,0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play("default")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	global_translate(up*delta)


func _on_animation_finished() -> void:
	node_3d.queue_free()
