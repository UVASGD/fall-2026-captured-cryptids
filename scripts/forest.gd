extends Node2D

@onready var audio_stream_player: AudioStreamPlayer = $%AudioStreamPlayer
var has_played: bool = false

const POPUP_SCENE: PackedScene = preload("res://scenes/popup.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	loading_text()
	await GameManager.start_spawn()
	$AudioStreamPlayer.play()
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

func create_popup(popup_title: String) -> void:
	var popup: PopUp = POPUP_SCENE.instantiate()
	popup.title = popup_title
	
	$PopUps.add_child(popup)
