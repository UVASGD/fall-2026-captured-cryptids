class_name Sfx
## Plays the sound effects in assets/audio/sound effects on the "Sounds" bus.

const DIR := "res://assets/audio/sound effects/"
const CLICK := "camera click sfx.mp3"
const CLICK_DEPOSIT := "camera click and deposit.mp3"
const INCORRECT := "cc incorrect picture sfx.wav"
const LOW_BATTERY := "camera low battery sfx.mp3"
const WRITING := "notebook writing sfx.mp3"
const PAGE_TURN := "page turn sfx.mp3"
const DEER := "deer sfx.mp3"
const OWL := "owls screeching & hooting sfx.mp3"
const CRICKETS := "crickets sfx.wav"
const WIND := "wind sfx.wav"
const TREES := "swaying trees sfx.mp3"
const GRASS := "grass-leaves crunching sfx.wav"

## Seconds of silence at the start of each clip, skipped so sounds hit on time.
const LEAD_IN := {
	CLICK: 0.3, CLICK_DEPOSIT: 0.32, INCORRECT: 0.5, LOW_BATTERY: 0.14,
	WRITING: 1.65, PAGE_TURN: 2.25, DEER: 0.9, OWL: 0.2, CRICKETS: 0.8, GRASS: 4.0,
}
const WRITING_DB := 9.0 # boosted, that recording is very quiet
const WRITING_SECONDS := 0.8 # just a quick jot
const GRASS_DB := 8.0 # boosted, quiet recording (peaks around -15 dB)
const INCORRECT_DB := -6.0

## The one-shot currently playing for each file.
static var _active := {}

## A reusable player parented to owner (it stops when owner is freed).
static func make(owner: Node, file: String, volume_db := 0.0) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = load(DIR + file)
	player.bus = &"Sounds"
	player.volume_db = volume_db
	owner.add_child(player)
	return player

## Play once, then clean up. Keeps playing while the journal pauses the tree.
## Replaying a sound restarts it, so it never overlaps itself.
## max_seconds > 0 cuts a long clip short.
static func play(owner: Node, file: String, volume_db := 0.0, max_seconds := 0.0) -> void:
	var old = _active.get(file)
	if is_instance_valid(old):
		old.stop()
		old.queue_free()
	var player := make(owner, file, volume_db)
	_active[file] = player
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.finished.connect(player.queue_free)
	player.play(LEAD_IN.get(file, 0.0))
	if max_seconds > 0.0:
		owner.get_tree().create_timer(max_seconds).timeout.connect(func():
			if is_instance_valid(player):
				player.queue_free())
