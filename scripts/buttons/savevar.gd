extends Button

func _pressed() -> void:
	#Loadtest.save()
	#await get_tree().create_timer(0.1).timeout
	Loadtest.save_game()
