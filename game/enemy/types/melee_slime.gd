class_name MeleeSlime
extends EnemyBehaviour

signal player_detected
signal player_lost

const IDLE: String = "Idle"
const CHASE: String = "Chase"
const HURT: String = "Hurt"
const RECOVER: String = "Recover"

@export var chase_speed: float = 1024.0
@export var hurt_time: float = 0.2

@export var knockback_config: KnockbackConfig

var player: Player
var knockback: Knockback

var hurt_timer: float

var hsm: LimboHSM

var idle_state: LimboState
var chase_state: LimboState
var hurt_state: LimboState

func ready() -> void:
	_init_hsm()
	
	player_detected.connect(_on_player_detected)
	player_lost.connect(_on_player_lost)
	
	actor.damageable.damaged.connect(_on_damageable_damaged)
	actor.damageable.killed.connect(_on_damageable_killed)
	
	knockback = Knockback.new(knockback_config)
	
	actor.trigger.body_entered.connect(_on_trigger_body_entered)
	actor.trigger.body_exited.connect(_on_trigger_body_exited)
	
	player = actor.get_tree().get_first_node_in_group("Player")

func _init_hsm() -> void:
	hsm = LimboHSM.new()
	actor.add_child(hsm)
	
	idle_state = LimboState.new()
	idle_state.call_on_update(_idle_update)
	hsm.add_child(idle_state)
	
	chase_state = LimboState.new()
	chase_state.call_on_update(_chase_update)
	hsm.add_child(chase_state)
	
	hurt_state = LimboState.new()
	hurt_state.call_on_enter(_hurt_enter)
	hurt_state.call_on_update(_hurt_update)
	hsm.add_child(hurt_state)
	
	hsm.add_transition(idle_state, chase_state, CHASE)
	hsm.add_transition(chase_state, idle_state, IDLE)
	hsm.add_transition(hsm.ANYSTATE, hurt_state, HURT)
	hsm.add_transition(hurt_state, chase_state, RECOVER)
	
	hsm.set_initial_state(idle_state)
	
	hsm.initialize(actor)
	hsm.set_active(true)

func update(_delta: float) -> void:
	pass

func _idle_update(_delta: float) -> void:
	actor.velocity = lerp(actor.velocity, Vector2.ZERO, 0.1)
	actor.move_and_slide()

func _chase_update(_delta: float) -> void:
	var enemy_dir := (player.global_position - actor.global_position).normalized()
	actor.velocity = enemy_dir * chase_speed
	actor.move_and_slide()

func _hurt_enter() -> void:
	hurt_timer = hurt_time

func _hurt_update(delta: float) -> void:
	knockback.update(delta)
	actor.velocity = knockback.velocity
	actor.move_and_slide()
	
	hurt_timer -= delta
	
	if hurt_timer <= 0.0:
		hsm.dispatch(RECOVER)

func _on_player_detected() -> void:
	hsm.dispatch(CHASE)

func _on_player_lost() -> void:
	hsm.dispatch(IDLE)

func _on_damageable_damaged(hit: HitInfo) -> void:
	actor.anim.play("hit_flash")
	knockback.apply(hit, actor.global_position)
	hsm.dispatch(HURT)

func _on_damageable_killed() -> void:
	actor.queue_free()

func _on_trigger_body_entered(body: Node2D) -> void:
	if body == player:
		player_detected.emit()

func _on_trigger_body_exited(body: Node2D) -> void:
	if body == player:
		player_lost.emit()
