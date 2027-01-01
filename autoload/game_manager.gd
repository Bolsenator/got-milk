extends Node

var main_menu_scene: String = "uid://dfebm1gli58ce"
var run_overview_scene: String = "uid://dow15nqde4am1"
var credits_scene: String = "uid://dxnul8k4lxdyh"
var level_1_scene: String = "uid://b4p05oq4lsinu"

func _ready() -> void:
	get_tree().change_scene_to_file.call_deferred(main_menu_scene)

func load_level() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(level_1_scene)

func register_main_menu_ui(main_menu: Control) -> void:
	main_menu.play_pressed.connect(on_load_run_overview)
	main_menu.quit_pressed.connect(on_quit_game)
	main_menu.credits_pressed.connect(on_load_credits)

func register_run_overview_ui(run_overview: Control) -> void:
	run_overview.back_button_pressed.connect(on_load_main_menu)
	run_overview.descend_pressed.connect(on_play_game)

func register_level_signals_old(node: Node) -> void:
	node.restart.connect(on_restart)
	node.quit.connect(on_quit_game) # To be removed once menu UIs are updated to remove this option

func register_level_signals(node: Node) -> void:
	node.quit_to_menu.connect(on_load_run_overview)

func register_credits_signals(credits: Control) -> void:
	credits.back_button_pressed.connect(on_load_main_menu)

func on_load_run_overview() -> void:
	get_tree().change_scene_to_file(run_overview_scene)

func on_load_credits() -> void:
	get_tree().change_scene_to_file(credits_scene)

func on_play_game() -> void:
	load_level()

func on_restart() -> void:
	load_level()

func on_load_main_menu() -> void:
	get_tree().change_scene_to_file(main_menu_scene)

func on_quit_game() -> void:
	get_tree().quit()
