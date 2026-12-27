class_name PromptManager extends Node

signal reveal_answer(index : int)
signal update_answers(prompt : Array)

@export var file_path : String
@onready var prompts : Array
var current_prompt : Array[String]
var used_prompts : Array[int]

const board_version : int = 1
var revealed_slots : Array[bool] = [false, false, false, false, false, false, false, false]
var board_payload : PackedByteArray

const MAX_ELEMENTS = 17

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	parse_csv()

func get_answer_payload() -> PackedByteArray:
	var payload : PackedByteArray
	if prompts.size() > 0:
		var question = get_prompt()[0]
		var answers = get_prompt().slice(1, MAX_ELEMENTS, 2)
		var json := JSON.stringify({
			"version": board_version,
			"prompt": question,
			"answers": answers,
			"revealed": revealed_slots
		})
		payload = json.to_utf8_buffer()
	return payload
	
func parse_csv():
	var file := FileAccess.open(file_path, FileAccess.READ)
	
	if file == null:
		push_error("Failed to open file")
		return
		
	while not file.eof_reached():
		var prompt_array := file.get_csv_line()
		
		if prompt_array.is_empty() or prompt_array.size() > MAX_ELEMENTS:
			continue

		# Fill in the remaining answers with blank strings
		while prompt_array.size() != MAX_ELEMENTS:
			prompt_array.push_back("")
				
		prompts.push_back(prompt_array.duplicate())
		prompt_array.clear()


	current_prompt = get_random_prompt()
	
func get_random_prompt() -> Array[String]:
	var random_prompt : Array[String]
	if prompts.size() > 0:
		var prompt_index = randi_range(0, prompts.size() - 1)
		# Prevent duplicate prompts
		while prompt_index in used_prompts:
			prompt_index = randi_range(0, prompts.size() - 1)
		used_prompts.push_back(prompt_index)
		var chosen_prompt : Variant = prompts[prompt_index]
		
		if chosen_prompt is PackedStringArray:
			random_prompt.assign(chosen_prompt)
			# slice(1) send only the answers, not the prompt itself
			update_answers.emit.call_deferred(random_prompt.slice(1))
	return random_prompt
	
func reveal_slot(index : int):
	reveal_answer.emit(index)
	
func get_prompt() -> Array[String]:
	return current_prompt

func new_game():
	current_prompt = get_random_prompt()
	update_answers.emit(current_prompt)
	revealed_slots = [false, false, false, false, false, false, false, false]
