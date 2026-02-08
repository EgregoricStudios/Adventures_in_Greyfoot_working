extends MeshInstance3D

@onready var animated_sprite_3d_2: AnimatedSprite3D = $AnimatedSprite3D2
@onready var animated_sprite_3d: AnimatedSprite3D = $AnimatedSprite3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animated_sprite_3d.play("fire1")
	animated_sprite_3d_2.play("fire1")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
