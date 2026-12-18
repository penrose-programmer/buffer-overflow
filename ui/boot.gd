extends Control

const FADE_TIME: float = 0.5
const HOLD_TIME: float = 1.5

@export var studio_texture: TextureRect

var _tween: Tween

# Sets the texture to transparent then fades the texture in
func _ready() -> void:
	studio_texture.set_modulate(Color.TRANSPARENT)
	
	_tween = create_tween()
	_tween.tween_property(studio_texture, "modulate:a", 1.0, FADE_TIME)
	_tween.tween_interval(HOLD_TIME)
	_tween.tween_callback(SceneManager.go_to.bind("main_menu"))

# For the impatient who want to skip the boot screen
func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		_tween.kill()
		SceneManager.go_to("main_menu")
