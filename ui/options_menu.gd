extends CanvasLayer

@export var menu_button_container: Control
@export var resume_button: Button
@export var options_button: Button
@export var exit_button: Button

@export var exit_confirmation: Control
@export var no_exit_button: Button
@export var yes_exit_button: Button

func _ready() -> void:
	set_process_mode(Node.PROCESS_MODE_ALWAYS)
	exit_confirmation.hide()
	initialise_pause_buttons()
	hide()

func initialise_pause_buttons() -> void:
	resume_button.grab_focus()
	resume_button.pressed.connect(_on_resume_pressed)
	options_button.pressed.connect(_on_options_pressed)
	exit_button.pressed.connect(_show_exit_confirmation)
	
	no_exit_button.pressed.connect(_hide_exit_confirmation)
	yes_exit_button.pressed.connect(_exit_game)

func _unhandled_input(event: InputEvent) -> void:
	if exit_confirmation.is_visible():
		if event.is_action_pressed("ui_cancel"):
			_hide_exit_confirmation()
			get_viewport().set_input_as_handled()
			return
	
	var death_screen = get_tree().get_first_node_in_group("Death Screen")
	if death_screen and death_screen.visible:
		return
	if event.is_action_pressed("pause"):
		if not get_tree().is_paused():
			_pause_game()
		elif get_tree().is_paused():
			_unpause_game()
		get_viewport().set_input_as_handled()

func _pause_game() -> void:
	get_tree().set_pause(true)
	resume_button.grab_focus()
	show()

func _unpause_game() -> void:
	get_tree().set_pause(false)
	hide()

func _show_exit_confirmation() -> void:
	exit_confirmation.show()
	_unfocus_menu_buttons()
	no_exit_button.grab_focus()

func _hide_exit_confirmation() -> void:
	exit_confirmation.hide()
	_focus_menu_buttons()
	exit_button.grab_focus()

func _focus_menu_buttons() -> void:
	for child in menu_button_container.get_children():
		child.set_focus_mode(Control.FOCUS_ALL)

func _unfocus_menu_buttons() -> void:
	for child in menu_button_container.get_children():
		child.set_focus_mode(Control.FOCUS_NONE)

func _on_resume_pressed() -> void:
	_unpause_game()

func _on_options_pressed() -> void:
	pass

func _exit_game() -> void:
	SceneManager.go_to("main_menu")
	yes_exit_button.grab_focus()
