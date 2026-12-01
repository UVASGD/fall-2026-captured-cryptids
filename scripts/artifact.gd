extends Sprite2D
class_name Artifact

@export var artifact_name: String = ""

var base_x: float = 0.0

func _ready() -> void:
	base_x = position.x

func _process(_delta: float) -> void:
	# Draw at the copy of our spawn x nearest the camera so we survive the world wrap.
	var cam := get_viewport().get_camera_2d()
	if cam:
		position.x = WorldWrap.nearest_x(base_x, cam.global_position.x)
