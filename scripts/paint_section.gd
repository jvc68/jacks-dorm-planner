extends Control

@export var anim_player: AnimationPlayer

func _ready() -> void:
	GlobalSignals.updateColorPanel.connect(updateColorUI)


func updateColorUI(state):
	print("Hello?")
	if (state == 0):
		anim_player.play("colorSideIn")
	else:
		anim_player.play_backwards("colorSideIn")
