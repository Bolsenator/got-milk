extends PanelContainer

@onready var button: Button = $Button
@onready var target: Label = $UpgradeDisplay/Target
@onready var icon: TextureRect = $UpgradeDisplay/PanelContainer/Icon
@onready var upgrade_name: Label = $UpgradeDisplay/Name
@onready var increment_amount: Label = $UpgradeDisplay/IncrementAmount
@onready var description: Label = $UpgradeDisplay/Description
@onready var rank: Label = $UpgradeDisplay/Rank

var upgrade: UpgradeDefinition

func initialize(_upgrade: UpgradeDefinition) -> void:
	upgrade = _upgrade
	target.text = str(upgrade.target)
	icon.texture = upgrade.icon
	upgrade_name.text = str(upgrade.stat)
	increment_amount.text = str(upgrade.bonus)
	description.text = upgrade.description.to_upper()
	#rank.text = upgrade.
