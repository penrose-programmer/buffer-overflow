class_name EnemyBehaviour
extends Resource

var actor: Enemy

func initialise(target: Enemy) -> void:
	actor = target

func ready() -> void:
	pass

func update(delta: float) -> void:
	pass
