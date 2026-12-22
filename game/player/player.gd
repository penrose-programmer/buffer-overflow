class_name Player
extends CharacterBody2D

@export_category("Paramaters")
@export var move_speed: float = 2048.0
@export var attack_speed: float = 0.4

@export_category("Nodes")
@export var collider: CollisionShape2D
@export var melee_weapon: MeleeWeapon
@export var anim: AnimationPlayer

var move_input: Vector2 = Vector2.DOWN
var attack_timer: float

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and attack_timer <= 0.0:
		attack_timer = attack_speed
		_player_attack()

func _process(delta: float) -> void:
	attack_timer -= delta

func _physics_process(_delta: float) -> void:
	move_input = Input.get_vector("move_left", "move_right", "move_up", "move_down").normalized()
	velocity = move_input * move_speed
	move_and_slide()

func _player_attack() -> void:
	var mouse_pos := get_global_mouse_position()
	var attack_dir := (mouse_pos - global_position).normalized()
	melee_weapon.look_at(global_position + attack_dir)
	melee_weapon.attack()
	anim.play("attack")
