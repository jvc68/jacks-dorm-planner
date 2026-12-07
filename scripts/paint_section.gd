extends Control

@export var anim_player: AnimationPlayer

var open = false

func _ready() -> void:
	GlobalSignals.updateColorPanel.connect(updateColorUI)


func updateColorUI(state):
	print("Hello?")
	if (state == 0 && !open):
		open = true
		anim_player.play("colorSideIn")
	else:
		open = false
		anim_player.play_backwards("colorSideIn")
