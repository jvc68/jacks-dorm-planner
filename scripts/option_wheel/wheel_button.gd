
extends TextureButton

@export var hover_text: String = "Button Description"
@export var hover_delay: float = 0.5
@export var mouse_move_threshold: float = 2.0
@export var tooltip_offset: Vector2 = Vector2(15, 15)

@export_group("Tooltip Style")

var tooltip_label: Label
var tooltip_panel: PanelContainer
var tooltip_layer: CanvasLayer

var hover_timer: float = 0.0
var is_hovering: bool = false
var last_mouse_position: Vector2

func _has_point(point: Vector2) -> bool:
	if texture_normal == null:
		return false

	var image = texture_normal.get_image()
	if image == null:
		return false

	var pixel = point / size * Vector2(image.get_size())
	var pixel_pos = Vector2i(pixel)

	if pixel_pos.x < 0 or pixel_pos.y < 0:
		return false

	if pixel_pos.x >= image.get_width() or pixel_pos.y >= image.get_height():
		return false

	return image.get_pixelv(pixel_pos).a > 0.1

func _ready():
	focus_mode = Control.FOCUS_NONE
	# Create a CanvasLayer to draw above the game UI.
	tooltip_layer = CanvasLayer.new()
	tooltip_layer.layer = 128
	get_tree().root.add_child(tooltip_layer)

	# Create tooltip panel.
	tooltip_panel = PanelContainer.new()
	tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_panel.hide()
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.48, 0.48, 0.50, 1.0)
	panel_style.border_color = Color(0.32, 0.32, 0.34, 1.0)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.set_content_margin_all(5)
	tooltip_panel.add_theme_stylebox_override("panel", panel_style)

	# Create label.
	tooltip_label = Label.new()
	tooltip_label.text = hover_text

	tooltip_label.add_theme_font_size_override("font_size", 30)

	tooltip_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95))

	tooltip_panel.add_child(tooltip_label)

	# Add tooltip to topmost CanvasLayer.
	tooltip_layer.add_child(tooltip_panel)

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _process(delta):
	if not is_hovering:
		return

	var current_mouse_position = get_viewport().get_mouse_position()

	# Detect mouse movement.
	if current_mouse_position.distance_to(last_mouse_position) > mouse_move_threshold:
		hover_timer = 0.0
		last_mouse_position = current_mouse_position
		tooltip_panel.hide()
		return

	# Count time while mouse is stationary.
	hover_timer += delta

	if hover_timer >= hover_delay and not tooltip_panel.visible:
		tooltip_label.text = hover_text

		# Position once when appearing.
		tooltip_panel.position = current_mouse_position + tooltip_offset

		tooltip_panel.reset_size()
		tooltip_panel.show()


func _on_mouse_entered():
	is_hovering = true
	hover_timer = 0.0
	last_mouse_position = get_viewport().get_mouse_position()


func _on_mouse_exited():
	is_hovering = false
	hover_timer = 0.0
	tooltip_panel.hide()


func _exit_tree():
	if is_instance_valid(tooltip_layer):
		tooltip_layer.queue_free()
