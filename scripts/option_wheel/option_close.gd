
extends TextureButton


func _ready():
	pressed.connect(_on_pressed)


func _on_pressed():
	var wheel = get_parent()

	if wheel.has_method("close_wheel"):
		wheel.close_wheel()
	else:
		wheel.queue_free()
