extends Button

func _ready() -> void:
	self.disabled = false

func _on_pressed() -> void:
	self.disabled = true
	$"../PlayButton".disabled = true
	$"../SandboxButton".disabled = true
	get_tree().quit()
