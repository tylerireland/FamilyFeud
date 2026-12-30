class_name Display extends CanvasLayer

@export var prompt_manager : PromptManager
# Called when the node enters the scene tree for the first time.
@onready var answer_nodes: Control = $Control/AnswerNodes
@onready var red_xs: Control = $Control/RedXs
var total_xs : int = 0
var answers_updated : bool = false

@onready var total_score_label: Label = $Control/ScoreBox/TotalScoreLabel
@onready var team_one_score_label: Label = $Control/TeamOneScoreBox/TeamOneScoreLabel
@onready var team_two_score_label: Label = $Control/TeamTwoScoreBox/TeamTwoScoreLabel
@onready var team_button_press_label: Label = $TeamButtonPressLabel

var running_total : int = 0
var team_one_score : int = 0
var team_two_score : int = 0

func give_points_to_team_one():
	team_one_score += running_total
	running_total = 0
	team_one_score_label.text = str(team_one_score)
	total_score_label.text = str(running_total)

func give_points_to_team_two():
	team_two_score += running_total
	running_total = 0
	team_two_score_label.text = str(team_two_score)
	total_score_label.text = str(running_total)
	
func set_text(index : int, text : String) -> void:
	var node : AnswerNode = answer_nodes.get_child(index)
	if node:
		node.set_text(text)
	
func reveal_answer(index : int) -> void:
	if prompt_manager.revealed_slots[index] == false:
		prompt_manager.revealed_slots[index] = true
	var node : AnswerNode = answer_nodes.get_child(index)
	if node:
		node.reveal()
	running_total += node.score_label.text.to_int()
	total_score_label.text = str(running_total)
		
func update_answers(answers : Array[String]) -> void:
	if not answers_updated:
		if answers.is_empty() or answers.size() != (answer_nodes.get_child_count() * 2): # count * 2 because the answers lists contains the answer and the score
			print("Invalid answer count")
			return
		
		# Set Answers
		var answer_array = answers.slice(0, answers.size(), 2)
		for i in range(answer_array.size()):
			var node : AnswerNode = answer_nodes.get_child(i)
			var answer = answer_array[i]
			node.set_text(answer)
		
		# Set scores
		var score_array = answers.slice(1, answers.size(), 2)
		for i in range(score_array.size()):
			var node : AnswerNode = answer_nodes.get_child(i)
			var score = score_array[i]
			node.set_score(score)
			
		answers_updated = true
		
func incorrect_answer():
	if total_xs < 3:
		red_xs.get_child(total_xs).visible = true
		total_xs += 1

func team_button_pressed(team_name : String):
	team_button_press_label.text = "Team " + team_name
	team_button_press_label.visible = true
	team_button_press_label.pivot_offset = team_button_press_label.size * 0.5
	team_button_press_label.scale = Vector2.ONE

	var t := create_tween()
	for i in range(3):
		t.set_trans(Tween.TRANS_QUAD)
		t.set_ease(Tween.EASE_OUT)
		t.tween_property(team_button_press_label, "scale", Vector2.ONE * 1.25, 0.25)
		t.set_ease(Tween.EASE_IN)
		t.tween_property(team_button_press_label, "scale", Vector2.ONE, 0.25)
	
	t.finished.connect(func() -> void:
		team_button_press_label.visible = false
	, CONNECT_ONE_SHOT)
	
func reset():
	total_score_label.text = "0"
	running_total = 0
	answers_updated = false
	total_xs = 0
	for x in red_xs.get_children():
		x.visible = false
	for node in answer_nodes.get_children():
		node.reset()
