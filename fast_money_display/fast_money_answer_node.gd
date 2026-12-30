class_name FastMoneyAnswerNode extends Control

@export var position_marker : Marker2D
@onready var text_label: Label = $Labels

var revealed : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	if position_marker:
		position = position_marker.position
		
func set_text(text : String) -> void:
	text_label.text = text
	
func reset():
	text_label.text = ""
