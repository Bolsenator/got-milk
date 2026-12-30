extends Control

@onready var upgrade_buttons: HBoxContainer = $MarginContainer/VBoxContainer/UpgradeButtons

signal apply_upgrade(upgrade: UpgradeDefinition)

func populate_upgrade_buttons(upgrades: Array) -> void:
	# Receives list of randomized order upgrades, loop through the first 4, adding them to buttons
	for upgrade_button: PanelContainer in upgrade_buttons.get_children():
		# Choose upgrade in list
		var upgrade: UpgradeDefinition = upgrades.pop_back()
		
		# Set button info based on chosen upgrade
		upgrade_button.initialize(upgrade)
		
		upgrade_button.upgrade_button_pressed.connect(_on_upgrade_selected)
		
		
		#if upgrade_button.pressed.is_connected(_on_upgrade_selected):
		#	upgrade_button.pressed.disconnect(_on_upgrade_selected)
		#upgrade_button.pressed.connect(_on_upgrade_selected.bind(upgrade))
		#upgrade_button.icon = upgrade.icon
		#upgrade_button.text = upgrade.upgrade_name
		#upgrade_button.tooltip_text = upgrade.description

func _on_upgrade_selected(upgrade: UpgradeDefinition) -> void:
	apply_upgrade.emit(upgrade)
