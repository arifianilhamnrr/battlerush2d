extends Node

func _ready() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	game.address_input.text = "127.0.0.1"
	game.port_input.text = "24567"
	game._client_join_room("",-1,"player")
	for i in 40:
		await get_tree().create_timer(2.0).timeout
		print("RECONNECT_TICK ", i, " SCREEN ", game.screen, " ACTIVE ", game.net_active, " ATTEMPTS ", game.reconnect_attempts, " STATUS ", game.net_status)
	print("RECONNECT_FINAL SCREEN ", game.screen, " ACTIVE ", game.net_active, " ATTEMPTS ", game.reconnect_attempts)
	get_tree().quit()
