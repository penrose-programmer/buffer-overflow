extends Node2D

signal encounter_started
signal encounter_ended

const SPAWN: String = "Spawn"
const ENCOUNTER: String = "Encounter"
const VICTORY: String = "Victory"

var hsm: LimboHSM

var default_state: LimboState
var spawning_state: LimboState
var encounter_state: LimboState

@export var enemy: PackedScene

@export_category("Nodes")
@export var room_spawns: Node
@export var enemy_spawns: Node
@export var gate_container: Node
@export var encounter_trigger: EncounterTrigger

var room_gates: Array[RoomGate]
var encounter_enemies: Array[Enemy]

var encounter_delay: float = 1.5

func _ready() -> void:
	_init_hsm()
	
	if gate_container:
		room_gates = get_room_gates()
	
	if encounter_trigger:
		encounter_trigger.player_entered.connect(_on_player_entered)

func _init_hsm() -> void:
	hsm = LimboHSM.new()
	add_child(hsm)
	
	default_state = LimboState.new()
	default_state.call_on_enter(_default_enter)
	default_state.call_on_update(_default_update)
	hsm.add_child(default_state)
	
	spawning_state = LimboState.new()
	spawning_state.call_on_enter(_spawning_enter)
	hsm.add_child(spawning_state)
	
	encounter_state = LimboState.new()
	encounter_state.call_on_update(_encounter_update)
	hsm.add_child(encounter_state)
	
	hsm.add_transition(default_state, spawning_state, SPAWN)
	hsm.add_transition(spawning_state, encounter_state, ENCOUNTER)
	hsm.add_transition(encounter_state, default_state, VICTORY)
	
	hsm.set_initial_state(default_state)
	
	hsm.initialize(self)
	hsm.set_active(true)

func _default_enter() -> void:
	open_all_gates()

func _default_update(_delta: float) -> void:
	pass

func _spawning_enter() -> void:
	close_all_gates()
	
	await get_tree().create_timer(encounter_delay).timeout
	
	var encounter_spawns := get_enemy_spawns().duplicate()
	encounter_spawns.shuffle()
	encounter_spawns = encounter_spawns.slice(0, 3)
	
	for spawn: Marker2D in encounter_spawns:
		spawn_enemy(spawn)
	
	hsm.dispatch(ENCOUNTER)

func spawn_enemy(spawn: Marker2D) -> void:
	var instance := enemy.instantiate()
	instance.global_position = spawn.global_position
	add_child.call_deferred(instance)
	
	encounter_enemies.append(instance)
	instance.tree_exited.connect(encounter_enemies.erase.bind(instance))

func _encounter_update(_delta: float) -> void:
	if encounter_enemies.size() <= 0:
		hsm.dispatch(VICTORY)

func _on_player_entered() -> void:
	hsm.dispatch(SPAWN)

func get_enemy_spawns() -> Array[Marker2D]:
	return enemy_spawns.get_children() as Array[Marker2D]

func get_room_gates() -> Array[RoomGate]:
	var gates: Array[RoomGate] = []
	gates.assign(gate_container.get_children())
	return gates

func get_spawn_point(direction: int = -1) -> Vector2:
	var marker_name: String
	if direction < 0:
		marker_name = "Default"
	else:
		marker_name = ExitDirection.to_name(direction)
	
	var marker := room_spawns.get_node_or_null(marker_name)
	if marker == null:
		push_warning("%s has no '%s' spawn marker, using DEFAULT" % [name, marker_name])
		marker = room_spawns.get_node("Default") as Marker2D
	return marker.global_position

func open_all_gates() -> void:
	for gate: RoomGate in room_gates:
		gate.open()

func close_all_gates() -> void:
	for gate: RoomGate in room_gates:
		gate.close()
