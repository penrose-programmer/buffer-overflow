extends Node

signal player_health_changed(health: int)
signal player_killed
signal player_exited(room_path: String, exit_dir: ExitDirection.Dir)
