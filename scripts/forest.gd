extends Node2D

@onready var fade_rect: ColorRect = $EndFadeLayer/EndFadeRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("ready fired")
	$AudioStreamPlayer.play()
	
	# Connect to the global state signal
	GameManager.out_of_resources.connect(_on_out_of_resources)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_out_of_resources() -> void:
	fade_rect.visible = true
	
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(fade_rect, "color:a", 1.0, 0.5)
	
	await tween.finished
	print("Fade finished! Ready to load end cutscene.")
	# get_tree().change_scene_to_file("res://scenes/end_cutscene.tscn")
