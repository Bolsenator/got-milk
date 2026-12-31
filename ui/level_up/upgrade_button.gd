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
@export var minion_accent_color: Color

func initialize(_upgrade: UpgradeDefinition) -> void:
	upgrade = _upgrade
	
	if upgrade.target == UpgradeDefinition.Target.PLAYER:
		target.text = "NECROMANCER"
		target.add_theme_color_override("font_color", player_accent_color)
		panel_accent.color = player_accent_color
		icon_border.theme_type_variation = "PlayerUpgradeIconBorder"
	else: # Either minion or summon minion
		target.text = "MINION"
		target.add_theme_color_override("font_color", minion_accent_color)
		panel_accent.color = minion_accent_color
		icon_border.theme_type_variation = "MinionUpgradeIconBorder"
	
	target.text = UpgradeDefinition.Target.find_key(upgrade.target)
	icon.texture = upgrade.icon
	upgrade_name.text = upgrade.upgrade_name.to_upper()
	increment_amount.text = upgrade.short_desciption.to_upper()
	description.text = upgrade.description.to_upper()

func _on_button_pressed() -> void:
	upgrade_button_pressed.emit(upgrade)
