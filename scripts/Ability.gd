class_name Ability
extends Resource

@export var name: String
@export var damage: int
@export var cost: int
@export var cooldown: float
@export var speed: float
@export var max_range: int
@export var start_pos: Vector3

@export var projectile_scene: PackedScene

func cast(player: CharacterBody3D, target: Vector3) -> void:
	if projectile_scene == null:
		return
	
	var projectile = projectile_scene.instantiate()
	player.get_tree().current_scene.add_child(projectile)
	
	var dir = (target - player.global_transform.origin)
	dir.y = 0
	dir = dir.normalized()
	
	projectile.global_position = player.global_transform.origin
	projectile.start_pos = player.global_transform.origin
	projectile.direction = dir
	projectile.speed = speed
	projectile.damage = damage
	projectile.max_range = max_range
