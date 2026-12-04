
extends Node3D

@export var highlight_color: Color = Color(1.0, 0.89, 0.624)
@export var highlight_strength: float = 0.5

@export var option_wheel_scene: PackedScene

var original_materials: Dictionary = {}
var is_hovered := false
var is_selected := false
var option_wheel: Control = null


func _ready():
	save_original_materials()


func save_original_materials(node: Node = self):
	for child in node.get_children():
		if child is CSGBox3D:
			original_materials[child] = child.material
		save_original_materials(child)


func _process(_delta):
	var camera = get_viewport().get_camera_3d()

	if camera == null:
		return

	var mouse_pos = get_viewport().get_mouse_position()
	var origin = camera.project_ray_origin(mouse_pos)
	var direction = camera.project_ray_normal(mouse_pos)

	var query = PhysicsRayQueryParameters3D.create(
		origin,
		origin + direction * 1000.0
	)

	var result = get_world_3d().direct_space_state.intersect_ray(query)

	var hovering := false

	if result:
		var collider = result.collider

		while collider:
			if collider == self:
				hovering = true
				break
			collider = collider.get_parent()

	# Don't highlight if already selected
	if is_selected:
		if is_hovered:
			is_hovered = false
			remove_highlight()
		return

	if hovering != is_hovered:
		is_hovered = hovering

		if is_hovered:
			highlight()
		else:
			remove_highlight()


func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:

			if is_hovered and not is_selected:
				is_selected = true
				is_hovered = false
				remove_highlight()
				open_option_wheel()

			if option_wheel != null and is_instance_valid(option_wheel):
				var mouse_pos = get_viewport().get_mouse_position()
				var wheel_rect = option_wheel.get_global_rect()

				if not wheel_rect.has_point(mouse_pos):
					deselect()
					option_wheel.queue_free()
					option_wheel = null


func open_option_wheel():
	if option_wheel != null and is_instance_valid(option_wheel):
		return

	if option_wheel_scene == null:
		push_warning("Option Wheel scene has not been assigned!")
		return

	option_wheel = option_wheel_scene.instantiate()

	get_tree().root.add_child(option_wheel)

	option_wheel.global_position = get_viewport().get_mouse_position() - Vector2(200, 200)


func highlight():
	for box in original_materials:
		var original_mat = original_materials[box]
		var mat: StandardMaterial3D

		if original_mat == null:
			mat = StandardMaterial3D.new()
		else:
			mat = original_mat.duplicate()

		var original_color = mat.albedo_color

		mat.albedo_color = original_color.lerp(
			highlight_color,
			highlight_strength
		)

		box.material = mat


func remove_highlight():
	for box in original_materials:
		box.material = original_materials[box]


# Call this when you want to allow the object to be selected again.
func deselect():
	is_selected = false
	is_hovered = false
	remove_highlight()
