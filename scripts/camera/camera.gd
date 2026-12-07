extends AnimatedSprite2D

@onready var camera_hitbox: Area2D = $Area2D

var overlapped_areas: Array[Creature] = []
@export var brightness_modifier := 0.5

func _ready() -> void:
	visible = GameManager.is_camera_open()
	camera_hitbox.area_entered.connect(_on_area_entered)
	camera_hitbox.area_exited.connect(_on_area_exited)
	GameManager.camera_active_changed.connect(_on_camera_active_changed)

func _on_area_entered(node: Node2D):
	if node is not CreatureHitbox:
		return
	var creature: Creature = node.get_parent()
	if creature == null or overlapped_areas.has(creature):
		return
	overlapped_areas.append(creature)
	_refresh_highlight()

func _on_area_exited(node: Node2D):
	if node is not CreatureHitbox:
		return
	var creature: Creature = node.get_parent()
	overlapped_areas.erase(creature)
	if is_instance_valid(creature) and not creature.is_captured:
		creature.modulate = Color.WHITE
		creature.set_revealed(false)
	_refresh_highlight()

func _on_camera_active_changed(is_active: bool) -> void:
	visible = is_active
	_refresh_highlight()

## The single creature a click would capture: the one closest to the viewfinder centre.
## While zoomed on a creature, only that creature can be targeted.
func _target_creature() -> Creature:
	if not visible:
		return null
	var closeup := GameManager.is_camera_closeup_active()
	if closeup and Creature.leaving_closeup:
		return null
	var has_inside := not get_tree().get_nodes_in_group("closeup_creatures").is_empty()
	var best: Creature = null
	var best_distance := INF
	for creature in overlapped_areas:
		if not is_instance_valid(creature) or creature.is_captured:
			continue
		if not creature.visible:
			continue
		# Inside a close-up, target what lives there; with nothing inside, the zoomed creature.
		if closeup and not (creature.bush_zoom if has_inside else creature.current_state == Creature.State.ZOOMED_IN):
			continue
		var distance := global_position.distance_squared_to(creature.collision_shape.global_position)
		if distance < best_distance:
			best_distance = distance
			best = creature
	return best

func _refresh_highlight() -> void:
	var target := _target_creature()
	for creature in overlapped_areas:
		if not is_instance_valid(creature) or creature.is_captured:
			continue
		var is_target := creature == target
		creature.modulate = _highlight_color() if is_target else Color.WHITE
		creature.set_revealed(is_target)

func _highlight_color() -> Color:
	var value := 1.0 + brightness_modifier
	return Color(value, value, value, 1.0)

func _process(_delta: float) -> void:
	if not GameManager.is_camera_open():
		return
	var camera = get_viewport().get_camera_2d()
	if camera:
		global_position = camera.get_global_mouse_position()
	_refresh_highlight()

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not GameManager.can_capture_with_camera():
		return
	
	# Out of film: swallow the click so nothing is captured.
	if not GameManager.can_take_photo():
		get_viewport().set_input_as_handled()
		return

	var creature := _target_creature()
	if creature and creature.has_closeup_transition and creature.current_state == Creature.State.ZOOMED_OUT:
		creature._when_clicked()
		if creature.current_state == Creature.State.ZOOMED_IN:
			Sfx.play(self, Sfx.GRASS, Sfx.GRASS_DB, 2.0)
			get_viewport().set_input_as_handled()
			return
		creature = null # emptied bush: nothing left to photograph

	if creature == null or creature.is_cryptid == false:
		# No stray shots while zooming back out of a close-up.
		if GameManager.is_camera_closeup_active() and Creature.leaving_closeup:
			return
		if creature != null:
			creature.mark_normal_shot()
		if not GameManager.sandbox_mode:
			GameManager.use_film()
		Sfx.play(self, Sfx.INCORRECT, Sfx.INCORRECT_DB)
		return

	creature._when_clicked()
	Sfx.play(self, Sfx.CLICK_DEPOSIT if creature.bush_zoom else Sfx.CLICK)
	get_viewport().set_input_as_handled()
