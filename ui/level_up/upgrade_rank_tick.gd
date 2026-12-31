extends Control

@onready var upgrade_empty: Panel = $UpgradeEmpty
@onready var upgrade_obtained: Panel = $UpgradeObtained
@onready var upgrade_selected: Panel = $UpgradeSelected

enum State { EMPTY, OBTAINED, SELECTED }

func set_state(state: State) -> void:
	if state == State.EMPTY:
		upgrade_empty.visible = true
	elif state == State.OBTAINED:
		upgrade_obtained.visible = true
	else:
		assert(state == State.SELECTED)
		upgrade_selected.visible = true
