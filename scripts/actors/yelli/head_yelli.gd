extends Node3D
# inputs for switching weapons are
# first_slot
# second_slot
# third_slot

@export var MOUSE_SENS = 0.2

#hurtknife
@onready var hurtknifeshotsound: AudioStreamPlayer = $CanvasLayer/Hurtknife/Hurtknifeshotsound
@onready var hurtknifehitsound: AudioStreamPlayer = $CanvasLayer/Hurtknife/Hurtknifehitsound
@onready var hurtknife_frames: AnimatedSprite2D = $CanvasLayer/Hurtknife/HurtknifeFrames
@onready var hurtknife_scan: RayCast3D = $HurtknifeScan
var hurtknifeanimdone = true

#hurtsword
@onready var hurtswordshotsound: AudioStreamPlayer = $CanvasLayer/Hurtsword/Hurtswordshotsound
@onready var hurtswordhitsound: AudioStreamPlayer = $CanvasLayer/Hurtsword/Hurtswordhitsound
@onready var hurtsword_frames: AnimatedSprite2D = $CanvasLayer/Hurtsword/HurtswordFrames
@onready var hurtsword_area_3d: Area3D = $hurtsworddetect/hurtsword_area_3d
@onready var hurtswordhurtbox: CollisionShape3D = $hurtsworddetect/hurtsword_area_3d/hurtswordhurtbox
@onready var hurtsworddetect: Node3D = $hurtsworddetect
@onready var hurtsword_recover_frames: AnimatedSprite2D = $CanvasLayer/Hurtsword/HurtswordRecoverFrames
var hurtswordanimdone = true
var hurtswordrecoveranimdone = true


@export var min_angle = -80
@export var max_angle = 90

var dead = false

var weapon := 0 # 1 = killblaster | 2 = killstaff | 3 = hurtstick

func _input(event):
	if !dead:
		if event is InputEventMouseMotion:
			rotation_degrees.x -= event.relative.y * MOUSE_SENS
			rotation_degrees.x = clamp(rotation_degrees.x, min_angle, max_angle)

func _ready():
	hurtsworddetect.transform.origin.y = 100000
	hurtsword_frames.animation_finished.connect(shoot_hurtsword_anim_done)
	hurtsword_recover_frames.animation_finished.connect(recover_hurtsword_anim_done)
	hurtknife_frames.animation_finished.connect(shoot_hurtknife_anim_done)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	$CanvasLayer/DeadScreen/Panel/Button.button_up.connect(restart)

func _process(_delta):
	if Input.is_action_just_pressed("exit"):
		get_tree().quit()
	if Input.is_action_just_pressed("restart"):
		restart()

	if dead: #terminate process
		return

	if weapon != 0: #CHANGE DRAWN WEAPON
		if weapon != 1:
			$CanvasLayer/Hurtknife/HurtknifeFrames.hide()
		if weapon != 2:
			$CanvasLayer/Hurtsword/HurtswordFrames.hide()
			$CanvasLayer/Hurtsword/HurtswordRecoverFrames.hide()
		if weapon != 3:
			$CanvasLayer/Dragonyell/DragonyellFrames.hide()
	if Input.is_action_just_pressed("first_slot"): #equip weapon "1"
		weapon = 1
		$CanvasLayer/Hurtknife/HurtknifeFrames.show()
	if Input.is_action_just_pressed("second_slot"): #equip weapon "2"
		weapon = 2
		$CanvasLayer/Hurtsword/HurtswordFrames.show()
	if Input.is_action_just_pressed("third_slot"): #equip weapon "3"
		weapon = 3
		$CanvasLayer/Hurtstick/HurtstickFrames.show()
	if Input.is_action_pressed("shoot"): #shoot or swing weapon
		match weapon:
			1:
				shoot_hurtknife()
			2:
				shoot_hurtsword()
			3:
				#if $"..".energy >= 20:
					#shoot_dragonyell()
				#else:
					#shoot_punch()
				pass

func shoot_hurtknife():
	if weapon == 1 and hurtknifeanimdone == true:
		hurtknifeanimdone = false
		hurtknife_frames.play("attack")
		hurtknifeshotsound.play()
		if hurtknife_scan.is_colliding() and hurtknife_scan.get_collider().has_method("hurt"):
			hurtknife_scan.get_collider().hurt(20)
func shoot_hurtknife_anim_done():
	hurtknifeanimdone = true
	hurtknife_frames.play("idle")

func shoot_hurtsword():
	if weapon == 2 and hurtswordanimdone == true and hurtswordrecoveranimdone == true:
		hurtswordanimdone = false
		hurtsword_frames.play("attack")
		hurtswordshotsound.play()
		hurtsworddetect.transform.origin.y = 0
func _on_hurtsword_area_3d_area_entered(Area: Area3D):
	if !hurtswordanimdone and weapon == 2:
		hurtswordhitsound.play()
		Area.hurt(80)
func shoot_hurtsword_anim_done():
	hurtsword_recover_frames.play("recover")
	hurtswordanimdone = true
	hurtswordrecoveranimdone = false
	hurtsword_frames.hide()
	hurtsword_recover_frames.show()
	hurtsworddetect.transform.origin.y = 100000
func recover_hurtsword_anim_done():
	if weapon == 2:
		hurtsword_frames.show()
	hurtsword_recover_frames.hide()
	hurtsword_frames.play("idle")
	hurtswordrecoveranimdone = true


func _on_player_playerkill() -> void:
	dead = true
	$CanvasLayer/DeadScreen.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func restart():
	get_tree().reload_current_scene()
