extends CanvasLayer

@export var menu_button_container: Control
@export var respawn_button: Button
@export var exit_button: Button

@export var exit_confirmation: Control
@export var no_exit_button: Button
@export var yes_exit_button: Button

func _ready() -> void:
	set_process_mode(Node.PROCESS_MODE_ALWAYS)
	exit_confirmation.hide()
	initialise_death_buttons()
	hide()
	
	EventBus.player_killed.connect(_start_death_screen)

func _start_death_screen() -> void:
	_pause_game()
	show()

func initialise_death_buttons() -> void:
	respawn_button.grab_focus()
	respawn_button.pressed.connect(_respawn)
	exit_button.pressed.connect(_show_exit_confirmation)
	
	no_exit_button.pressed.connect(_hide_exit_confirmation)
	yes_exit_button.pressed.connect(_exit_game)

func _pause_game() -> void:
	get_tree().set_pause(true)
	respawn_button.grab_focus()
	show()

func _unpause_game() -> void:
	get_tree().set_pause(false)
	hide()

func _respawn() -> void:
	SceneManager.go_to("game")
	yes_exit_button.grab_focus()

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

func _exit_game() -> void:
	SceneManager.go_to("main_menu")
	yes_exit_button.grab_focus()
