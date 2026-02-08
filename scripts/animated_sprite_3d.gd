extends AnimatedSprite3D
@onready var animated_sprite_3d: AnimatedSprite3D = $AnimatedSprite3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	go()

func go():
	play("default")
	animated_sprite_3d.play("default")
