class_name MeleeWeapon
extends Area2D

@export var slash_sprite: Sprite2D

var targets: Array[Node]

func _ready() -> void:
	body_entered.connect(add_target)
	body_exited.connect(remove_target)

func attack() -> void:
	for t in targets:
		t.damageable.damage(1)

func add_target(body: Node2D) -> void:
	if "damageable" in body and body.damageable:
		targets.append(body)

func remove_target(body: Node2D) -> void:
	if "damageable" in body and body.damageable:
		targets.erase(body)
