extends Button

func _on_pressed() -> void:
	self.disabled = true
	GameManager.reset_state()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
