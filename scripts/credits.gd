extends Node2D

@export var scrollspeed: float = 25.0

@onready var credits: RichTextLabel = $CreditsRoll

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	credits.text = """[center]
[font_size=25]Captured Cryptids[/font_size]


[font_size=16]Directors[/font_size]
[font_size=12]
Caroline Bruner
Riley Seewer
[/font_size]



[font_size=16]Programmers[/font_size]
[font_size=12]
Abel Saberhagen
Joshua Licari
Preston Beckwith
[/font_size]



[font_size=16]Artists[/font_size]
[font_size=12]
Caroline Bruner
Riley Seewer
[/font_size]



[font_size=16]Musicians[/font_size]
[font_size=12]
Janet Provitera
Rachel Finegan
[/font_size]



[font_size=16]Writers[/font_size]
[font_size=12]
Blank
[/font_size]



Thank you for playing!

[/center]"""

	await get_tree().process_frame
	
	var screen_h = get_viewport_rect().size.y
	credits.position.y = screen_h
	var end_y = -credits.size.y
	var duration = (screen_h - end_y) / scrollspeed
	
	var tween = create_tween()
	tween.tween_property(credits, "position:y", end_y, duration)
	await tween.finished
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
