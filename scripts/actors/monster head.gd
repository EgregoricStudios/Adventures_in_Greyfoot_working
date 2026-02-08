extends Node3D

#region definitions
@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")
@export var attack_range = 2.0
var dead = false
var anim_done = false
var attacking = false
@onready var animated_sprite_3d: AnimatedSprite3D = $"../AnimatedSprite3D"
#endregion

func attackplayer() -> void: #//to kill a mockingplayer
	if dead:
		return
	var dist_to_player = global_position.distance_to(player.global_position)
	if dist_to_player > attack_range:
		animated_sprite_3d.play("Walk")
		return
	if attacking:
		return
	animated_sprite_3d.play("attack")
	attacking = true

func _on_character_body_3d_placeholder_dead() -> void: #//transfers death to processor
	dead = true

func _process(_delta: float) -> void: #handles attacks and plays walking animation
	if !dead:
		attackplayer()
	if dead:
		return
	var dist_to_player = global_position.distance_to(player.global_position)
	if dist_to_player > attack_range:
		animated_sprite_3d.play("Walk")
		attacking = false
		return

func _on_animated_sprite_3d_animation_finished() -> void: #//decides what to do next when an animation stops
	if dead:
		return
	animated_sprite_3d.play("Walk")
	var query = PhysicsRayQueryParameters3D.create(global_position, player.global_position, 1)
	var result = get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		#player.kill()
		player.hurt(21)
	anim_done = true
	attacking = false
