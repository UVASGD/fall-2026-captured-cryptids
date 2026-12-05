extends Node2D

@onready var fade_rect: ColorRect = $Fades/EndingFade

# Called when the node enters the scene tree for the first time.
func _ready():
	GameManager.out_of_resources.connect(_on_out_of_resources)
	loading_text()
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
	GameManager.set_loading(false)

func _on_out_of_resources() -> void:
	fade_rect.position = Vector2.ZERO
	fade_rect.size = get_viewport_rect().size
	fade_rect.modulate = Color.WHITE
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.visible = true
	
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(fade_rect, "color:a", 1.0, 0.5)
	
	await tween.finished
	print("Fade finished!")
	# get_tree().change_scene_to_file("res://scenes/end_cutscene.tscn")
