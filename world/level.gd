# Manager for the currently loaded level. Coordinates the player, minions, enemies, other entities, enemy spawning, and player upgrades.

extends Node

@onready var y_sort_container: Node2D = $YSortContainer
@onready var player: CharacterBody2D = $YSortContainer/Player
@onready var ui: CanvasLayer = $UI
@onready var enemy_spawner: Node = $EnemySpawner
@onready var pause_controller: Node = $PauseController

var time_elapsed: float = 0.0

var minion: PackedScene = preload("res://entities/minion/minion.tscn")
var exp_small: PackedScene = preload("res://entities/exp/exp_small.tscn")
var exp_large: PackedScene = preload("res://entities/exp/exp_large.tscn")
var crit_indicator_scene: PackedScene = preload("res://vfx/crit.tscn")
var exp_drop_size_threshold: float = 25.0
var exp_increase_per_level: float = 1.3
var number_of_upgrade_choices: int = 5

@export var minion_loadout: MinionLoadout
@export var minion_upgrade_definitions: Dictionary[MinionTypeId.Type, UpgradeDefinition]
@export var upgrade_pool: Array[UpgradeDefinition] = []
@export var wave_set: WaveSet

var upgrade_counts: Dictionary = {} # stat name -> int

signal quit_to_menu

func _ready() -> void:
	
	# Connect signals
	
	GameManager.register_level_signals_old(ui.pause_ui)
	GameManager.register_level_signals_old(ui.level_complete_ui)
	GameManager.register_level_signals_old(ui.game_over_ui)
	GameManager.register_level_signals(self)
	
	player.level_up.connect(_on_level_up)
	player.player_died.connect(_on_game_over)
	ui.level_up_ui.apply_upgrade.connect(_on_apply_upgrade)
	ui.pause_ui.close_pause_menu.connect(_on_close_pause_menu)
	ui.pause_ui.quit_to_menu_pressed.connect(_on_quit_to_menu_pressed)
	ui.hud_ui.pause_button_pressed.connect(_on_pause_button_pressed)
	pause_controller.game_paused.connect(_on_game_paused)
	pause_controller.game_resumed.connect(_on_game_resumed)
	enemy_spawner.enemy_died.connect(_on_enemy_died)
	enemy_spawner.wave_set_completed.connect(_level_completed)
	for upgrade_item: UpgradeItem in get_tree().get_nodes_in_group("upgrade_item"):
		upgrade_item.apply_upgrade_item.connect(_on_apply_upgrade_item)
		upgrade_item.create_offscreen_indicator.connect(_on_create_offscreen_indicator)
		upgrade_item.level_ready()
	
	for static_item: Area2D in get_tree().get_nodes_in_group("static_item"):
		static_item.create_offscreen_indicator.connect(_on_create_offscreen_indicator)
	
	# Initialize upgrade count array
	for upgrade: UpgradeDefinition in upgrade_pool:
		upgrade_counts[upgrade.stat] = 0
	
	spawn_starting_minions()
	enemy_spawner.create_offscreen_indicator.connect(_on_create_offscreen_indicator)
	enemy_spawner.initialize(wave_set, player, y_sort_container)
	enemy_spawner.start_enemy_spawns()

func _process(delta: float) -> void:
	# Keep run time updated
	time_elapsed += delta
	ui.hud_ui.update_time_elapsed(time_elapsed)

func spawn_starting_minions() -> void:
	print(minion_loadout.loadout)
	for minion_type: MinionTypeId.Type in minion_loadout.loadout:
		print("spawning minions of type: " + str(minion_type))
		for count: int in minion_loadout.loadout[minion_type]:
			print("summoning minion: " + str(count))
			apply_upgrade(minion_upgrade_definitions[minion_type])

func apply_upgrade(upgrade: UpgradeDefinition) -> void:
	match upgrade.target:
		UpgradeDefinition.Target.SUMMON_MINION:
			summon_minion()
		UpgradeDefinition.Target.PLAYER:
			player.apply_upgrade(upgrade)
		UpgradeDefinition.Target.MINION:
			for current_minion: CharacterBody2D in get_tree().get_nodes_in_group("minion"):
				current_minion.apply_upgrade(upgrade)
	
	upgrade_counts[upgrade.stat] += 1
	ui.hud_ui.update_upgrades_hud(upgrade, upgrade_counts[upgrade.stat])

func _on_level_up(_player_level: int) -> void:
	pause_controller.toggle_pause(pause_controller.PauseReason.LEVEL_UP)
	upgrade_pool.shuffle()
	var current_upgrade_options: Array
	for upgrade: UpgradeDefinition in upgrade_pool:
		if upgrade_counts[upgrade.stat] < upgrade.max_count:
			current_upgrade_options.append(upgrade)
		if current_upgrade_options.size() >= number_of_upgrade_choices:
			break
	ui.level_up_ui.populate_upgrade_buttons(current_upgrade_options, upgrade_counts)
	ui.show_level_up_ui()

func _on_apply_upgrade(upgrade: UpgradeDefinition) -> void:
	apply_upgrade(upgrade)
	
	# Handle UI updates
	pause_controller.toggle_pause(pause_controller.PauseReason.NONE)
	ui.hide_level_up_ui()
	ui.hud_ui.level_up_reward_chosen(player.current_exp, player.max_exp)
	player.max_exp *= exp_increase_per_level

func _on_apply_upgrade_item(_upgrade: UpgradeDefinition) -> void:
	apply_upgrade(_upgrade)

func summon_minion() -> void:
	var minion_instance: CharacterBody2D = minion.instantiate()
	minion_instance.global_position = player.global_position
	minion_instance.crit_landed.connect(_on_minion_crit_landed)
	y_sort_container.add_child(minion_instance)
	for upgrade: UpgradeDefinition in upgrade_pool:
		if upgrade.target == UpgradeDefinition.Target.MINION:
			for i: int in upgrade_counts[upgrade.stat]:
				minion_instance.apply_upgrade(upgrade)

func _on_minion_crit_landed(enemy_position: Vector2) -> void:
	var crit_indicator: Node2D = crit_indicator_scene.instantiate()
	crit_indicator.global_position = enemy_position
	add_child(crit_indicator)

func _on_pause_button_pressed() -> void:
	pause_controller.attempt_manual_pause()

func _on_game_paused() -> void:
	ui.show_pause_ui()

func _on_game_resumed() -> void:
	ui.hide_pause_ui()

func _on_close_pause_menu() -> void:
	pause_controller.toggle_pause(pause_controller.PauseReason.NONE)

func _on_quit_to_menu_pressed() -> void:
	pause_controller.toggle_pause(pause_controller.PauseReason.NONE)
	quit_to_menu.emit()

func _on_game_over() -> void:
	pause_controller.toggle_pause(pause_controller.PauseReason.GAME_OVER)
	ui.show_game_over_ui()

func _on_enemy_died(exp_value: float, position: Vector2) -> void:
	if exp_value < exp_drop_size_threshold:
		var exp_instance: Area2D = exp_small.instantiate()
		y_sort_container.add_child(exp_instance)
		exp_instance.initialize(exp_value, position)
	else:
		var exp_instance: Area2D = exp_large.instantiate()
		y_sort_container.add_child(exp_instance)
		exp_instance.initialize(exp_value, position)

func _on_create_offscreen_indicator(entity: Node, texture: Texture2D) -> void:
	ui.hud_ui.create_offscreen_indicator(entity, texture)

func _level_completed() -> void:
	pause_controller.toggle_pause(pause_controller.PauseReason.LEVEL_COMPLETED)
	ui.show_level_complete_ui()
