class_name Damageable
extends Node

signal damaged(hit: HitInfo)
signal killed

var max_health: int = 3
var health: int

func _ready() -> void:
	health = max_health

func damage(hit: HitInfo) -> void:
	health -= hit.damage
	damaged.emit(hit)
	
	if health <= 0:
		kill()

func kill() -> void:
	killed.emit()
