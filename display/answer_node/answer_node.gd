class_name AnswerNode extends Control


@export var number_sprite : Texture2D

@onready var text_label: Label = $Label
@onready var sprite: TextureRect = $TextureRect

var revealed : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	if number_sprite:
		sprite.texture = number_sprite
		
	sprite.visible = false
	text_label.visible = false
	
func set_text(text : String) -> void:
	text_label.text = text
	if text.is_empty():
		reveal()
	else:
		sprite.visible = true
	
func reveal():
	sprite.visible = false
	text_label.visible = true
	
func reset():
	sprite.visible = false
	text_label.visible = false
