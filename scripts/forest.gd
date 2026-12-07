extends Node2D

@onready var fade_rect: ColorRect = $Fades/EndingFade
@onready var audio_stream_player: AudioStreamPlayer = $%AudioStreamPlayer
@onready var anim_sprite: AnimatedSprite2D = $EndingCutscene/AnimatedSprite2D
var has_played: bool = false
var ambience: Node

const POPUP_SCENE: PackedScene = preload("res://scenes/popup.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	anim_sprite.visible = false;
	GameManager.out_of_resources.connect(_on_out_of_resources)
	loading_text()
	await GameManager.start_spawn()
	var track: AudioStreamWAV = load("res://assets/audio/NormalSoundingCCLevel.wav")
	audio_stream_player.stream = track
	audio_stream_player.play()
	ambience = preload("res://scripts/forest_ambience.gd").new()
	ambience.name = "ForestAmbience"
	add_child(ambience)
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
	var track: AudioStreamWAV
	GameManager._is_loading = true
	fade_rect.position = Vector2.ZERO
	fade_rect.size = get_viewport_rect().size
	fade_rect.modulate = Color.WHITE
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.visible = true
	
	# 1. Fade the gameplay screen to black
	var fade_out_game := create_tween()
	fade_out_game.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_out_game.tween_property(fade_rect, "color:a", 1.0, 2.0)
	await fade_out_game.finished
	get_tree().paused = false
	
	# 2. Hold on pure black for 1 second, then prep the cutscene underneath
	await get_tree().create_timer(1.0).timeout
	self.find_child("ForestAmbience", true, false).queue_free()
	anim_sprite.visible = true
	GameManager.cryptids_taken = 5
	if GameManager.cryptids_taken == 5:
		anim_sprite.play("ending_1")
		track = load("res://assets/audio/ending_true.wav")
		audio_stream_player.stream = track
		audio_stream_player.play()
	else:
		anim_sprite.play("ending_2")
		track = load("res://assets/audio/ending_bad.wav")
	audio_stream_player.stream = track
	audio_stream_player.play()
		
	# 3. Fade in the cutscene (by fading FadeRect alpha back down to 0)
	var fade_in_cutscene := create_tween()
	fade_in_cutscene.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_in_cutscene.tween_property(fade_rect, "color:a", 0.0, 1.0)
	await fade_in_cutscene.finished
	
	# 4. Wait for the cutscene animation to finish playing
	await anim_sprite.animation_finished
	fade_rect.modulate = Color.WHITE
	
	var animation = $Fades/EndingFade/TransitionFade
	animation.play("transition_fade")
	await animation.animation_finished
	
	GameManager.reset_state()
	if GameManager.cryptids_taken == 5:
		get_tree().change_scene_to_file("res://scenes/credits.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func create_popup(popup_title: String) -> void:
	var popup: PopUp = POPUP_SCENE.instantiate()
	popup.title = popup_title
	
	$PopUps.add_child(popup)
