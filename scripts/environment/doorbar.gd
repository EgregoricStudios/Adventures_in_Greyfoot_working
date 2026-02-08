extends AnimatableBody3D


var slide_open = false
var bar_open = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if slide_open:
		slide(delta)

func interact():
	pass
	slide_open = true
	await get_tree().create_timer(14.6).timeout
	bar_open = true
	set_physics_process(false)

func slide(delta):
	pass
	var globtrans = Vector3(0.2, 0, 0)
	global_translate(globtrans * delta)
