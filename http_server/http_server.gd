class_name HttpServer extends Node

signal player_buzz_in()
signal incorrect_answer()
signal next_round()
signal fast_money()
signal points_to_team_one()
signal points_to_team_two()

@export var prompt_manager: PromptManager

var server := TCPServer.new()
var buzzer_locked := false
var lock_timer := 0.0

# Set to 0.0 if you want to unlock manually from your game code instead of a timer
@export var auto_reset_seconds := 3.0

func _ready() -> void:
	server.listen(8080)

func _process(delta: float) -> void:
	# Optional auto-reset timer after someone buzzes in
	if buzzer_locked and auto_reset_seconds > 0.0:
		lock_timer -= delta
		if lock_timer <= 0.0:
			reset_buzzer()

	if server.is_connection_available():
		var client: StreamPeerTCP = server.take_connection()
		await get_tree().create_timer(0.02).timeout
		if client.get_available_bytes() > 0:
			var request := client.get_utf8_string(client.get_available_bytes())
			var first_line := request.split("\r\n")[0]
			
			print(request)
			# Serve the single-button page for both /p1 and /p2
			if first_line.begins_with("GET /p1 ") or first_line.begins_with("GET /p2 ") or first_line.begins_with("GET / "):
				var html := FileAccess.get_file_as_string("res://http_server/button_screen.html").to_utf8_buffer()
				send_response(client, html, "text/html; charset=utf-8")
				
			# Serve the page for the host
			elif first_line.begins_with("GET /host "):
				var html := FileAccess.get_file_as_string("res://http_server/host_screen.html").to_utf8_buffer()
				send_response(client, html, "text/html; charset=utf-8")
			
			# Send board data
			elif first_line.begins_with("GET /board-data "):
				var payload = prompt_manager.get_answer_payload()
				# MAY CAUSE ISSUES?
				if payload.size() > 0:
					send_response(client, payload, "application/json; charset=utf-8")
			
			elif first_line.begins_with("GET /reveal"):
				var array_index = first_line.find("index=") + len("index=")
				var slot = first_line[array_index]
				if slot.is_valid_int():
					prompt_manager.reveal_slot(int(slot))
			
			elif first_line.begins_with("GET /strike "):
				incorrect_buzzer()
			
			elif first_line.begins_with("GET /next-round "):
				on_next_round()
			
			elif first_line.begins_with("GET /fast-money "):
				fast_money_round()
				var html := FileAccess.get_file_as_string("res://http_server/fast_money_host_screen_round_one.html").to_utf8_buffer()
				send_response(client, html, "text/html; charset=utf-8")
			
			elif first_line.begins_with("GET /points-to-team-one "):
				give_points_to_team_one()
				
			elif first_line.begins_with("GET /points-to-team-two "):
				give_points_to_team_two()
				
			# Player 1 buzzed
			elif first_line.begins_with("GET /buzz1 "):
				if not buzzer_locked:
					_lock_buzzer(1)
					send_response(client, "WIN".to_utf8_buffer(), "text/plain")
				else:
					send_response(client, "TOO_LATE".to_utf8_buffer(), "text/plain")
			
			# Player 2 buzzed
			elif first_line.begins_with("GET /buzz2 "):
				if not buzzer_locked:
					_lock_buzzer(2)
					send_response(client, "WIN".to_utf8_buffer(), "text/plain")
				else:
					send_response(client, "TOO_LATE".to_utf8_buffer(), "text/plain")
			
			# Status check so phones dim when the opponent wins and light back up on reset
			elif first_line.begins_with("GET /status "):
				var state := "LOCKED" if buzzer_locked else "READY"
				send_response(client, state.to_utf8_buffer(), "text/plain")
			
			# Serve images
			elif first_line.begins_with("GET /ButtonBackground.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/ButtonBackground.png"), "image/png")
			elif first_line.begins_with("GET /OrangeButton.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/OrangeButton.png"), "image/png")
			elif first_line.begins_with("GET /BlueButton.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/BlueButton.png"), "image/png")
			elif first_line.begins_with("GET /HostBackground.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/HostBackground.png"), "image/png")
			elif first_line.begins_with("GET /RedXButton.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/RedXButton.png"), "image/png")
			elif first_line.begins_with("GET /NextRoundButton.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/NextRoundButton.png"), "image/png")
			elif first_line.begins_with("GET /FastMoneyButton.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/FastMoneyButton.png"), "image/png")
			elif first_line.begins_with("GET /PointsToTeamOne.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/PointsToTeamOne.png"), "image/png")
			elif first_line.begins_with("GET /PointsToTeamTwo.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/PointsToTeamTwo.png"), "image/png")
			elif first_line.begins_with("GET /FastMoneyHostScreenRoundOne.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/FastMoneyHostScreenRoundOne.png"), "image/png")
			elif first_line.begins_with("GET /FastMoneyHostScreenRoundTwo.png "):
				send_response(client, FileAccess.get_file_as_bytes("res://assets/FastMoneyHostScreenRoundTwo.png"), "image/png")
			else:
				client.put_data("HTTP/1.1 404 Not Found\r\nConnection: close\r\n\r\n".to_utf8_buffer())
				
		client.disconnect_from_host()

func incorrect_buzzer():
	incorrect_answer.emit()

func on_next_round():
	next_round.emit()

func fast_money_round():
	fast_money.emit()

func give_points_to_team_one():
	points_to_team_one.emit()
	
func give_points_to_team_two():
	points_to_team_two.emit()
	
func _lock_buzzer(player_num: int) -> void:
	buzzer_locked = true
	lock_timer = auto_reset_seconds
	print("Player %d buzzed in FIRST!" % player_num)
	player_buzz_in.emit()

func reset_buzzer() -> void:
	buzzer_locked = false
	print("Buzzers unlocked and ready!")

func send_response(client: StreamPeerTCP, body: PackedByteArray, content_type := "text/html") -> void:
	var header := (
		"HTTP/1.1 200 OK\r\n" +
		"Content-Type: %s\r\n" % content_type +
		"Content-Length: %d\r\n" % body.size() +
		"Connection: close\r\n\r\n"
	)
	client.put_data(header.to_utf8_buffer())
	client.put_data(body)
