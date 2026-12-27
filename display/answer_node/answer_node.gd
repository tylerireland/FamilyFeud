class_name AnswerNode extends Control


@export var number_sprite : Texture2D

@onready var text_label: Label = $Label
@onready var sprite: TextureRect = $TextureRect
@onready var score_box: TextureRect = $ScoreBox
@onready var score_label: Label = $ScoreLabel

var revealed : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	if number_sprite:
		sprite.texture = number_sprite
	if text_label.label_settings != null:
		text_label.label_settings = text_label.label_settings.duplicate()
	sprite.visible = false
	text_label.visible = false
	score_box.visible = false
	score_label.visible = false
	
func set_text(text : String) -> void:
	text_label.text = text.to_upper() + " "
	if text.is_empty():
		reveal()
	else:
		sprite.visible = true
		
func set_score(text : String) ->void:
	score_label.text = text
	
func reveal():
	if text_label.text != " ":
		var font_size = text_label.label_settings.font_size
		while text_label.get_line_count() > 1 and font_size > 80:
			font_size -= 1
			text_label.label_settings.font_size = font_size
		score_box.visible = true
		score_label.visible = true
		
	sprite.visible = false
	text_label.visible = true
	
func reset():
	sprite.visible = false
	text_label.visible = false
	score_box.visible = false
	score_label.visible = false
