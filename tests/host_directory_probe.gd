extends Node

func _ready() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	game.room_directory.configure("http://127.0.0.1:8787")
	game.room_name_input.text = "Directory Probe"
	game.public_address_input.text = "probe.playit.gg"
	game.public_port_input.text = "24567"
	game.code_input.text = ""
	game._host_create_room()
	await get_tree().create_timer(2.0).timeout
	print("HOST_STATUS ", game.net_status)
	print("HOST_ROOM_ID ", game.host_room_id)
	var listed: Dictionary = await game.room_directory.fetch_rooms()
	var found: bool = false
	if listed.get("ok",false):
		for room in listed.get("rooms",[]):
			if str(room.get("id","")) == game.host_room_id: found = true
	print("DIRECTORY_LISTED ", found, " COUNT ", listed.get("rooms",[]).size())
	game._send_host_heartbeat()
	await get_tree().create_timer(1.0).timeout
	print("HEARTBEAT_STATUS ", game.net_status)
	var room_id: String = game.host_room_id
	await game._remove_host_room()
	await get_tree().create_timer(1.0).timeout
	var after: Dictionary = await game.room_directory.fetch_rooms()
	var still_there: bool = false
	if after.get("ok",false):
		for room in after.get("rooms",[]):
			if str(room.get("id","")) == room_id: still_there = true
	print("REMOVED ", not still_there, " ID ", room_id)
	get_tree().quit()
