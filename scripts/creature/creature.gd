@tool
extends AnimatedSprite2D
class_name Creature

enum State { ZOOMED_OUT, ZOOMED_IN, CAPTURED }
var current_state: State = State.ZOOMED_OUT

@onready var collision_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var hitbox: CreatureHitbox = $Hitbox

@export var camera: Camera2D

# NEW CHECKBOX: Toggle this ON only for your special Mothbush node!
@export var has_closeup_transition: bool = false 

@export var creature_name: String = ""
@export var is_cryptid: bool = false
@export var wait_low: int = 4
@export var wait_high: int = 8

@export var collision_position: Vector2:
	set(value):
		collision_position = value
		_update_collision()

@export var collision_size: Vector2:
	set(value):
		collision_size = value
		_update_collision()

var base_x: float = 0.0
## Only visible and capturable inside a close-up (the pale moths).
var bush_zoom: bool = false
## Set after a close-up capture so nothing else is clicked while zooming back out.
static var leaving_closeup := false
var is_captured: bool = false
var revealed: bool = false
var normal_path
var cryptid_path

func _update_collision():
	if !collision_shape: 
		collision_shape = $Hitbox/CollisionShape2D
	collision_shape.position.x = collision_position.x
	collision_shape.position.y = collision_position.y
	var shape = collision_shape.shape
	if shape is not RectangleShape2D: return
	shape.size = collision_size

func _when_clicked() -> void:
	if Engine.is_editor_hint(): return
	
	if !has_closeup_transition:
		if GameManager.sandbox_mode == false:
			GameManager.use_film()   # only reached when a creature is in frame
		else:
			modulate = Color.RED if is_cryptid else Color.GREEN
		record_capture()
		is_captured = true
		GameManager.cryptids_taken += 1
		set_revealed(true)
		if bush_zoom:
			leaving_closeup = true
			_leave_closeup()
		return # Stop here so the camera isn't affected

	if !camera:
		camera = get_viewport().get_camera_2d()
	if !camera: return
	match current_state:
		State.ZOOMED_OUT:
			# Don't zoom in once everything inside has been photographed.
			var inside := get_tree().get_nodes_in_group("closeup_creatures")
			if not inside.is_empty() and inside.all(func(c): return c.is_captured):
				return
			var zoom_rect: Rect2 = collision_shape.global_transform * collision_shape.shape.get_rect()
			if camera.transition_to_closeup(zoom_rect):
				current_state = State.ZOOMED_IN
			
		State.ZOOMED_IN:
			if GameManager.sandbox_mode == false:
				GameManager.use_film()   # only reached when a creature is in frame
				
			else:
				modulate = Color.RED if is_cryptid else Color.GREEN
			record_capture()
			is_captured = true
			current_state = State.CAPTURED
			GameManager.cryptids_taken += 1
			
			_leave_closeup()

func _leave_closeup() -> void:
	if !camera:
		camera = get_viewport().get_camera_2d()
	# Pause-respecting timers: the exit must not fire while a menu is open.
	await get_tree().create_timer(0.8, false).timeout
	while is_inside_tree() and GameManager.is_camera_closeup_active() and not camera.transition_back_to_hallway():
		await get_tree().create_timer(0.1, false).timeout

func _on_closeup_changed(is_active: bool) -> void:
	if is_active:
		return
	leaving_closeup = false
	if has_closeup_transition:
		current_state = State.ZOOMED_OUT # the bush can be entered again

func record_capture() -> void:
	var list: Array = GameManager.recorded_cryptids if is_cryptid else GameManager.recorded_creatures
	if not list.has(creature_name):
		list.append(creature_name)
		Sfx.play(self, Sfx.WRITING, Sfx.WRITING_DB, Sfx.WRITING_SECONDS)

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	# Draw at the copy of our spawn x nearest the camera so we survive the world wrap.
	var cam := get_viewport().get_camera_2d()
	if cam:
		position.x = WorldWrap.nearest_x(base_x, cam.global_position.x)
	var zoomed: bool = cam != null and cam.get("showing_closeup") == true
	if bush_zoom:
		var should_be_visible = zoomed
		if visible != should_be_visible:
			visible = should_be_visible
	elif not get_tree().get_nodes_in_group("closeup_creatures").is_empty():
		var should_be_visible = not zoomed # only the close-up's own creatures show inside it
		if visible != should_be_visible:
			visible = should_be_visible

func _ready() -> void:
	self.modulate = "ffffff00"
	if Engine.is_editor_hint():
		return
	base_x = position.x
	add_to_group("creatures")
	GameManager.camera_closeup_changed.connect(_on_closeup_changed)
	leaving_closeup = false
	if bush_zoom:
		add_to_group("closeup_creatures")
		visible = false

	collision_shape.shape = collision_shape.shape.duplicate()
	if collision_size == Vector2.ZERO and sprite_frames:
		var texture := sprite_frames.get_frame_texture(animation, 0)
		if texture:
			collision_size = texture.get_size()
			collision_position = Vector2.ZERO
	_update_collision()
	hitbox.captured.connect(_when_clicked);
	load_animation()
	
	await get_tree().create_timer(randi_range(1,3), false).timeout
	anim_loop()
	if bush_zoom:
		while is_inside_tree() and not visible:
			var tree := get_tree()
			if tree == null:
				return
			await tree.process_frame
			
	if not is_inside_tree():
		return
	
	$SpawnFade.play("spawn_fade")

func set_revealed(value: bool) -> void:
	if is_captured and not value:
		return
	if value == revealed:
		return
	revealed = value
	load_animation()

func load_animation() -> void:
	var target: String = "cryptid" if is_cryptid and (revealed or is_captured) else "normal"
	if animation == target:
		return
	var was_playing := is_playing()
	var old_frame := frame
	var old_progress := frame_progress
	
	animation = target
	set_frame_and_progress(old_frame, old_progress)
	if was_playing:
		play(target)

func anim_loop() -> void:
	while is_inside_tree():
		play(animation)
		var wait = randi_range(wait_low, wait_high)
		await get_tree().create_timer(wait, false).timeout

func despawn() -> void:
	var animation = $SpawnFade
	animation.play("despawn_fade")
	await animation.animation_finished
	queue_free()

func mark_normal_shot() -> void:
	if GameManager.sandbox_mode:
		modulate = Color.GREEN
	if bush_zoom:
		# A wrong shot inside the bush still ends the close-up
		is_captured = true
		leaving_closeup = true
		_leave_closeup()
	elif GameManager.sandbox_mode:
		is_captured = true
