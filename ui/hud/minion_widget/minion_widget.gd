extends Control

@onready var minion_icon_texture_rect: TextureRect = $MarginContainer/MinionIcon
@onready var minion_count_label: Label = $MinionCount

@export var upgrade_definition: UpgradeDefinition
@export var minion_icon: Texture2D
var minion_count: int
var minion_max: int

func _ready() -> void:
	minion_icon_texture_rect.texture = minion_icon
	if upgrade_definition:
		minion_max = upgrade_definition.max_count
	else:
		minion_max = 0
	minion_count_label.text = str(minion_count) + "/" + str(minion_max)

func update_count(count: int) -> void:
	minion_count = count
	minion_count_label.text = str(minion_count) + "/" + str(minion_max)
