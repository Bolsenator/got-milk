extends Control

@onready var label: Label = $PanelContainer/Label
@onready var upgrade_icon: TextureRect = $UpgradeIcon # Used by the parent HUD script
@onready var icon_border: PanelContainer = $"."
@onready var count_border: PanelContainer = $PanelContainer

func update_display(upgrade: UpgradeDefinition, count: int) -> void:
	# Update label
	label.text = str(count)

	# Update tooltip if applicable for the stat
	if upgrade.target != UpgradeDefinition.Target.SUMMON_MINION:
		var bonus_percent: float = upgrade.bonus * count * 100.0
		tooltip_text = "%s: %+.f%%" % [upgrade.upgrade_name, bonus_percent]

func set_border_color(target: UpgradeDefinition.Target) -> void:
	if target == UpgradeDefinition.Target.PLAYER:
		icon_border.theme_type_variation = "PlayerUpgradeHUDPanel"
		count_border.theme_type_variation = "PlayerUpgradeCountHUDPanel"
	elif target == UpgradeDefinition.Target.MINION:
		icon_border.theme_type_variation = "MinionUpgradeHUDPanel"
		count_border.theme_type_variation = "MinionUpgradeCountHUDPanel"
	else:
		assert(target == UpgradeDefinition.Target.SUMMON_MINION)
		print("No border set")
