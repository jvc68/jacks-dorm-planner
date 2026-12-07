extends Control

var selected_object: Node3D = null


func _ready():
	# Make sure the wheel appears above the game.
	z_index = 100
	$rotatingArrow.hide()

	# Optional: Keep the wheel within the screen.
	await get_tree().process_frame
	keep_on_screen()


func set_selected_object(object: Node3D):
	selected_object = object


func keep_on_screen():
	var viewport_size = get_viewport_rect().size

	position.x = clamp(
		position.x,
		0.0,
		viewport_size.x - size.x
	)

	position.y = clamp(
		position.y,
		0.0,
		viewport_size.y - size.y
	)


func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var mouse_pos = get_viewport().get_mouse_position()
			var wheel_rect = get_global_rect()

			# Clicking outside the wheel closes it.
			if not wheel_rect.has_point(mouse_pos):
				close_wheel()


func close_wheel():
	if selected_object != null and is_instance_valid(selected_object):
		selected_object.deselect()

	queue_free()


func _on_texture_button_5_pressed() -> void:
	GlobalSignals.updateColorPanel.emit(0)


func _on_texture_button_2_pressed() -> void:
	$rotatingArrow.show()
