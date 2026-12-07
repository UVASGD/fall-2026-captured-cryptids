extends Node2D

@onready var fade_rect: ColorRect = $Fades/EndingFade
@onready var audio_stream_player: AudioStreamPlayer = $%AudioStreamPlayer
var has_played: bool = false

const POPUP_SCENE: PackedScene = preload("res://scenes/popup.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	GameManager.out_of_resources.connect(_on_out_of_resources)
	loading_text()
	await GameManager.start_spawn()
	$AudioStreamPlayer.play()
	add_child(preload("res://scripts/forest_ambience.gd").new())
	$Fades/LoadingBackground/LoadingFade.play("LoadingFade")
	
	if GameManager.sandbox_mode:
		create_popup("Controls")
	else:
		create_popup("Opening")

func loading_text() -> void:
	var dots := 0
	while $Fades/LoadingBackground.visible:
		$Fades/LoadingBackground/LoadingText.text = "Loading" + ".".repeat(dots)
		dots = (dots + 1) % 4
		await get_tree().create_timer(0.5).timeout

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if GameManager.camera_battery < 50 and not has_played:
		var track: AudioStreamWAV = load("res://assets/audio/AbnormalSoundingCCTrack.wav")
		if track.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			track.loop_mode = AudioStreamWAV.LOOP_FORWARD
		audio_stream_player.stream = track
		audio_stream_player.play()
		has_played = true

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
func create_popup(popup_title: String) -> void:
	var popup: PopUp = POPUP_SCENE.instantiate()
	popup.title = popup_title
	
	$PopUps.add_child(popup)
