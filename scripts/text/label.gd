extends Label
#region vars
var slimepit0 = preload("res://scenes/worldsfps/Slimepit0.tscn").instantiate()
@onready var start_vagabond: Button = $"../StartVagabond"
@onready var start_knight: Button = $"../StartKnight"
@onready var start_acrobat: Button = $"../StartAcrobat"
@onready var canvas_layer: CanvasLayer = $".."
@onready var tba_mode_test: Node2D = $"../.."
#endregion

#region initialize
# Called when the node enters the scene tree for the first time.
func _ready() -> void: 
	preset()
func preset():
	visible_ratio = 0
#endregion

#region textscroll and button pop-in
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if visible_ratio == 1:
		show_starts()
		return
	scrollypop(delta)
func scrollypop(delta):
	visible_ratio += 1 * delta
#endregion

func show_starts(): #//class selection buttons
	start_vagabond.show()
	start_knight.show()
	start_acrobat.show()

#region startbuttons
func _on_start_vagabond_pressed() -> void:
	Playerclass.playerclass = 1
	canvas_layer.hide()
	get_tree().root.add_child(slimepit0)
	tba_mode_test.queue_free()
func _on_start_knight_pressed() -> void:
	Playerclass.playerclass = 2
	canvas_layer.hide()
	get_tree().root.add_child(slimepit0)
	tba_mode_test.queue_free()
func _on_start_acrobat_pressed() -> void:
	Playerclass.playerclass = 3
	canvas_layer.hide()
	get_tree().root.add_child(slimepit0)
	tba_mode_test.queue_free()
#endregion
