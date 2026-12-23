extends CanvasLayer

@onready var total_value: Label = $TextureRect/TotalValue
@onready var value_nodes: Node2D = $ValueNodes
@onready var countdown_label: Label = $TextureRect/CountdownLabel

var running_total : int = 0
var timer_float : float = 20
# Called when the node enters the scene tree for the first time.

func _ready() -> void:
	total_value.text = str(running_total)
	for value_node : FastMoneyValueNode in value_nodes.get_children():
		value_node.update_total.connect(on_update_total)
		value_node.set_value(randi_range(0,50))

func _process(delta: float) -> void:
	if timer_float > 0:
		timer_float -= delta
		countdown_label.text = str(int(timer_float))
	
func on_update_total(value : int):
	running_total += value
	total_value.text = str(running_total)
