extends Sprite2D
class_name Artifact

@export var artifact_name: String = ""

@onready var collision_shape: CollisionShape2D = $Hitbox/CollisionShape2D

@export var collision_size: Vector2:
	set(value):
		collision_size = value
		_update_collision()

var base_x: float = 0.0
var _shape_is_unique := false

func _update_collision() -> void:
	if collision_shape == null:
		collision_shape = $Hitbox/CollisionShape2D
	if collision_shape.shape is not RectangleShape2D:
		return
	# Own copy of the shape so artifacts don't resize each other
	if not _shape_is_unique:
		collision_shape.shape = collision_shape.shape.duplicate()
		_shape_is_unique = true
	collision_shape.shape.size = collision_size

func _ready() -> void:
	$Hitbox.visible = true
	base_x = position.x
	$SpawnFade.play("spawn_fade")

func _process(_delta: float) -> void:
	# Draw at the copy of our spawn x nearest the camera so we survive the world wrap.
	var cam := get_viewport().get_camera_2d()
	if cam:
		position.x = WorldWrap.nearest_x(base_x, cam.global_position.x)

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	var shape := collision_shape.shape as RectangleShape2D
	if shape == null:
		return
	var rect: Rect2 = collision_shape.global_transform * shape.get_rect()
	var mouse := get_global_mouse_position()
	var inside := rect.has_point(mouse)

	if not inside:
		return
	if GameManager.is_loading() or GameManager.is_gameplay_input_locked():
		return
	if GameManager.is_camera_open():
		return
	collect()
	get_viewport().set_input_as_handled()

func collect() -> void:
	if GameManager.recorded_artifacts.has(artifact_name):
		return
	var animation = $Collected
	GameManager.recorded_artifacts.append(artifact_name)
	GameManager.active_artifacts.erase(self)
	# Parented to the scene: this artifact frees itself before the clip ends.
	Sfx.play(get_tree().current_scene, Sfx.WRITING, Sfx.WRITING_DB, Sfx.WRITING_SECONDS)
	self.texture = load("res://assets/art/artifacts/" + artifact_name + ".png")
	animation.play("Collected")
	await animation.animation_finished
	queue_free()

func despawn() -> void:
	var animation = $SpawnFade
	animation.play("despawn_fade")
	await animation.animation_finished
	queue_free()
