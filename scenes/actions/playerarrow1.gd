extends Node3D

#region vars and const
@onready var ray_cast_3d: RayCast3D = $Area3D/RayCast3D
@onready var hurtybit: Area3D = $Area3D
@onready var head: Node3D = get_tree().get_first_node_in_group("head")
@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var node_3d: Node3D = $"."
@onready var sprite_3d: Sprite3D = $Sprite3D
@onready var forward_dir :Vector3 = Vector3 (0,0,0)

var hit = false
var damage = 40
const stopped :Vector3 = Vector3 (0, 0, 0)
#endregion

func _ready() -> void:
	timers() #delayed show to avoid visual flash, plus expiry and self-deletion for old projectiles

func timers():
	await get_tree().create_timer(0.1).timeout #show projectile
	sprite_3d.show()
	await get_tree().create_timer(20).timeout #expire and self-delete
	queue_free()

func _physics_process(delta):
	fly(delta)

func fly(delta): #movement
	forward_dir = global_transform.basis.z.normalized()
	global_translate(-forward_dir * delta * 60)
	ray_cast_3d.target_position.y = -forward_dir.length() 
	sprite_3d.global_rotate(forward_dir, -10 * delta)
	var downward_dir = global_transform.basis.x.normalized()
	if global_rotation.x > -1.2:
		global_rotate(downward_dir, -.2 * delta)
	if ray_cast_3d.is_colliding():
		var impactor = ray_cast_3d.get_collider()
		impact(impactor)

func _on_area_3d_body_entered(impactor: Node3D) -> void:
	impact(impactor)
func _on_area_3d_area_entered(impactor: Area3D) -> void:
	impact(impactor)
func impact(impactor):
	if impactor.has_method("hurt"):
		impactor.hurt(damage)
		queue_free()
	else:
		hurtybit.queue_free()
		ray_cast_3d.queue_free()
		hit = true
		global_translate(stopped)
		set_physics_process(false)
