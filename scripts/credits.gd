extends Node2D

@export var scrollspeed: float = 25.0
var tween: Tween

@onready var credits: RichTextLabel = $CreditsRoll

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var animation = $Fade/MenuFades
	$Fade.modulate = "ffffff00"
	credits.text = """[center]
[font_size=25]Captured Cryptids[/font_size]


[font_size=16]Directors[/font_size]
[font_size=12]
Caroline Bruner
Riley Seewer
[/font_size]



[font_size=16]Programmers[/font_size]
[font_size=12]
Adam Khalil
Enoch Tan
Joshua Licari
Mike Villanueva
Preston Beckwith
Sydney McClellan
[/font_size]



[font_size=16]Artists[/font_size]
[font_size=12]
Caroline Bruner
Mike Villanueva
Riley Seewer
Sydney McClellan
Wendy Lopez-Ferrufino
[/font_size]



[font_size=16]Musicians[/font_size]
[font_size=12]
Janet Provitera
Rachel Finegan
[/font_size]



[font_size=16]Writers[/font_size]
[font_size=12]
Octavia Miller
[/font_size]


[font_size=16]
Thank you for playing!
[/font_size]
[/center]"""

	await get_tree().process_frame
	
	var screen_h = get_viewport_rect().size.y
	credits.position.y = screen_h
	var end_y = -credits.size.y
	var duration = (screen_h - end_y) / scrollspeed
	tween = create_tween()
	tween.tween_property(credits, "position:y", end_y, duration)
	await tween.finished
	
	animation.play("ReverseMenuFadees")
	await animation.animation_finished
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if tween == null or not tween.is_valid():
		return
	var fast := Input.is_action_pressed("ui_accept") or Input.is_action_pressed("ui_down")
	tween.set_speed_scale(4.0 if fast else 1.0)
