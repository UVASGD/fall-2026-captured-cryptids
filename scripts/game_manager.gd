extends Node

## The one source of truth for UI and gameplay state.
## UI scripts request changes here; no scene is allowed to set state flags directly.

signal film_changed(remaining: int, max_film: int)
signal out_of_resources 
var _ending_triggered = false


var max_film := 5
var film_remaining := 5:
	set(value):
		film_remaining = clampi(value, 0, max_film)
		film_changed.emit(film_remaining, max_film)
		_check_end_condition() 


func can_take_photo() -> bool:
	return sandbox_mode or film_remaining > 0

func use_film() -> void:
	film_remaining -= 1

signal journal_visibility_requested(is_open: bool)
signal pause_changed(is_open: bool)
signal pause_settings_changed(is_open: bool)
signal camera_active_changed(is_active: bool)
signal camera_transition_changed(is_active: bool)
signal camera_closeup_changed(is_active: bool)
signal state_changed

# Creature Scene
const CREATURE_SCENE: PackedScene = preload("res://scenes/creature.tscn")
const ARTIFACT_SCENE: PackedScene = preload("res://scenes/artifact.tscn")

# Global camera progress
var pictures_taken: int = 0
var pictures_remaining: int = 10
var camera_battery: int = 100:
	set(value):
		camera_battery = clampi(value, 0, 100)
		_check_end_condition()


# Global journal progress
var recorded_cryptids: Array = []
var recorded_creatures: Array = []
var recorded_artifacts: Array = []
var cryptids_taken: int = 0
var creatures_taken: int = 0

var _journal_open := false
var _journal_transitioning := false
var _pause_open := false
var _pause_settings_open := false
var _camera_open := false
var _camera_transitioning := false
var _camera_closeup_active := false
var _is_loading := false
var _popup_open := false

# Global Main Gameplay Values
var walking_points: float = 0.0
var walking_milestone: float = 0.0
var artifact_milestone: float = 0.0
var creature_milestone_step: float = 175.0
var artifact_milestone_step: float = 250.0
var active_creatures: Array = []
var active_artifacts: Array = []
var max_creatures: int = 6
var max_artifacts: int = 2
var cryptid_chance: float = 0.3

# Global game settings (controlled by options menu)
var _static_toggle := true
var _music_level: float = 1.0
var _sound_level: float = 1.0
var _master_audio_level: float = 1.0
var sandbox_mode: bool = false

func _ready() -> void:
	# This node must continue receiving Escape and journal input while the tree is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path != "res://scenes/Forest.tscn":
		return
	if _is_loading:
		return

	if not event.is_pressed():
		return
	if event is InputEventKey and event.is_echo():
		return

	if event.is_action_pressed("ui_cancel"):
		if _pause_open:
			if _pause_settings_open:
				close_pause_settings()
			else:
				resume_game()
		else:
			open_pause()
		get_viewport().set_input_as_handled()
		return

	# Pause owns all input until it is dismissed. Journal controls are still available
	# because their buttons receive GUI events before this callback.
	if _pause_open:
		return

	if event.is_action_pressed("journal"):
		request_toggle_journal()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("camera"):
		request_toggle_camera()
		get_viewport().set_input_as_handled()

func _check_end_condition() -> void:
	if _ending_triggered or sandbox_mode:
		return
	if film_remaining <= 0 or camera_battery <= 0:
		_ending_triggered = true
		out_of_resources.emit()
		state_changed.emit()


func is_journal_open() -> bool:
	return _journal_open

func is_journal_transitioning() -> bool:
	return _journal_transitioning

func is_pause_open() -> bool:
	return _pause_open

func is_pause_settings_open() -> bool:
	return _pause_settings_open

func is_camera_open() -> bool:
	return _camera_open

func is_camera_transitioning() -> bool:
	return _camera_transitioning

func is_camera_closeup_active() -> bool:
	return _camera_closeup_active

