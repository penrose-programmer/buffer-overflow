extends Node

signal transition_finished

const SCENES: Dictionary = {
	"boot": "res://ui/boot.tscn",
	"main_menu": "res://ui/main_menu.tscn",
	"game": "res://game/root.tscn"
}

const FADE_TIME: float = 0.3
const HOLD_TIME: float = 0.1

var transition_layer: CanvasLayer
var fade_rect: ColorRect

var _tween: Tween

var _is_transitioning: bool

# Initialise the SceneManager
func _ready() -> void:
	set_process_mode(Node.PROCESS_MODE_ALWAYS)
	_initialise_fade()

# Creates the transition_layer and the fade_rect
func _initialise_fade() -> void:
	# Creates a CanvasLayer to contain the fade_rect
	transition_layer = CanvasLayer.new()
	transition_layer.set_layer(100)
	add_child(transition_layer)
	
	# Creates and configures the fade_rect
	fade_rect = ColorRect.new()
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_rect.set_color(Color(0.0, 0.0, 0.0, 0.0))
	transition_layer.add_child(fade_rect)
	fade_rect.hide()

# Returns false if already transitioning and shows the fade_rect
func _start_transition() -> bool:
	# Checks if the SceneManager is mid-transition
	if _is_transitioning:
		return false
	_is_transitioning = true
	
	# Shows the fade_rect and blocks input
	fade_rect.show()
	fade_rect.set_mouse_filter(Control.MOUSE_FILTER_STOP)
	return true

# Hides the fade_rect and sets transitioning status to false
func _reset_fade_state() -> void:
	fade_rect.hide()
	fade_rect.set_mouse_filter(Control.MOUSE_FILTER_IGNORE)
	_is_transitioning = false

# Transitions the fade_rect to a specified target alpha
func _fade_to(alpha: float) -> void:
	_tween = create_tween()
	_tween.tween_property(fade_rect, "color:a", alpha, FADE_TIME)
	_tween.set_ignore_time_scale(true)
	await _tween.finished

## Swaps and transitions between scenes
func go_to(scene_name: String) -> void:
	# If the scene parameter is undefined
	if not SCENES.has(scene_name):
		push_error(scene_name + " does not exist in SCENES")
		return
	
	# Starts the transition and checks if transitioning
	if not _start_transition():
		return
	
	# Fades to black
	await _fade_to(1.0)
	
	get_tree().set_pause(false)
	
	# Change the root node to the specified scene
	var err: Error = get_tree().change_scene_to_file(SCENES[scene_name])
	if err != OK:
		push_error("Could not load '%s': %s" % [SCENES[scene_name], error_string(err)])
		await _fade_to(0.0)
		_reset_fade_state()
		return
	
	# Pause between both fades for a specified gap
	await get_tree().create_timer(HOLD_TIME, true, false, true).timeout
	await get_tree().process_frame
	
	# Fades to transparent
	await _fade_to(0.0)
	_reset_fade_state()
	
	transition_finished.emit()
