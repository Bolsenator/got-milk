class_name UpgradeItem
extends Area2D

@export var upgrade: UpgradeDefinition

@onready var sprite: Sprite2D = $Sprite2D

@export var player_upgrade_offscreen_indicator_icon: Texture2D
@export var minion_upgrade_offscreen_indicator_icon: Texture2D


signal create_offscreen_indicator(entity: Node, texture: Texture2D)
signal apply_upgrade_item(upgrade: UpgradeDefinition)

func _ready() -> void:
	sprite.texture = upgrade.icon
	_create_offscreen_indicator() # This only runs on items created during the game. For those at the start, the level calls level_ready in this script to run it after the level is ready.

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		apply_upgrade_item.emit(upgrade)
		queue_free()

func level_ready() -> void:
	_create_offscreen_indicator()

func _create_offscreen_indicator() -> void:
	if upgrade.target == UpgradeDefinition.Target.PLAYER:
		create_offscreen_indicator.emit(self, player_upgrade_offscreen_indicator_icon)
	else:
		assert(upgrade.target == UpgradeDefinition.Target.MINION or upgrade.target == UpgradeDefinition.Target.SUMMON_MINION)
		create_offscreen_indicator.emit(self, minion_upgrade_offscreen_indicator_icon)
