extends CharacterBody3D

var moving = false
var direction :Vector3 = Vector3(0, 0, 0)
var stop_obstacle_avoidance = false
var noticed_player = false
var can_see_player = false
var dead = false
var player_lost = false
var health = max(100, 0)
var JUMP_VELOCITY = 4.5
#var movement_target_position: Vector3 = self.global_position

@onready var animated_sprite_3d = $AnimatedSprite3D
@onready var node_3d: Node3D = $Node3D
@onready var collision: CollisionShape3D = $Collision
@onready var character_body_3d: CharacterBody3D = $"."
@onready var eyeline: RayCast3D = $Eyeline
@onready var waistline: RayCast3D = $Waistline
@onready var eyeballs: RayCast3D = $Eyeballs
@onready var testmonsterhurt: Area3D = $testmonsterhurt
@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var ray_cast_3d: RayCast3D = $RayCast3D
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var player_last_known = self.global_position
#@onready var toward_player_last_known = self.global_position

@export var move_speed = 2.0
@export var attack_range = 2.0

signal placeholder_dead

func _ready() -> void:
	navigation_agent.path_desired_distance = 0.5
	navigation_agent.target_desired_distance = 0.5
	call_deferred("actor_setup")
	
func actor_setup():
	await get_tree().physics_frame
	set_movement_target(player_last_known)

func set_movement_target(movement_target: Vector3):
	navigation_agent.set_target_position(movement_target)

func _process(_delta: float) -> void:
	if !noticed_player and ray_cast_3d.is_colliding() and ray_cast_3d.get_collider().is_in_group("monsters"):
		if ray_cast_3d.get_collider().noticed_player:
			noticed_player = true
			player_last_known = ray_cast_3d.get_collider().player_last_known
			navigation_agent.set_target_position(player_last_known)

func _physics_process(delta: float) -> void:
	if !dead and noticed_player:
		if !can_see_player and !player_lost:
			player_lost = true
			player_last_known = player.global_position
			navigation_agent.set_target_position(player_last_known)
		#if player_lost:
			#toward_player_last_known = (player_last_known - global_position).normalized()
			#pass
		if can_see_player:
			player_lost = false
			navigation_agent.set_target_position(player.global_position)
		if !is_on_floor():
			velocity += get_gravity() * delta
		if navigation_agent.is_navigation_finished():
			return
		var current_agent_position: Vector3 = global_position
		var next_path_position: Vector3 = navigation_agent.get_next_path_position()
		velocity.z = current_agent_position.direction_to(next_path_position).z * move_speed
		velocity.x = current_agent_position.direction_to(next_path_position).x * move_speed
		if is_on_floor() and !eyeline.is_colliding() and waistline.is_colliding():
			velocity.y = JUMP_VELOCITY
		if can_see_player and velocity.z == 0 and velocity.x == 0:
			direction = (player.global_position - global_position).normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
		if !can_see_player and velocity.z == 0 and velocity.x == 0:
			if position != player_last_known:
				direction = (player_last_known - global_position).normalized()
				velocity.x = direction.x * move_speed
				velocity.z = direction.z * move_speed
		if waistline.is_colliding() and !waistline.get_collider().has_method("hurt"):
			velocity.y = 2
	move_and_slide()

func kill():
	dead = true
	placeholder_dead.emit()
	testmonsterhurt.queue_free()
	node_3d.queue_free()
	eyeline.queue_free()
	waistline.queue_free()
	animated_sprite_3d.play("death")
	$DeathSound.play()
	character_body_3d.set_collision_mask(1)
	character_body_3d.set_collision_layer(0)
	velocity.x = 0
	velocity.z = 0

func hurt(healthdiff: int):
	if !dead:
		player_last_known = player.global_position
		health -= healthdiff
		if health <= 0:
			kill()
			return
		notice()

func notice():
	noticed_player = true
