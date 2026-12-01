extends Button

func _on_pressed() -> void:
	self.disabled = true
	$"../PlayButton".disabled = true
	get_tree().quit()
