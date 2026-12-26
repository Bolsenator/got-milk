extends Control

signal back_button_pressed

func _ready() -> void:
	GameManager.register_credits_signals(self)

func _on_back_button_pressed() -> void:
	back_button_pressed.emit()
