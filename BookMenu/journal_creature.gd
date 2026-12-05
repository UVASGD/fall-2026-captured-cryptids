extends AnimatedSprite2D
## Replays a journal creature's animation after a short random pause, like the
## in-game creatures do. The shared SpriteFrames are deliberately non-looping.

@export var wait_low := 2.0
@export var wait_high := 4.0

func _ready() -> void:
	while is_inside_tree():
		play(animation)
		# SceneTree timers keep running while the journal pauses the tree.
		await get_tree().create_timer(randf_range(wait_low, wait_high)).timeout
