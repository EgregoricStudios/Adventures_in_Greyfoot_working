extends CharacterBody3D

#region varsconsts
@export var MOUSE_SENS = 0.2
var double_jumped = false

@onready var player_collision_standing: CollisionShape3D = $PlayerCollisionStanding
@onready var headbonkscan: RayCast3D = $Headbonkscan
@onready var footbonkscan_3d: ShapeCast3D = $PlayerCollisionCrouching/Footbonkscan3d
@onready var footbonkscanlong_3d: ShapeCast3D = $PlayerCollisionCrouching/Footbonkscanlong3d

@onready var head: Node3D = $Head

var SPEED = Defaultsandconstants.basespeed
var health = Defaultsandconstants.basehealth
var dead = false
var JUMP_VELOCITY = Defaultsandconstants.basejump
const sprinting: float = 1.5
var can_double_jump = false
#endregion


func _ready() -> void: #//fetch class info and initialize
	if Playerclass.playerclass == 2:
		health = Defaultsandconstants.basehealth * 1.5
		SPEED = Defaultsandconstants.basespeed * 0.8
	if Playerclass.playerclass == 3:
		health = Defaultsandconstants.basehealth * 0.5
		SPEED = Defaultsandconstants.basespeed * 1.2
	if Playerclass.playerclass == 1:
		JUMP_VELOCITY = Defaultsandconstants.basejump * 1.5


func _input(event):
	if dead:
		return
	if event is InputEventMouseMotion:
		rotation_degrees.y -= event.relative.x * MOUSE_SENS
 
func _physics_process(delta: float) -> void:
	var currentspeed: float
	if dead: #//guess I'll die
		return
	
	#region //move and look
	if InputEventJoypadMotion:
		rotation_degrees.y -= Input.get_axis("look_left", "look_right")
	if Input.is_action_pressed("sprint"):
		currentspeed = SPEED * sprinting #//fixed a really funny bug here but you'll never know what it was
	if !Input.is_action_pressed("sprint"):
		currentspeed = SPEED
	var input_dir := Input.get_vector("move_left", "move_right", "move_forwards", "move_backwards")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * currentspeed
		velocity.z = direction.z * currentspeed
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	#endregion
	
	#region //go ahead and JUMP
	if not is_on_floor(): 
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif !double_jumped and can_double_jump:
			velocity.y = JUMP_VELOCITY
			double_jumped = true
	if is_on_floor() and double_jumped:
		double_jumped = false
	#endregion
	
	#region //crouching tiger hidden tiger
	if Input.is_action_just_pressed("crouch"): 
		player_collision_standing.transform.origin.y = 100000
	if !Input.is_action_pressed("crouch") and !headbonkscan.is_colliding() and player_collision_standing.global_position.y > 10000:
		headbonkscan.transform.origin.y = 100000
		if footbonkscan_3d.is_colliding():
			velocity.y = 2
		if !footbonkscan_3d.is_colliding():
			if footbonkscanlong_3d.is_colliding() and !Input.is_action_pressed("jump"):
				velocity.y = 0
			player_collision_standing.transform.origin.y = 1
			headbonkscan.transform.origin.y = 1.5
	#endregion
	
	move_and_slide()

signal playerkill

func kill():
	dead = true
	playerkill.emit()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func hurt(healthdiff: int):
	health -= healthdiff
	if health <= 0:
		kill()

func stambarpickup(stambardiff: int):
	head.stambar += stambardiff
	head.shoot_killblaster_anim_done()