func is_gameplay_input_locked() -> bool:
	return _pause_open or _journal_open or _journal_transitioning or _camera_transitioning or _popup_open or _is_loading

func is_loading() -> bool:
	return _is_loading

func can_capture_with_camera() -> bool:
	return _camera_open and not is_gameplay_input_locked()

func set_loading(value: bool) -> void:
	_is_loading = value

func open_pause() -> void:
	if _pause_open:
		return
	_pause_open = true
	_pause_settings_open = false
	_sync_scene_tree_pause()
	pause_changed.emit(true)
	state_changed.emit()

func resume_game() -> void:
	if not _pause_open:
		return
	_pause_open = false
	_pause_settings_open = false
	pause_changed.emit(false)
	_sync_scene_tree_pause()
	state_changed.emit()

func open_pause_settings() -> void:
	if not _pause_open or _pause_settings_open:
		return
	_pause_settings_open = true
	pause_settings_changed.emit(true)
	state_changed.emit()

func close_pause_settings() -> void:
	if not _pause_settings_open:
		return
	_pause_settings_open = false
	pause_settings_changed.emit(false)
	state_changed.emit()

func request_toggle_journal() -> void:
	if _journal_open:
		request_close_journal()
	else:
		request_open_journal()

func request_open_journal() -> bool:
	if _pause_open or _journal_open or _journal_transitioning or _camera_open or _camera_transitioning:
		return false
	_journal_open = true
	_journal_transitioning = true
	_sync_scene_tree_pause()
	journal_visibility_requested.emit(true)
	state_changed.emit()
	return true

func request_close_journal() -> bool:
	if not _journal_open or _journal_transitioning:
		return false
	_journal_transitioning = true
	journal_visibility_requested.emit(false)
	state_changed.emit()
	return true

## Called by Journal after its opening/closing tween has actually completed.
func complete_journal_transition(is_open: bool) -> void:
	if not _journal_transitioning:
		return
	if is_open and not _journal_open:
		return
	_journal_transitioning = false
	if not is_open:
		_journal_open = false
	_sync_scene_tree_pause()
	state_changed.emit()

func request_toggle_camera() -> bool:
	if _pause_open or _journal_open or _journal_transitioning or _camera_transitioning:
		return false
	_camera_open = not _camera_open
	camera_active_changed.emit(_camera_open)
	state_changed.emit()
	return true

## Returns false if another modal UI or camera movement transition owns gameplay input.
func begin_camera_transition(needs_camera := true) -> bool:
	if needs_camera and not _camera_open:
		return false
	if is_gameplay_input_locked():
		return false
	_camera_transitioning = true
	camera_transition_changed.emit(true)
	state_changed.emit()
	return true

func end_camera_transition() -> void:
	if not _camera_transitioning:
		return
	_camera_transitioning = false
	camera_transition_changed.emit(false)
	state_changed.emit()

func set_camera_closeup_active(is_active: bool) -> void:
	if _camera_closeup_active == is_active:
		return
	_camera_closeup_active = is_active
	camera_closeup_changed.emit(is_active)
	state_changed.emit()

func _sync_scene_tree_pause() -> void:
	get_tree().paused = _pause_open or _journal_open

func reset_state() -> void:
	_ending_triggered = true # refilling must not fire the ending
	camera_battery = 100
	max_film = 5
	film_remaining = max_film
	walking_points = 0.0
	walking_milestone = 0.0
	artifact_milestone = 0.0
	cryptid_chance = 0.3
	active_creatures.clear()
	active_artifacts.clear()
	_ending_triggered = false
	recorded_cryptids.clear()
	recorded_creatures.clear()
	recorded_artifacts.clear()
	sandbox_mode = false
	_pause_open = false
	_pause_settings_open = false
	_journal_open = false
	_journal_transitioning = false
	_camera_open = false
	_camera_transitioning = false
	_camera_closeup_active = false
	_is_loading = false
	_popup_open = false
	get_tree().paused = false
	state_changed.emit()
	
