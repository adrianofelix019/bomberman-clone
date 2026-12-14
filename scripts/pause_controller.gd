extends Node


@onready var pause_overlay: Control = $PauseCanvas/Overlay
@onready var exit_button: Button = $PauseCanvas/Overlay/PauseMenu/Menu/ExitButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or event.is_echo():
		return

	get_viewport().set_input_as_handled()
	var is_paused := not get_tree().paused
	get_tree().paused = is_paused
	pause_overlay.visible = is_paused

	if is_paused:
		exit_button.grab_focus()


func _on_exit_button_pressed() -> void:
	get_tree().quit()
