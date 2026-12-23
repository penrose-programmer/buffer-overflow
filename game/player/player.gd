class_name Player
extends CharacterBody2D

const HURT: String = "Hurt"
const RECOVER: String = "Recover"

var hsm: LimboHSM

var default_state: LimboState
var hurt_state: LimboState

@export_category("Paramaters")
@export var knockback_config: KnockbackConfig
@export var move_speed: float = 2048.0
@export var health: float = 100.0

@export var attack_speed: float = 0.7
@export var hurt_duration: float = 0.1
@export var invulnerable_duration: float = 0.8

@export_category("Nodes")
@export var collider: CollisionShape2D
@export var melee_weapon: MeleeWeapon
@export var anim: AnimationPlayer

var damageable: Damageable
var knockback: Knockback

var move_input: Vector2 = Vector2.DOWN
var attack_timer: float
var hurt_timer: float

func _ready() -> void:
	damageable = Damageable.new()
	damageable.set_name("Damageable")
	damageable.max_health = health
	add_child(damageable)
	
	damageable.health_changed.connect(_on_damageable_health_changed)
	damageable.damaged.connect(_on_damageable_damaged)
	damageable.killed.connect(_on_damageable_killed)
	
	knockback = Knockback.new(knockback_config)
	
	_init_hsm()

func _init_hsm() -> void:
	hsm = LimboHSM.new()
	add_child(hsm)
	
	default_state = LimboState.new()
	default_state.call_on_update(_default_update)
	hsm.add_child(default_state)
	
	hurt_state = LimboState.new()
	hurt_state.call_on_enter(_hurt_enter)
	hurt_state.call_on_update(_hurt_update)
	hsm.add_child(hurt_state)
	
	hsm.add_transition(default_state, hurt_state, HURT)
	hsm.add_transition(hurt_state, default_state, RECOVER)
	
	hsm.set_initial_state(default_state)
	
	hsm.initialize(self)
	hsm.set_active(true)

func _default_update(delta: float) -> void:
	move_input = Input.get_vector("move_left", "move_right", "move_up", "move_down").normalized()
	velocity = move_input * move_speed
	move_and_slide()
	
	if Input.is_action_pressed("attack") and attack_timer <= 0.0:
		attack_timer = attack_speed
		_player_attack()
	
	attack_timer -= delta

func _hurt_enter() -> void:
	hurt_timer = hurt_duration
	player_invulnerability()

func _hurt_update(delta: float) -> void:
	knockback.update(delta)
	velocity = knockback.velocity
	move_and_slide()
	
	hurt_timer -= delta
	
	if hurt_timer <= 0.0:
		hsm.dispatch(RECOVER)

func _player_attack() -> void:
	var mouse_pos := get_global_mouse_position()
	var attack_dir := (mouse_pos - global_position).normalized()
	melee_weapon.look_at(global_position + attack_dir)
	melee_weapon.attack()
	anim.play("attack")

func _on_damageable_health_changed(h: float) -> void:
	EventBus.player_health_changed.emit(h)
	print(damageable.health)

func _on_damageable_damaged(hit: HitInfo) -> void:
	if damageable.is_active:
		anim.play("hit_flash")
		knockback.apply(hit)
		hsm.dispatch(HURT)

func _on_damageable_killed() -> void:
	EventBus.player_killed.emit()

func player_invulnerability() -> void:
	damageable.set_active(false)
	set_collision_mask_value(3, false)
	await get_tree().create_timer(invulnerable_duration).timeout
	damageable.set_active(true)
	set_collision_mask_value(3, true)
