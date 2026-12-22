class_name Knockback
extends RefCounted

var velocity: Vector2 = Vector2.ZERO
var _config: KnockbackConfig

func _init(config: KnockbackConfig) -> void:
	_config = config

func apply(hit: HitInfo, target_pos: Vector2) -> void:
	if hit.force <= 0.0 or _config.resistance <= 0.0:
		return
	var dir := (target_pos - hit.source.global_position).normalized()
	velocity = dir * hit.force

func update(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, _config.decay * delta)
