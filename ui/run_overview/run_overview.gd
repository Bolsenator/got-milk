extends Control

signal back_button_pressed()
signal descend_pressed()


func _ready() -> void:
	GameManager.register_run_overview_ui(self)

func _on_back_button_pressed() -> void:
	back_button_pressed.emit()

func _on_descend_pressed() -> void:
	descend_pressed.emit()
