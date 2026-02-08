extends Button

func _ready() -> void:
	$"../Head".play("default")
	$"../Torso".play("default")
	$"../Tail".play("default")
	$"../Specialbits".play("default")
	$"../Feet".play("default")

func _process(delta: float) -> void:
	pass

func _pressed() -> void:
	$"../Head".material.set("shader_param/first_replace_color", Color(0.0, 0.0, 0.0, 1.0))
