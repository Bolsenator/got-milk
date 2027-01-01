extends Control

signal close_pause_menu()
signal restart()
signal quit_to_menu_pressed()
signal quit() # To be removed once menu UIs are updated to remove this option and game manager script is updated

func _on_resume_button_pressed() -> void:
	close_pause_menu.emit()

func _on_restart_run_button_pressed() -> void:
	restart.emit()

func _on_quit_to_menu_button_pressed() -> void:
	quit_to_menu_pressed.emit()
