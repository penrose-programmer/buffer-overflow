@tool
extends Area2D

@export var direction: ExitDirection.Dir:
	set(value):
		direction = value
		_update_debug_label()

var _debug_label: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	if Engine.is_editor_hint():
		_setup_debug_label()
		_update_debug_label()

func _setup_debug_label() -> void:
	_debug_label = get_node_or_null("EditorDirectionLabel") as Label
	if not _debug_label:
		_debug_label = Label.new()
		_debug_label.name = "EditorDirectionLabel"
		_debug_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_debug_label.add_theme_font_size_override("font_size", 80)
		_debug_label.custom_minimum_size = Vector2(80, 0)
		_debug_label.size = Vector2(80, 0)
		_debug_label.position = Vector2(-96, -64)
		add_child(_debug_label)

func _update_debug_label() -> void:
	if Engine.is_editor_hint() and is_instance_valid(_debug_label):
		_debug_label.text = ExitDirection.to_name(direction)
		
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		EventBus.player_exited.emit.call_deferred("res://game/rooms/room_a.tscn", direction)
