extends Button

func _ready() -> void:
	self.disabled = false

func _on_pressed() -> void:
	self.disabled = true
	$"../SandboxButton".disabled = true
	$"../CreditsButton".disabled = true
	get_tree().change_scene_to_file("res://scenes/Forest.tscn")
