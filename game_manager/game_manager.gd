class_name GameManager extends Node

@onready var display: Display = $Display
@onready var http_server: HttpServer = $HttpServer
@onready var prompt_manager: PromptManager = $PromptManager
@onready var audio_player: AudioStreamPlayer2D = $AudioPlayer
@onready var udp_listener: UdpListener = $UdpListener

const FAST_MONEY_DISPLAY_NODE = preload("res://fast_money_display/fast_money_display.tscn")

const wrong_answer_buzzer_sound = preload("res://assets/sounds/family-feud-wrong-answer-buzzer.mp3")
const good_answer_sound = preload("res://assets/sounds/family-feud-good-answer.mp3")
const win_music = preload("res://assets/sounds/family-feud-win-sound-effect.mp3")
const intro_music = preload("res://assets/sounds/intro-family-feud.mp3")
const buzz_in_sound = preload("res://assets/sounds/family-feud-answer-buzzer.mp3")

var fast_money_active := false

const TOTAL_ROUNDS = 3
var current_round = 1

func _ready() -> void:
	prompt_manager.reveal_answer.connect(on_reveal_answer)
	prompt_manager.update_answers.connect(on_update_answers)
	http_server.player_buzz_in.connect(on_buzzer_pressed)
	http_server.incorrect_answer.connect(on_incorrect_answer)
	http_server.next_round.connect(on_next_round)
	http_server.fast_money.connect(on_fast_money)
	http_server.points_to_team_one.connect(on_points_to_team_one)
	http_server.points_to_team_two.connect(on_points_to_team_two)
	udp_listener.team_one_button_pressed.connect(on_team_one_button_pressed)
	udp_listener.team_two_button_pressed.connect(on_team_two_button_pressed)
	
func on_reveal_answer(index : int):
	if not audio_player.playing:
		display.reveal_answer(index)
		audio_player.stream = good_answer_sound
		audio_player.play()
	
func on_update_answers(answers : Array[String]) -> void:
	display.update_answers(answers)
	
func on_incorrect_answer():
	if not audio_player.playing:
		display.incorrect_answer()
		audio_player.stream = wrong_answer_buzzer_sound
		audio_player.play()

func on_buzzer_pressed():
	if not audio_player.playing:
		audio_player.stream = buzz_in_sound
		audio_player.play()

func on_next_round():
	if not fast_money_active:
		if not audio_player.playing:
			audio_player.stream = win_music
			audio_player.play()
			
			display.reset()
			prompt_manager.new_game()

func on_fast_money():
	if not fast_money_active:
		var fast_money_display = FAST_MONEY_DISPLAY_NODE.instantiate()
		add_child(fast_money_display)
		fast_money_display.timer_timeout.connect(on_fast_money_countdown_timeout)
		display.queue_free()
		fast_money_active = true

func on_points_to_team_one():
	display.give_points_to_team_one()
	
func on_points_to_team_two():
	display.give_points_to_team_two()

func on_team_one_button_pressed():
	if not audio_player.playing:
		audio_player.stream = buzz_in_sound
		audio_player.play()
		display.team_button_pressed("One")
	
func on_team_two_button_pressed():
	if not audio_player.playing:
		audio_player.stream = buzz_in_sound
		audio_player.play()
		display.team_button_pressed("Two")

func on_fast_money_countdown_timeout():
	if not audio_player.playing:
		audio_player.stream = wrong_answer_buzzer_sound
		audio_player.play()
