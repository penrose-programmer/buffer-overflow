extends CharacterBody2D

@export_category("Nodes")
@export var anim: AnimationPlayer

var damageable: Damageable

func _ready() -> void:
	damageable = Damageable.new()
	damageable.set_name("Damageable")
	add_child(damageable)
	
	damageable.damaged.connect(_on_damageable_damaged)
	damageable.killed.connect(_on_damageable_killed)

func _on_damageable_damaged() -> void:
	anim.play("hit_flash")
	print("E")

func _on_damageable_killed() -> void:
	queue_free()
