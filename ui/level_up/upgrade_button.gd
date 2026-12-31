extends Button

@onready var button_contents: Control = $ButtonContents
@onready var panel_accent: ColorRect = $ButtonContents/PanelAccent
@onready var target: Label = $ButtonContents/MarginContainer/UpgradeDisplay/Target
@onready var upgrade_icon: TextureRect = $ButtonContents/MarginContainer/UpgradeDisplay/IconPanel/Icon
@onready var icon_border: PanelContainer = $ButtonContents/MarginContainer/UpgradeDisplay/IconPanel
@onready var upgrade_name: Label = $ButtonContents/MarginContainer/UpgradeDisplay/Name
@onready var increment_amount: Label = $ButtonContents/MarginContainer/UpgradeDisplay/IncrementAmount
@onready var description: Label = $ButtonContents/MarginContainer/UpgradeDisplay/Description
@onready var rank: Label = $ButtonContents/MarginContainer/UpgradeDisplay/Rank
@onready var rank_ticks: GridContainer = $ButtonContents/MarginContainer/UpgradeDisplay/RankTicks
@onready var new_indicator: MarginContainer = $ButtonContents/NewIndicator

signal upgrade_button_pressed(upgrade: UpgradeDefinition)

var upgrade: UpgradeDefinition

@export var button_hover_y_offset: float
@export var player_accent_color: Color
@export var minion_accent_color: Color
@export var rank_ticks_scene: PackedScene

func initialize(_upgrade: UpgradeDefinition, upgrade_count: int) -> void:
	upgrade = _upgrade
	
	# Set variable colors and names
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
	
	if upgrade_count == 0:
		new_indicator.visible = true
	else:
		new_indicator.visible = false
	
	# Set names from upgrade
	upgrade_icon.texture = upgrade.icon
	upgrade_name.text = upgrade.upgrade_name.to_upper()
	increment_amount.text = upgrade.short_desciption.to_upper()
	description.text = upgrade.description.to_upper()
	rank.text = "RANK " + str(upgrade_count) + " > " + str(upgrade_count + 1)
	
	# Clear rank ticks
	for child: Control in rank_ticks.get_children():
		child.queue_free()
	
	# Set rank ticks
	for upgrade_level: int in range(upgrade.max_count):
		var new_rank_ticks_scene: Node = rank_ticks_scene.instantiate()
		rank_ticks.add_child(new_rank_ticks_scene)
		
		if upgrade_level < upgrade_count:
			new_rank_ticks_scene.set_state(new_rank_ticks_scene.State.OBTAINED)
		elif upgrade_level == upgrade_count:
			new_rank_ticks_scene.set_state(new_rank_ticks_scene.State.SELECTED)
		else:
			assert(upgrade_level > upgrade_count)
			new_rank_ticks_scene.set_state(new_rank_ticks_scene.State.EMPTY)

func _on_button_pressed() -> void:
	upgrade_button_pressed.emit(upgrade)

func _on_mouse_entered() -> void:
	position.y -= button_hover_y_offset
	button_contents.position.y -= button_hover_y_offset -3 # 3 offsets hovered border thickness which is different from normal border thickness

func _on_mouse_exited() -> void:
	position.y += button_hover_y_offset
	button_contents.position.y += button_hover_y_offset -3 # 3 offsets hovered border thickness which is different from normal border thickness
