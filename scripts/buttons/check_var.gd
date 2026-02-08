extends Button

func _pressed() -> void:
	if Loadtest.experience == 0 or Loadtest.experience:
		print(Loadtest.experience)
	else:
		print("Experience 0 or undefined")
