extends Node
## Forest background sounds. Pausable, so they stop with the pause menu and journal.

const WIND_CALM_DB := -18.0
const WIND_TENSE_DB := -8.0
const WALK_DB := 0.0 # quieter than the crunch on entering the bush
const HALF_VIEW_WIDTH := 120.0
const ANIMAL_CALL_SECONDS := 5.0 # the clips themselves run 36-57 s

var _wind: AudioStreamPlayer
var _grass: AudioStreamPlayer
var _deer: AudioStreamPlayer
## Where the walking crunch resumes from.
var _grass_position: float = Sfx.LEAD_IN[Sfx.GRASS]
var _owl: AudioStreamPlayer
var _trees: AudioStreamPlayer
var _trees_wait := randf_range(15.0, 30.0)
var _animal_wait := randf_range(4.0, 9.0)
var _owl_wait := randf_range(5.0, 10.0)
var _low_battery_played := false

func _ready() -> void:
	var crickets := Sfx.make(self, Sfx.CRICKETS, -12.0)
	_wind = Sfx.make(self, Sfx.WIND, WIND_CALM_DB)
	for loop in [crickets, _wind]:
		var start: float = Sfx.LEAD_IN.get(Sfx.CRICKETS, 0.0) if loop == crickets else 0.0
		loop.finished.connect(loop.play.bind(start))
		loop.play(start)
	_grass = Sfx.make(self, Sfx.GRASS, WALK_DB)
	_grass.finished.connect(func(): _grass_position = Sfx.LEAD_IN[Sfx.GRASS])
	_trees = Sfx.make(self, Sfx.TREES, -10.0)
	_deer = Sfx.make(self, Sfx.DEER, -6.0)
	_owl = Sfx.make(self, Sfx.OWL, -6.0)

func _process(delta: float) -> void:
	var tense := not GameManager.sandbox_mode and GameManager.camera_battery < 50
	_wind.volume_db = WIND_TENSE_DB if tense else WIND_CALM_DB

	if not _low_battery_played and not GameManager.sandbox_mode and GameManager.camera_battery <= 25:
		_low_battery_played = true
		Sfx.play(self, Sfx.LOW_BATTERY)

	var panning := (Input.is_action_pressed("pan_left") or Input.is_action_pressed("pan_right")) \
		and not GameManager.is_gameplay_input_locked() and not GameManager.is_camera_closeup_active()
	if panning and not _grass.playing:
		_grass.play(_grass_position)
	elif not panning and _grass.playing:
		_grass_position = _grass.get_playback_position()
		_grass.stop()

	_trees_wait -= delta
	if _trees_wait <= 0.0:
		_trees_wait = randf_range(15.0, 30.0)
		_trees.play()

	_animal_wait -= delta
	if _animal_wait <= 0.0:
		_animal_wait = randf_range(4.0, 9.0)
		if _is_on_screen("deer"):
			_call_out(_deer, Sfx.DEER)

	_owl_wait -= delta
	if _owl_wait <= 0.0:
		_owl_wait = randf_range(12.0, 25.0)
		_call_out(_owl, Sfx.OWL)

func _is_on_screen(creature_name: String) -> bool:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return false
	return get_tree().get_nodes_in_group("creatures").any(func(c):
		return c.creature_name == creature_name and c.visible \
			and absf(c.global_position.x - cam.global_position.x) < HALF_VIEW_WIDTH)

func _call_out(player: AudioStreamPlayer, file: String) -> void:
	if player.playing:
		return
	player.play(Sfx.LEAD_IN[file])
	await get_tree().create_timer(ANIMAL_CALL_SECONDS, false).timeout
	player.stop()
