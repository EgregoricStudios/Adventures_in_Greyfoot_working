extends Node3D

#region vars and consts
@onready var ray_cast_3d: RayCast3D = $Area3D/RayCast3D
@onready var hurtybit: Area3D = $Area3D
@onready var head: Node3D = get_tree().get_first_node_in_group("head")
@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var node_3d: Node3D = $"."
@onready var sprite_3d: AnimatedSprite3D = $AnimatedSprite3D
@onready var forward_dir :Vector3 = Vector3 (0,0,0)
@onready var timer_2: Timer = $Timer2

var last :Vector3 = Vector3 (0,0,0)

var hit = false
var deactivated = false
var damage = 40
const stopped :Vector3 = Vector3 (0, 0, 0)
#endregion

func _ready() -> void:
	sprite_3d.play("default")

func _physics_process(delta):
	if !hit:
		fly(delta)
func fly(delta): #travel and detection
	forward_dir = global_transform.basis.z.normalized()
	global_translate(-forward_dir * delta * 20)
	ray_cast_3d.target_position.y = -forward_dir.length() 
	sprite_3d.global_rotate(forward_dir, -10 * delta)
	if ray_cast_3d.is_colliding():
		var impactor = ray_cast_3d.get_collider()
		impact(impactor)
func _on_area_3d_body_entered(impactor: Node3D) -> void: #detection
	impact(impactor)
func _on_area_3d_area_entered(impactor: Area3D) -> void: #detection
	impact(impactor)

func impact(impactor):
	if hit:
		return
	hit = true
	if impactor.has_method("hurt"):
		impactor.hurt(damage)
	sprite_3d.play("splat")

func _on_timer_timeout() -> void: #delayed draw
	sprite_3d.show()

func _on_timer_2_timeout() -> void: #expire
	queue_free()
func _on_animated_sprite_3d_animation_finished() -> void: #selfdelete
	queue_free()
