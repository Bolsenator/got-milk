extends Control

@onready var upgrade_buttons: HBoxContainer = $MarginContainer/VBoxContainer/UpgradeButtons

signal apply_upgrade(upgrade: UpgradeDefinition)

func populate_upgrade_buttons(upgrades: Array, upgrade_counts: Dictionary) -> void:
	# Receives list of randomized order upgrades, loop through the first 4, adding them to buttons
	for upgrade_button: PanelContainer in upgrade_buttons.get_children():
		# Choose upgrade in list
		var upgrade: UpgradeDefinition = upgrades.pop_back()
		
		# Set button info based on chosen upgrade and current level of that upgrade
		upgrade_button.initialize(upgrade, upgrade_counts[upgrade.stat])
		
		if upgrade_button.upgrade_button_pressed.is_connected(_on_upgrade_selected):
			upgrade_button.upgrade_button_pressed.disconnect(_on_upgrade_selected)
		upgrade_button.upgrade_button_pressed.connect(_on_upgrade_selected)

func _on_upgrade_selected(upgrade: UpgradeDefinition) -> void:
	apply_upgrade.emit(upgrade)
