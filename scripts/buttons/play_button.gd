extends Button

func _on_pressed() -> void:
	self.disabled = true
	$"../ExitButton".disabled = true
	get_tree().change_scene_to_file("res://scenes/Forest.tscn")
