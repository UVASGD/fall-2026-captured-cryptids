extends Sprite2D

@export var battery_state: int = 4
@export var battery_depletion: int = 1
@export var battery_timer: float = 3.0
var battery_on: bool = false
var battery: int = GameManager.camera_battery

var battery_textures: Array[Texture2D] = [
	preload("res://assets/art/battery/battery0.png"),
	preload("res://assets/art/battery/battery1.png"),
	preload("res://assets/art/battery/battery2.png"),
	preload("res://assets/art/battery/battery3.png"),
	preload("res://assets/art/battery/battery4.png")
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	battery_on = false
	update_battery_display()
	if GameManager.sandbox_mode:
		return
	while battery > 0:
		await depletionTimer()
		battery = maxi(battery - battery_depletion, 0)
		# Shared value drives the music switch and the out-of-battery ending.
		GameManager.camera_battery = battery
		update_battery_display()

func _process(_delta: float) -> void:
	if $DepletionDebug.visible != false:
		$DepletionDebug.text = "%.1f" % $DepletionTimer.time_left

func update_battery_display() -> void:
	if GameManager.sandbox_mode:
		battery = 100
	battery_state = ceili(battery / 25.0)
	texture = battery_textures[battery_state]
	$BatteryPercent.text = "∞" if GameManager.sandbox_mode else str(battery) + "%"
	# The pixel font squeezes ∞ into one narrow character cell, so widen it.
	$BatteryPercent.scale.x = 2.0 if GameManager.sandbox_mode else 1.0
	
func depletionTimer() -> void:
	$DepletionTimer.wait_time = battery_timer
	$DepletionTimer.start()
	await $DepletionTimer.timeout
