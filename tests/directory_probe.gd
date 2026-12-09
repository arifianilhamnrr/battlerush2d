extends Node

func _ready() -> void:
	var directory := RoomDirectory.new()
	add_child(directory)
	directory.configure("http://127.0.0.1:8787")
	var listed: Dictionary = await directory.fetch_rooms()
	print("FETCH ", listed)
	var registered: Dictionary = await directory.register_room({"name":"GDScript Probe","host_name":"Ranger","address":"probe.playit.gg","port":24567,"mode":"campaign","mission":1,"players":1,"max_players":8,"is_private":false,"join_code":""})
	print("REGISTER ", registered)
	if registered.get("ok",false):
		var room_id: String = str(registered.get("id",""))
		var token: String = str(registered.get("token",""))
		var heartbeat_result: Dictionary = await directory.heartbeat(room_id,token,{"players":2,"mode":"campaign","mission":1})
		print("HEARTBEAT ", heartbeat_result)
		var code_result: Dictionary = await directory.register_room({"name":"GDScript Private","host_name":"Ranger","address":"probe.playit.gg","port":24567,"mode":"battle_royale","mission":0,"players":1,"max_players":8,"is_private":true,"join_code":"ZXCV12"})
		print("PRIVATE ", code_result)
		var lookup: Dictionary = await directory.fetch_rooms("ZXCV12")
		print("LOOKUP ", lookup)
		var removed: Dictionary = await directory.remove_room(room_id,token)
		print("REMOVE ", removed)
	get_tree().quit()
