class_name ProjectileWeapon
extends Node

@export var bullet_scene: PackedScene

func attack(spawn_pos: Vector2, target_pos: Vector2) -> void:
	var instance = bullet_scene.instantiate() as Node2D
	instance.global_position = spawn_pos
	instance.look_at(target_pos)
	get_tree().root.add_child(instance)
