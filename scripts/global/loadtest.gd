extends Node

var done: bool = false

var health: float

var career: String
var experience: int

#region stats
var strength: int
var agility: int
var reslience: int
var intelligence: int
var discipline: int
#endregion

#region questprog
var marsika_smooch_quest: int
var briannan_smooch_quest: int
var yelli_smooch_quest: int
var peasant_affiliation: int
var noble_affiliation: int
var royal_affiliation: int
var player_knows_about_demons: int
var signature_weapon_upgrade_quest: int
#endregion

var money: int 

var current_map

#region whoisdead
var briannan_is_dead: bool
var marsika_is_dead: bool
var yelli_is_dead: bool
#endregion

func _ready() -> void: #initialization
	print(self)
	add_to_group("GVar")

func load(): #//loading the game
	if not FileAccess.file_exists("user://savegame.save"):
		print ("no save")
		Loadtest.done = true
		return
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	while save_file.get_position() < save_file.get_length():
		var json_string = save_file.get_line()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			print ("parse error", json.get_error_message(), "in", json_string, "at line", json.get_error_line())
			continue
		var node_data = json.data
		for i in node_data.keys():
			if i == "filename" or i == "parent":
				continue
			set(i, node_data[i])

func save_game():
	var save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	var save_nodes = get_tree().get_nodes_in_group("GVar")
	for node in save_nodes:
		var node_data = node.save()
		var json_string = JSON.stringify(node_data)
		print(json_string)
		save_file.store_line(json_string)

func save(): #//actual information to be saved
	var save_dict = {
		"done" : done,

		"health" : health,

		"career" : career,
		"experience" : experience,

		"strength" : strength,
		"agility" : agility,
		"resilience" : reslience,
		"intelligence" : intelligence,
		"discipline" : discipline,

		"marsika_smooch_quest" : marsika_smooch_quest,
		"briannan_smooch_quest" : briannan_smooch_quest,
		"yelli_smooch_quest" : yelli_smooch_quest,
		"peasant_affiliation" : peasant_affiliation,
		"noble_affiliation" : noble_affiliation,
		"royal_affiliation" : royal_affiliation,
		"player_knows_about_demons" : player_knows_about_demons,
		"signature_weapon_upgrade_quest" : signature_weapon_upgrade_quest,

		"money" : money,

		"current_map" : current_map,

		"briannan_is_dead" : briannan_is_dead,
		"marsika_is_dead" : marsika_is_dead,
		"yelli_is_dead": yelli_is_dead
	}
	return save_dict
