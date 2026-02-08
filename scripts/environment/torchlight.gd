@tool
extends OmniLight3D
@onready var animated_sprite_3d: AnimatedSprite3D = $AnimatedSprite3D
var a :int 
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	a = animated_sprite_3d.get_frame()
	match a:
		0:
			light_energy = 0.7
		1:
			light_energy = .9
		2:
			light_energy = 0.99
		3:
			light_energy = .89
		4: 
			light_energy = 1.172
		5:
			light_energy = 1.1
		6:
			light_energy = .9
		7:
			light_energy = .8
