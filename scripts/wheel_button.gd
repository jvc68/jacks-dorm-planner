extends TextureButton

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
