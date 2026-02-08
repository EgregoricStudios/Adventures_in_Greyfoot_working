extends CharacterBody3D

@export var SPEED = 5.0
@export var JUMP_VELOCITY = 4.5
@export var MOUSE_SENS = 0.2
var double_jumped = false

@onready var player_collision_standing: CollisionShape3D = $PlayerCollisionStanding
@onready var headbonkscan: RayCast3D = $Headbonkscan
@onready var footbonkscan_3d: ShapeCast3D = $PlayerCollisionCrouching/Footbonkscan3d
@onready var footbonkscanlong_3d: ShapeCast3D = $PlayerCollisionCrouching/Footbonkscanlong3d

@onready var head: Node3D = $Head

const DEFAULTSPEED = 4
var health = max(100, 0)
var dead = false

func _ready() -> void:
	health = max(150, 0)
	SPEED = DEFAULTSPEED

func _input(event):
	if dead:
		return
		
	if event is InputEventMouseMotion:
		rotation_degrees.y -= event.relative.x * MOUSE_SENS
 
func _physics_process(delta: float) -> void:
	if dead:
		return
		
	if Input.is_action_just_pressed("sprint"):
		SPEED = SPEED * 1.5
	if Input.is_action_just_released("sprint"):
		SPEED = DEFAULTSPEED
		
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		#elif !double_jumped: #enable this to double jump
		#	velocity.y = JUMP_VELOCITY
		#	double_jumped = true
	if is_on_floor() and double_jumped:
		double_jumped = false
	
	var input_dir := Input.get_vector("move_left", "move_right", "move_forwards", "move_backwards")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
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
