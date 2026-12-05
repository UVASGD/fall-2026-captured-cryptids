extends Sprite2D

@export var battery_state: int = 4
@export var battery_depletion: int = 1
@export var battery_timer: float = 3.0

var battery_textures: Array[Texture2D] = [
	preload("res://assets/art/battery/battery0.png"),
	preload("res://assets/art/battery/battery1.png"),
	preload("res://assets/art/battery/battery2.png"),
	preload("res://assets/art/battery/battery3.png"),
	preload("res://assets/art/battery/battery4.png")
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_battery_display()
	if GameManager.sandbox_mode:
		return
	
	while battery > 0:
		await depletionTimer()
		GameManager.camera_battery = maxi(GameManager.camera_battery - battery_depletion, 0)
		update_battery_display()

func _process(_delta: float) -> void:
	if $DepletionDebug.visible != false:
		$DepletionDebug.text = "%.1f" % $DepletionTimer.time_left

func update_battery_display() -> void:
	var current_battery := GameManager.camera_battery
	battery_state = ceili(current_battery / 25.0)
	texture = battery_textures[battery_state]
	$BatteryPercent.text = str(current_battery) + "%"
	
func depletionTimer() -> void:
	$DepletionTimer.wait_time = battery_timer
	$DepletionTimer.start()
	await $DepletionTimer.timeout