func spawn_creature(creature_name: String, cryptid: bool, close_up: bool, bush_zoom: bool, x: float, y: float) -> Creature:
	var root := get_tree().current_scene.find_child("CreatureRoot", true, false)
	if root == null:
		return null
	
	var frames_path := "res://assets/resources/" + creature_name + "_animations.tres"
	var creature: Creature = CREATURE_SCENE.instantiate()
	creature.creature_name = creature_name
	creature.is_cryptid = cryptid
	creature.has_closeup_transition = close_up
	creature.sprite_frames = load(frames_path)
	creature.position = Vector2(x, y)
	creature.bush_zoom = bush_zoom
	if bush_zoom:
		creature.scale = Vector2(0.5, 0.5) # the close-up is zoomed in
	
	# Hardcoded Camera Hitboxes:
	var hitbox_x: float
	var hitbox_y: float
	var rectangle_x: float
	var rectangle_y: float
	if creature_name == "deer":
		hitbox_x = 1.117
		hitbox_y = 0.352
		rectangle_x = 6.609
		rectangle_y = 7.547
	elif creature_name == "palemoth":
		hitbox_x = 0.121
		hitbox_y = 0.137
		rectangle_x = 4.281
		rectangle_y = 5.516
	elif creature_name == "blackwalnut":
		hitbox_x = 0.063
		hitbox_y = 0.0
		rectangle_x = 4.281
		rectangle_y = 10.813
	elif creature_name == "mothbush":
		hitbox_x = -0.066
		hitbox_y = 0.098
		rectangle_x = 3.875
		rectangle_y = 5.391
	elif creature_name == "owl":
		hitbox_x = -0.375
		hitbox_y = -0.125
		rectangle_x = 5.25
		rectangle_y = 6.25
	elif creature_name == "flytrap":
		hitbox_x = -0.812
		hitbox_y = -0.125
		rectangle_x = 4.625
		rectangle_y = 6.75
	creature.collision_size = Vector2(rectangle_x, rectangle_y)
	creature.collision_position = Vector2(hitbox_x, hitbox_y)
	
	root.add_child(creature)
	return creature

func spawn_artifact(artifact_name: String, x: float, y: float) -> Artifact:
	var root := get_tree().current_scene.find_child("ArtifactRoot", true, false)
	if root == null:
		return null
	
	var sprite_path := "res://assets/art/miniartifacts/Mini" + artifact_name + ".png"
	var artifact: Artifact = ARTIFACT_SCENE.instantiate()
	artifact.artifact_name = artifact_name
	artifact.texture = load(sprite_path)
	artifact.position = Vector2(x, y)
	
	# Hardcoded Click Hitboxes:
	var rectangle_x: float
	var rectangle_y: float
	if artifact_name == "Lighter":
		rectangle_x = 2.5
		rectangle_y = 3.75
	else:
		rectangle_x = 5.0
		rectangle_y = 5.0
	artifact.collision_size = Vector2(rectangle_x, rectangle_y)
	
	root.add_child(artifact)
	return artifact

func despawn_creature() -> void:
	if active_creatures.is_empty():
		return
	var despawning_creature: Creature
	despawning_creature = active_creatures.pop_front()
	if is_instance_valid(despawning_creature):
		despawning_creature.despawn()
	
	if despawning_creature.creature_name == "mothbush":
		despawning_creature = active_creatures.pop_front()
		if is_instance_valid(despawning_creature):
			despawning_creature.despawn()

func despawn_artifact() -> void:
	if active_artifacts.is_empty():
		return
	var despawning_artifact: Artifact
	despawning_artifact = active_artifacts.pop_front()
	if is_instance_valid(despawning_artifact):
		despawning_artifact.despawn()

