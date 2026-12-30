class_name FastMoneyValueNode extends Control

signal update_total(value)

@export var position_marker : Marker2D
@onready var label: Label = $Label

var revealed : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	if position_marker:
		position = position_marker.position
		
func set_value(value : int) -> void:
	label.text = str(value)
	update_total.emit(value)
	
func reset():
	label.text = ""
