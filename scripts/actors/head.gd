extends Node3D
#region vars
# inputs for switching weapons are
# first_slot
# second_slot
# third_slot
@onready var use_button: RayCast3D = $use_button

@export var MOUSE_SENS = 0.2

#killblaster
@onready var killblaster_scan: RayCast3D = $KillblasterScan
@onready var player: CharacterBody3D = $".."
@onready var head: Node3D = $"."
@onready var killblaster_frames: AnimatedSprite2D = $CanvasLayer/Killblaster/KillblasterFrames
@onready var killblastershotsound: AudioStreamPlayer = $CanvasLayer/Killblaster/Killblastershotsound
@onready var killblasterempty: AudioStreamPlayer = $CanvasLayer/Killblaster/Killblasterempty
@onready var killblaster: Control = $CanvasLayer/Killblaster
var killblasteranimdone = false
var killblasteranimalmostdone = true
var hasshot = true
var stambar :float = max(100, 0)
var killblasterpouff = preload ("res://scenes/particles/killblasterpouff.tscn")
var testbullet = preload ("res://scenes/projectiles/playerarrow1.tscn")
var atestbullet = testbullet.instantiate()
var killblasterpouffs = killblasterpouff.instantiate()

#killstaff
@onready var killstaff_scan: RayCast3D = $KillstaffScan
@onready var killstaff_frames: AnimatedSprite2D = $CanvasLayer/Killstaff/KillstaffFrames
@onready var killstaffshotsound: AudioStreamPlayer = $CanvasLayer/Killstaff/Killstaffshotsound
var killstaffanimdone = true
const TESTPOUFF = preload("res://scenes/particles/testpouff.tscn")
const MAGICBOLT = preload("res://scenes/projectiles/magicbolt.tscn")
var amagicbolt = MAGICBOLT.instantiate()

#hurtstick
@onready var hurtstickshotsound: AudioStreamPlayer = $CanvasLayer/Hurtstick/Hurtstickshotsound
@onready var hurtstickhitsound: AudioStreamPlayer = $CanvasLayer/Hurtstick/Hurtstickhitsound
@onready var hurtstick_frames: AnimatedSprite2D = $CanvasLayer/Hurtstick/HurtstickFrames
@onready var hurtstickdetect: Node3D = $hurtstickdetect
var attackingwithhurtstick = false
var hurtstickanimdone = true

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
@onready var hurtsworddetect: Node3D = $hurtsworddetect
@onready var hurtsword_recover_frames: AnimatedSprite2D = $CanvasLayer/Hurtsword/HurtswordRecoverFrames
var hurtswordanimdone = true
var hurtswordrecoveranimdone = true


@export var min_angle = -80
@export var max_angle = 80

var dead = false

var weapon := 0 # 1 = killblaster | 2 = killstaff | 3 = hurtstick
#endregion
#region vertical look mouse
func _input(event):
	if !dead and event is InputEventMouseMotion:
		lookupdownmouse(event)

func lookupdownmouse(event):
	rotation_degrees.x -= event.relative.y * MOUSE_SENS
	rotation_degrees.x = clamp(rotation_degrees.x, min_angle, max_angle)
#endregion
#region vertical look controller
func _physics_process(_delta: float) -> void:
	if InputEventJoypadMotion:
		lookupdown()

func lookupdown():
	rotation_degrees.x -= Input.get_axis("look_up", "look_down")
#endregion
#region readyops
func _ready():
	stambar = 20
	hurtstickdetect.transform.origin.y = 100000
	hurtsworddetect.transform.origin.y = 100000
	killblaster_frames.animation_finished.connect(shoot_killblaster_anim_done)
	killstaff_frames.animation_finished.connect(shoot_killstaff_anim_done)
	hurtstick_frames.animation_finished.connect(shoot_hurtstick_anim_done)
	hurtsword_frames.animation_finished.connect(shoot_hurtsword_anim_done)
	hurtsword_recover_frames.animation_finished.connect(recover_hurtsword_anim_done)
	hurtknife_frames.animation_finished.connect(shoot_hurtknife_anim_done)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if Playerclass.playerclass == 2:
		$CanvasLayer/Killstaff.queue_free()
		$CanvasLayer/Killblaster.queue_free()
		$KillblasterScan.queue_free()
		$KillstaffScan.queue_free()
	$CanvasLayer/DeadScreen/Panel/Button.button_up.connect(restart)
#endregion

