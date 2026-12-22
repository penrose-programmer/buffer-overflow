class_name Enemy
extends CharacterBody2D

@export_category("Parameters")
@export var behaviour: EnemyBehaviour

@export_category("Nodes")
@export var trigger: Area2D
@export var anim: AnimationPlayer

var damageable: Damageable

var player: Player

func _ready() -> void:
	damageable = Damageable.new()
	damageable.set_name("Damageable")
	add_child(damageable)
	
	player = get_tree().get_first_node_in_group("Player")
	
	behaviour = behaviour.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
	behaviour.initialise(self)
	behaviour.ready()

func _process(delta: float) -> void:
	if behaviour:
		behaviour.update(delta)