func start_spawn() -> void:
	# Placeholder spawns, in the future put these spawns into actual levels
	# Spawn Creature parameters: Creature Name, Cryptid?, Zoom in?, Bush Zoom?, x, y
	_is_loading = true
	await get_tree().process_frame
	
	if sandbox_mode:
		spawn_creature("deer", false, false, false, -740.0, 15.0)
		spawn_creature("blackwalnut", false, false, false, -635.0, -8.0)
		spawn_creature("owl", false, false, false, -470.0, 25.0)
		spawn_creature("deer", true, false, false, -365.0, 15.0)
		spawn_creature("blackwalnut", true, false, false, 70.0, -8.0)
		spawn_creature("owl", true, false, false, -5.0, 25.0)
		spawn_creature("mothbush", false, true, false, 150.0, 20.0)
		spawn_creature("flytrap", false, false, false, -200.0, 30.0)
		spawn_creature("flytrap", true, false, false, -110.0, 30.0)
		spawn_creature("palemoth", false, false, true, 122.0, 10.0)
		spawn_creature("palemoth", true, false, true, 178.0, 10.0)

		# Spawn Artifact parameters: Artifact Name, x, y
		spawn_artifact("AudioRecorder", 70, 25.0) #
		spawn_artifact("Polaroid", -635, 25)
		spawn_artifact("BearCan", -275, 30)
		spawn_artifact("Lighter", 10, -15) #
		spawn_artifact("Map", -545, 15)
	else:
		var chosen_creature: String
		var chosen_artifact: String
		var creature_node: Creature
		var artifact_node: Artifact
		var cryptid_randomizer: bool = false
		var creature_spawner: Array = ["deer", "blackwalnut", "owl", "mothbush", "flytrap"]
		var artifact_spawner: Array = ["AudioRecorder", "Polaroid", "BearCan", "Lighter", "Map"]
		var last_creature_spawned: String
		var x: float
		var y: float
		while camera_battery > 0 && film_remaining > 0:
			var scene := get_tree().current_scene
			if scene == null or scene.scene_file_path != "res://scenes/Forest.tscn":
				break
			if walking_points >= walking_milestone:
				if active_creatures.size() < max_creatures:
					chosen_creature = creature_spawner.pick_random()
					while chosen_creature == last_creature_spawned:
						chosen_creature = creature_spawner.pick_random()
					cryptid_randomizer = randf() < cryptid_chance
					if chosen_creature == "mothbush":
						x = randf_range(-150.0, 150.0)
						y = 20.0
						creature_node = spawn_creature(chosen_creature, false, true, false, x, y)
						active_creatures.append(creature_node)
						creature_node = spawn_creature("palemoth", cryptid_randomizer, false, true, randf_range(x - 50, x + 50), randf_range(-5.0, 5.0))
						active_creatures.append(creature_node)
					else:
						if chosen_creature == "deer":
							x = randf_range(-740.0, -365.0)
							y = 15.0
						elif chosen_creature == "owl":
							x = randf_range(-470.0, -5.0)
							y = 25.0
						elif chosen_creature == "blackwalnut":
							x = randf_range(-635.0, 70.0)
							y = -8.0
						elif chosen_creature == "flytrap":
							x = randf_range(-200.0, -110.0)
							y = 30.0
						creature_node = spawn_creature(chosen_creature, cryptid_randomizer, false, false, x, y)
						active_creatures.append(creature_node)
					last_creature_spawned = chosen_creature
					walking_milestone += creature_milestone_step
				else:
					despawn_creature()
				
			elif walking_points >= artifact_milestone:
				if active_artifacts.size() < max_artifacts:
					if not artifact_spawner.is_empty():
						chosen_artifact = artifact_spawner.pick_random()
						artifact_spawner.erase(chosen_artifact)
						artifact_node = spawn_artifact(chosen_artifact, randf_range(-635.0, 70.0), randf_range(15.0, 30.0))
						active_artifacts.append(artifact_node)
						artifact_milestone += artifact_milestone_step
					else:
						artifact_milestone += 500.0
				else:
					despawn_artifact()
			await get_tree().create_timer(0.5).timeout
