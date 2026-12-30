extends PanelContainer

@onready var button: Button = $Button
@onready var panel_accent: ColorRect = $PanelAccent
@onready var target: Label = $MarginContainer/UpgradeDisplay/Target
@onready var icon: TextureRect = $MarginContainer/UpgradeDisplay/IconPanel/Icon
@onready var icon_border: PanelContainer = $MarginContainer/UpgradeDisplay/IconPanel
@onready var upgrade_name: Label = $MarginContainer/UpgradeDisplay/Name
@onready var increment_amount: Label = $MarginContainer/UpgradeDisplay/IncrementAmount
@onready var description: Label = $MarginContainer/UpgradeDisplay/Description
@onready var rank: Label = $MarginContainer/UpgradeDisplay/Rank

signal upgrade_button_pressed(upgrade: UpgradeDefinition)

var upgrade: UpgradeDefinition

@export var player_accent_color: Color
@export var player_icon_border_color: Color
@export var minion_accent_color: Color
@export var minion_icon_border_color: Color


func initialize(_upgrade: UpgradeDefinition) -> void:
	upgrade = _upgrade
	target.text = str(upgrade.target)
	icon.texture = upgrade.icon
	upgrade_name.text = str(upgrade.stat)
	increment_amount.text = str(upgrade.bonus)
	description.text = upgrade.description.to_upper()
	#rank.text = upgrade.
	if upgrade.target == UpgradeDefinition.Target.PLAYER:
		panel_accent.color = player_accent_color
		#icon_border.color = player_icon_border_color
	else: # Either minion or summon minion
		panel_accent.color = minion_accent_color
		#icon_border.add_theme_stylebox_override(() = minion_icon_border_color

func _on_button_pressed() -> void:
	upgrade_button_pressed.emit(upgrade)
	print("upgrade button pressed")
