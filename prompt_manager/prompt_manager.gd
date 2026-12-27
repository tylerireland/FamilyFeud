class_name PromptManager extends Node

signal reveal_answer(index : int)
signal update_answers(prompt : Array)

@export var file_path : String
@onready var prompts : Array
var current_prompt : Array[String]

const board_version : int = 1
var revealed_slots : Array[bool] = [false, false, false, false, false, false, false, false]	
var board_payload : PackedByteArray

const total_answers = 9

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	parse_text_file()

func get_answer_payload() -> PackedByteArray:
	var payload : PackedByteArray
	if prompts.size() > 0:
		var question = get_prompt()[0]
		var answers = get_prompt().slice(1)		
		var json := JSON.stringify({
			"version": board_version,
			"prompt": question,
			"answers": answers,
			"revealed": revealed_slots
		})
		payload = json.to_utf8_buffer()
	return payload
	
func parse_text_file():
	var prompt : Array
	var file := FileAccess.open(file_path, FileAccess.READ)
	
	if file == null:
		push_error("Failed to open file")
		return
		
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		
		if line.is_empty():
			continue
			
		# Reached a new prompt, push to big list and restart
		if line[0].is_valid_int() and not prompt.is_empty():
			# Fill in the remaining answers with blank strings
			if prompt.size() != total_answers:
				for i in range(prompt.size(), total_answers):
					prompt.push_back("")
			
			prompts.push_back(prompt.duplicate())
			prompt.clear()
			
		line = line.substr(3)
		prompt.push_back(line)
	
	current_prompt = get_random_prompt()
	
func get_random_prompt() -> Array[String]:
	var random_prompt : Array[String]
	if prompts.size() > 0:
		var chosen_prompt : Variant = prompts[randi_range(0, prompts.size() - 1)]
		if chosen_prompt is Array:
			random_prompt.assign(chosen_prompt)
			# slice(1) send only the answers, not the prompt itself
			update_answers.emit.call_deferred(random_prompt.slice(1))
	return random_prompt
	
func reveal_slot(index : int):
	revealed_slots[index] = true
	reveal_answer.emit(index)
	
func get_prompt() -> Array[String]:
	return current_prompt

func new_game():
	current_prompt = get_random_prompt()
	update_answers.emit(current_prompt)
