extends Node2D

# Called when the node enters the scene tree for the first time.
func _ready():
	loading_text()
	GameManager.camera_battery = 100
	GameManager.max_film = 24
	await GameManager.start_spawn()
	$AudioStreamPlayer.play()
	$Fades/LoadingBackground/LoadingFade.play("LoadingFade")

func loading_text() -> void:
	var dots := 0
	while $Fades/LoadingBackground.visible:
		$Fades/LoadingBackground/LoadingText.text = "Loading" + ".".repeat(dots)
		dots = (dots + 1) % 4
		await get_tree().create_timer(0.5).timeout

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_loading_fade_animation_finished(anim_name: StringName) -> void:
	$Fades/LoadingBackground.visible = false
