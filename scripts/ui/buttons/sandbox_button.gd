extends Button

func _ready() -> void:
	self.disabled = false

func _on_pressed() -> void:
	self.disabled = true
	$"../PlayButton".disabled = true
	$"../CreditsButton".disabled = true
	GameManager.sandbox_mode = true
	get_tree().change_scene_to_file("res://scenes/Forest.tscn")
