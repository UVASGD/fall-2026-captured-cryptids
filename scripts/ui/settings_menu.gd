extends Control

@onready var static_toggle: CheckButton = %StaticToggle
@onready var master_slider: HSlider = $%MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sound_slider: HSlider = %SoundSlider
@onready var exit_button: Button = %ExitButton

var _master_bus_index: int = 0
var _sounds_bus_index: int = 1
var _music_bus_index: int = 2

func _ready() -> void:
	static_toggle.button_pressed = GameManager._static_toggle
	music_slider.value = GameManager._music_level
	sound_slider.value = GameManager._sound_level
	master_slider.value = GameManager._master_audio_level

	static_toggle.toggled.connect(_on_static_toggled)
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sound_slider.value_changed.connect(_on_sound_changed)
	exit_button.pressed.connect(GameManager.close_pause_settings)

func _on_static_toggled(is_on: bool) -> void:
	GameManager._static_toggle = is_on
	
func _on_master_changed(value: float) -> void:
	GameManager._music_level = value
	AudioServer.set_bus_volume_db(_master_bus_index, linear_to_db(value))

func _on_music_changed(value: float) -> void:
	GameManager._music_level = value
	AudioServer.set_bus_volume_db(_music_bus_index, linear_to_db(value))

func _on_sound_changed(value: float) -> void:
	GameManager._sound_level = value
	AudioServer.set_bus_volume_db(_sounds_bus_index, linear_to_db(value))
