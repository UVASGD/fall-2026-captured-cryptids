extends Button

func _ready() -> void:
	self.disabled = false
	$"../Fade/MenuFades".play("MenuFades")

func _on_pressed() -> void:
	self.disabled = true
	$"../SandboxButton".disabled = true
	$"../CreditsButton".disabled = true
	var animation = $"../Fade/MenuFades"
	animation.play("ReverseMenuFadees")
	await animation.animation_finished
	get_tree().change_scene_to_file("res://scenes/Forest.tscn")