func _process(delta):
	if Input.is_action_just_pressed("exit"):
		logoff()
	if Input.is_action_just_pressed("restart"):
		restart()
	if dead: #terminate process
		return
	if stambar < 20:
		regen_stambar(delta)
	if weapon != 0: #CHANGE DRAWN WEAPON
		if weapon != 1 and Playerclass.playerclass == 2:
			$CanvasLayer/Hurtknife/HurtknifeFrames.hide()
		if weapon != 1 and !Playerclass.playerclass == 2:
			$CanvasLayer/Killblaster/KillblasterFrames.hide()
		if weapon != 2 and !Playerclass.playerclass == 2:
			$CanvasLayer/Killstaff/KillstaffFrames.hide()
		if weapon != 2 and Playerclass.playerclass == 2:
			$CanvasLayer/Hurtsword/HurtswordFrames.hide()
			$CanvasLayer/Hurtsword/HurtswordRecoverFrames.hide()
		if weapon != 3:
			$CanvasLayer/Hurtstick/HurtstickFrames.hide()
	if Input.is_action_just_pressed("first_slot"): #equip weapon "1"
		weapon = 1
		if Playerclass.playerclass == 2:
			$CanvasLayer/Hurtknife/HurtknifeFrames.show()
		else:
			$CanvasLayer/Killblaster/KillblasterFrames.show()
	if Input.is_action_just_pressed("second_slot"): #equip weapon "2"
		weapon = 2
		if Playerclass.playerclass == 2:
			$CanvasLayer/Hurtsword/HurtswordFrames.show()
		else:
			$CanvasLayer/Killstaff/KillstaffFrames.show()
	if Input.is_action_just_pressed("third_slot"): #equip weapon "3"
		weapon = 3
		$CanvasLayer/Hurtstick/HurtstickFrames.show()
	if Input.is_action_pressed("shoot"): #shoot or swing weapon
		match weapon:
			1:
				if Playerclass.playerclass == 2:
					shoot_hurtknife()
				else:
					shoot_killblaster()
			2:
				if Playerclass.playerclass == 2:
					shoot_hurtsword()
				else:
					shoot_killstaff()
			3:
				shoot_hurtstick()
	if Input.is_action_pressed("interact"):
		if use_button.is_colliding() and use_button.get_collider().has_method("interact"):
			use_button.get_collider().interact()
		elif use_button.is_colliding() and use_button.get_collider().has_method("hurt"):
			use_button.get_collider().hurt(0)

func shoot_killblaster():
	if weapon == 1 and !killblasteranimdone and killblasteranimalmostdone and stambar >= 5:
		killblaster_frames.play("shoot_killblaster")
	if weapon == 1 and killblasteranimdone and stambar >= 5:
		killblastershotsound.play()
		atestbullet = testbullet.instantiate()
		player.add_sibling(atestbullet)
		atestbullet.global_transform = head.global_transform
		stambar -= 1
		killblasteranimdone = false
		killblasteranimalmostdone = false
		killblaster_frames.play("new_animation")
		hasshot = true
func shoot_killblaster_anim_done():
	if !killblasteranimalmostdone:
		killblasteranimalmostdone = true
	elif !killblasteranimdone:
		killblasteranimdone = true
	if !killblasteranimalmostdone and killblasteranimdone:
		killblaster_frames.play("idle_killblaster")
		hasshot = false


func shoot_killstaff():
	if weapon == 2 and killstaffanimdone:
		killstaffanimdone = false
		killstaff_frames.play("shoot_killstaff")
		killstaffshotsound.play()
func shoot_killstaff_anim_done():
	amagicbolt = MAGICBOLT.instantiate()
	player.add_sibling(amagicbolt)
	amagicbolt.global_transform = head.global_transform
	stambar -= 1
	killstaffanimdone = true
	killstaff_frames.play("idle_killstaff")

func shoot_hurtstick():
	if weapon == 3 and hurtstickanimdone:
		hurtstickanimdone = false
		hurtstick_frames.play("shoot_hurtstick")
		hurtstickshotsound.play()
		hurtstickdetect.transform.origin.y = 0
func _on_hurtstick_area_3d_area_entered(Area: Area3D):
	if !hurtstickanimdone and weapon == 3:
		hurtstickhitsound.play()
		Area.hurt(50)
func shoot_hurtstick_anim_done():
	hurtstick_frames.play("idle_hurtstick")
	hurtstickanimdone = true
	hurtstickdetect.transform.origin.y = 100000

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

#region regen stambar
func regen_stambar(delta):
	stambar += 3 * delta
	stambar = min(20, stambar)
#endregion
#region game over, saving and quitting
func _on_player_playerkill() -> void:
	dead = true
	$CanvasLayer/DeadScreen.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func restart():
	get_tree().reload_current_scene()
func logoff():
	get_tree().quit()
#endregion
