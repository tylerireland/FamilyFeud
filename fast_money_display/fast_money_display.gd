class_name FastMoneyDisplay extends CanvasLayer

signal timer_timeout()

@onready var total_value: Label = $TextureRect/TotalValue
@onready var value_nodes: Control = $ValueNodes
@onready var countdown_label: Label = $TextureRect/CountdownLabel

var timer_started := false

var running_total : int = 0
var timer_float : float = 20
# Called when the node enters the scene tree for the first time.

func _ready() -> void:
	total_value.text = str(running_total)

func _process(delta: float) -> void:
	if timer_float > 0 and timer_started:
		timer_float -= delta
	elif timer_float <= 0:
		timer_timeout.emit()
		timer_started = false
		timer_float = 25.0
	countdown_label.text = str(int(timer_float))
		
func on_update_total(value : int):
	running_total += value
	total_value.text = str(running_total)
	
func _on_texture_button_pressed() -> void:
	timer_started = true
