class_name RoomGate
extends StaticBody2D

@export var sprite: Sprite2D
@export var collider: CollisionShape2D

func _ready() -> void:
	open()

func open() -> void:
	collider.set_disabled.call_deferred(true)
	sprite.hide()

func close() -> void:
	collider.set_disabled.call_deferred(false)
	sprite.show()
