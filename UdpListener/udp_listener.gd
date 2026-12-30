class_name UdpListener extends Node

signal team_one_button_pressed()
signal team_two_button_pressed()

const PORT := 4242
var udp := PacketPeerUDP.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var err := udp.bind(PORT)
	if err != OK:
		push_error("Unable to connect.")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	while udp.get_available_packet_count() > 0:
		var message := udp.get_packet().get_string_from_utf8()
		print(message)
		if message == "Button One":
			team_one_button_pressed.emit()
		elif message == "Button Two":
			team_two_button_pressed.emit()
			
func _exit_tree() -> void:
	udp.close()
