extends Area3D

@onready var character_body_3d: CharacterBody3D = $".."

func hurt(healthdiff: int):
	character_body_3d.hurt(healthdiff)
