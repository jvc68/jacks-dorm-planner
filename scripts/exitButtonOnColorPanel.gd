extends TextureButton


func _on_pressed() -> void:
	GlobalSignals.updateColorPanel.emit(1)
