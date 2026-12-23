class_name Damageable
extends Node

signal health_changed(health: int)
signal damaged(hit: HitInfo)
signal killed

var max_health: int = 3
var health: int

var is_active: bool = true

func _ready() -> void:
	set_health(max_health)

func set_health(x: int) -> void:
	health = x
	health_changed.emit(health)

func damage(hit: HitInfo) -> void:
	if !is_active:
		return
	
	set_health(health - hit.damage)
	damaged.emit(hit)
	
	if health <= 0:
		kill()

func kill() -> void:
	killed.emit()

func set_active(x: bool) -> void:
	is_active = x
