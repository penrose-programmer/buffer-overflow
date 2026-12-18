extends Control

@export var menu_button_container: Control
@export var new_game_button: Button
@export var continue_button: Button
@export var options_button: Button
@export var credits_button: Button
@export var quit_button: Button

@export var quit_confirmation: Control
@export var no_quit_button: Button
@export var yes_quit_button: Button

func _ready() -> void:
	quit_confirmation.hide()
	_initialise_menu_buttons()

func _initialise_menu_buttons() -> void:
	_refresh_buttons()
	
	new_game_button.grab_focus()
	new_game_button.pressed.connect(_on_new_game_pressed)
	options_button.pressed.connect(_on_options_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	
	if OS.has_feature("web"):
		quit_button.hide()
	else:
		quit_button.pressed.connect(_show_quit_confirmation)
		no_quit_button.pressed.connect(_hide_quit_confirmation)
		yes_quit_button.pressed.connect(_quit_game)

func _unhandled_input(event: InputEvent) -> void:
	if quit_confirmation.visible and event.is_action_pressed("ui_cancel"):
		_hide_quit_confirmation()
		get_viewport().set_input_as_handled()

func _refresh_buttons() -> void:
	continue_button.set_disabled(true)

func _show_quit_confirmation() -> void:
	quit_confirmation.show()
	_unfocus_menu_buttons()
	no_quit_button.grab_focus()

func _hide_quit_confirmation() -> void:
	quit_confirmation.hide()
	_focus_menu_buttons()
	quit_button.grab_focus()

func _focus_menu_buttons() -> void:
	for child in menu_button_container.get_children():
		child.set_focus_mode(Control.FOCUS_ALL)

func _unfocus_menu_buttons() -> void:
	for child in menu_button_container.get_children():
		child.set_focus_mode(Control.FOCUS_NONE)

func _quit_game() -> void:
	get_tree().quit()

func _on_new_game_pressed() -> void:
	SceneManager.go_to("game")

func _on_options_pressed() -> void:
	pass

func _on_credits_pressed() -> void:
	pass
