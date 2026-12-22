extends Node

@export var room_container: Node
@export var starting_room: String = "res://game/rooms/start_room.tscn"

var current_room: Node
var player: Player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	EventBus.player_exited.connect(go_to_room)
	load_room(starting_room)

func go_to_room(room_path: String, exit_dir: ExitDirection.Dir) -> void:
	player.collider.set_deferred("disabled", true)
	player.set_physics_process(false)
	player.set_process_input(false)
	
	await SceneManager.transition(
		func() -> void: load_room(room_path, exit_dir),
		0.2, 0.1
	)
	
	player.collider.set_deferred("disabled", false)
	player.set_physics_process(true)
	player.set_process_input(true)

func load_room(room_path: String, exit_dir: ExitDirection.Dir = -1) -> void:
	if current_room:
		current_room.queue_free()
		current_room = null
	
	current_room = load(room_path).instantiate()
	room_container.add_child(current_room)
	
	var opposite_dir: ExitDirection.Dir
	
	if exit_dir >= 0:
		opposite_dir = ExitDirection.opposite(exit_dir)
	
	player.global_position = current_room.get_spawn_point(opposite_dir)
