extends Panel
class_name PopUp

var title: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if title == "Controls":
		$Body.text = "A/Right Arrow Keys: Move right
		D/Left Arrow Keys: Move Left
		R Key: Open Camera
		E Key: Open Journal
		Left Click: Take photos/Pick Up
		Esc Key: Pause Menu"
	GameManager._popup_open = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if GameManager._is_loading:
		return
	var animation = $PopupAnimations
	animation.play("close")
	await animation.animation_finished
	GameManager._popup_open = false
	queue_free()
