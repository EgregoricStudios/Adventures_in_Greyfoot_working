extends MeshInstance3D


func _ready() -> void:
	if not FileAccess.file_exists("user://savegame.save"):
		print ("no save")
		Loadtest.done = true
		return
	var save_nodes = get_tree().get_nodes_in_group("persist")
	for i in save_nodes:
		i.queue_free()
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	while save_file.get_position() < save_file.get_length():
		var json_string = save_file.get_line()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			print ("parse error", json.get_error_message(), "in", json_string, "at line", json.get_error_line())
			continue
		var node_data = json.data
		var new_object = load(node_data["filename"]).instantiate()
		get_node(node_data["parent"]).add_child.call_deferred(new_object)
		for i in node_data.keys():
			if i == "filename" or i == "parent":
				continue
			new_object.set(i, node_data[i])

func _on_timer_timeout() -> void:
	var save_nodes = get_tree().get_nodes_in_group("persist")
	for node in save_nodes:
		if !node.save_me:
			return
		node.save()


func _on_timer_2_timeout() -> void:
	save_game()

func save_game():
	var save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	var save_nodes = get_tree().get_nodes_in_group("persist")
	for node in save_nodes:
		if node.scene_file_path.is_empty():
			print ("persistent node is not an instanced scene, skipped")
			continue
		if !node.has_method("save"):
			print ("node is missing save() func, skipped")
			continue
		var node_data = node.call("save")
		var json_string = JSON.stringify(node_data)
		save_file.store_line(json_string)
