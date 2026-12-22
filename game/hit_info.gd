class_name HitInfo
extends RefCounted

var source: Node2D
var damage: int
var force: float

func _init(p_source: Node2D, p_damage: int, p_force: float) -> void:
	source = p_source
	damage = p_damage
	force = p_force
