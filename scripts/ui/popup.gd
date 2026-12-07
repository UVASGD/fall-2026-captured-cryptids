extends Panel
class_name PopUp

var title: String
var counter: int
var closing_animation: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_text()
	GameManager._popup_open = true

func set_text() -> void:
	if title == "Controls":
		$Title.text = title
		$Title.visible = true
		set_alignments(0, 0)
		$Body.text = "D/Right Arrow Keys: Move right
		A/Left Arrow Keys: Move Left
		R Key: Open/Close Camera
		E Key: Open/Close Journal
		Left Click: Take photos/Pick Up
		Esc Key: Pause Menu"
		$Exit.text = "Click anywhere to close"
	elif title == "Opening":
		counter = 6
		$Title.visible = false
		set_alignments(1, 1)
		$Body.text = "You wake up. Spending so many nights in a camper van hasn’t been kind to your back. 
		How many nights has it been anyways? It doesn’t matter– you’ve got work to do."
		$Exit.text = "Click anywhere to continue"
	elif title == "Goal":
		$Title.text = title
		$Title.visible = true
		$Body.text = "Photograph the cryptids while avoiding the real creatures as to not waste your film.
		Be quick– your camera’s battery will drain faster than you think, and who knows what comes out in the woods at night…" 

func swap_text_opening() -> void:
	if counter == 5:
		$Body.text = "For months, hikers have been reporting sightings of bizarre, misshapen animals in these woods, but none have been able to capture them in photos, and you’re determined to be the first."
	elif counter == 4:
		$Body.text = "You grab your notebook; it’s still empty, with plenty of room for pictures and notes on what you find."
	elif counter == 3:
		$Body.text = "You check your camera and realize there’s only enough film for a few photos.
		You desperately search through your storage, but this appears to be your final roll of film."
	elif counter == 2:
		$Body.text = "You’ll have to make do– this is your last chance to capture proof of cryptids’ existence and find the truth once and for all.
		You sling your bag onto your shoulder and step out into the forest…"
	elif counter == 1:
		title = "Goal"
		set_text()
	elif counter == 0:
		title = "Controls"
		set_text()

func set_alignments(horizontal: int, vertical: int) -> void:
	$Body.horizontal_alignment = horizontal
	$Body.vertical_alignment = vertical

func _input(event: InputEvent) -> void:
	get_viewport().set_input_as_handled()
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if GameManager._is_loading || closing_animation:
		return
	if counter > 0:
		counter -= 1
		swap_text_opening()
	else:
		closing_animation = true
		var animation = $PopupAnimations
		animation.play("close")
		await animation.animation_finished
		GameManager._popup_open = false
		queue_free()
