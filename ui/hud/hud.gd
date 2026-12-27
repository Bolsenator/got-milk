extends Control

@onready var exp_bar_ui: ProgressBar = $VBoxContainer/PanelContainer/HBoxContainer/PanelContainer/ExpBar
@onready var time_elapsed_ui: Label = $VBoxContainer/PanelContainer/HBoxContainer/TimeElapsed
@onready var player_level: Label = $VBoxContainer/PanelContainer/HBoxContainer/PlayerLevel
@onready var upgrades_display: HBoxContainer = $VBoxContainer/MarginContainer/HBoxContainer/UpgradeCounts
@onready var offscreen_indicators_container: Node2D = $OffscreenIndicatorsContainer
@onready var minion_widget_container: HBoxContainer = $VBoxContainer/MarginContainer/HBoxContainer/MinionWidgetsPanel/MinionWidgetsContainer

var _holding_full_exp: bool = false
var offscreen_indicator_scene: PackedScene = preload("uid://bgq5so1jkvful")
var upgrade_widget_scene: PackedScene = preload("uid://n2d0gi6ngryu")
var active_upgrade_widgets: Dictionary # StatId.stat: upgrade_widget
var minion_widgets: Dictionary # StatId.stat: upgrade_widget

signal pause_button_pressed()

func _ready() -> void:
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
	player.exp_changed.connect(_on_exp_changed)
	player.level_up.connect(_on_level_up)
	exp_bar_ui.max_value = player.max_exp
	exp_bar_ui.value = player.current_exp
	player_level.text = "LVL " + str(player.player_level)
	
	for widget: VBoxContainer in minion_widget_container.get_children():
		minion_widgets[widget.upgrade_definition.stat] = widget

func _on_exp_changed(new_exp: float, max_exp: float) -> void:
	if _holding_full_exp:
		return
	_set_exp_bar_values(new_exp, max_exp)

func _on_level_up(new_player_level: int) -> void:
	player_level.text = "LVL " + str(new_player_level)
	
	# Hold exp bar at full while in the level up screen
	_set_exp_bar_values(exp_bar_ui.max_value, exp_bar_ui.max_value)
	_holding_full_exp = true

func _set_exp_bar_values(new_exp: float, max_exp: float) -> void:
	exp_bar_ui.max_value = max_exp
	exp_bar_ui.value = new_exp

func level_up_reward_chosen(new_exp: float, max_exp: float) -> void:
	_holding_full_exp = false
	_set_exp_bar_values(new_exp, max_exp)

func update_time_elapsed(time_elapsed: float) -> void:
	@warning_ignore("integer_division") # Integer division intentional to get minutes and drop the decimal
	var minutes: int = int(time_elapsed) / 60
	var seconds: int = int(time_elapsed) % 60
	time_elapsed_ui.text = str("%02d:%02d" % [minutes, seconds])

func update_upgrades_hud(upgrade: UpgradeDefinition, count: int) -> void:
	if upgrade.target == UpgradeDefinition.Target.SUMMON_MINION:
		update_minions_widgets(upgrade, count)
	else:
		update_upgrades_widgets(upgrade, count)

func update_upgrades_widgets(upgrade: UpgradeDefinition, count: int) -> void:
	var stat: StatId.Stat = upgrade.stat
	if !active_upgrade_widgets.has(stat):
		var new_widget: Control = upgrade_widget_scene.instantiate()
		upgrades_display.add_child(new_widget)
		new_widget.upgrade_icon.texture = upgrade.icon
		new_widget.set_border_color(upgrade.target)
		active_upgrade_widgets[stat] = new_widget
	active_upgrade_widgets[stat].update_display(upgrade, count)

func update_minions_widgets(upgrade: UpgradeDefinition, count: int) -> void:
	minion_widgets[upgrade.stat].update_count(count)

func create_offscreen_indicator(entity: Node, texture: Texture2D) -> void:
	var new_indicator: Node2D = offscreen_indicator_scene.instantiate()
	offscreen_indicators_container.add_child(new_indicator)
	new_indicator.initialize(entity, texture)

func _on_pause_button_pressed() -> void:
	pause_button_pressed.emit()
