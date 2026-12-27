class_name Display extends CanvasLayer

@export var prompt_manager : PromptManager
# Called when the node enters the scene tree for the first time.
@onready var answer_nodes: Control = $Control/AnswerNodes
@onready var red_xs: Control = $RedXs
var total_xs : int = 0

var answers_updated : bool = false

func set_text(index : int, text : String) -> void:
	var node : AnswerNode = answer_nodes.get_child(index)
	if node:
		node.set_text(text)
	
func reveal_answer(index : int) -> void:
	var node : AnswerNode = answer_nodes.get_child(index)
	if node:
		node.reveal()
		
func update_answers(answers : Array[String]) -> void:
	if not answers_updated:
		if answers.is_empty() or answers.size() != answer_nodes.get_child_count():
			print("Invalid answer count")
			return
			
		for i in range(answers.size()):
			print(i)
			var node : AnswerNode = answer_nodes.get_child(i)
			var answer = answers[i]
			node.set_text(answer)
		
		answers_updated = true
		
func incorrect_answer():
	if total_xs < 3:
		red_xs.get_child(total_xs).visible = true
		total_xs += 1

func reset():
	answers_updated = false
	total_xs = 0
	for x in red_xs.get_children():
		x.visible = false
	for node in answer_nodes.get_children():
		node.reset()
