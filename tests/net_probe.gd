extends Node

func _ready() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var mode: String = "host" if args.has("--host") else ("spectator" if args.has("--spectator") else "client")
	if mode == "host":
		game.room_name_input.text = "Probe Room"
		game.public_address_input.text = ""
		game.code_input.text = ""
		game._host_create_room()
		print("HOST_CREATED ", game.net_status)
		await get_tree().create_timer(3.0).timeout
		print("HOST_ROSTER ", game.room_players, " ROLES ", game.room_roles)
		game._host_start_match()
		await get_tree().create_timer(2.0).timeout
		var probe_snapshot = game._make_network_snapshot()
		print("HOST_SCREEN ", game.screen, " RUNNING ", game.match_running, " SNAPSHOT_BYTES ", var_to_bytes(probe_snapshot).compress(FileAccess.COMPRESSION_ZSTD).size())
		for probe_key in probe_snapshot.keys(): print("PART ", probe_key, " ", var_to_bytes(probe_snapshot[probe_key]).size())
		await get_tree().create_timer(5.0).timeout
		print("HOST_FINAL_ROSTER ", game.room_players, " ROLES ", game.room_roles)
		get_tree().quit()
	else:
		await get_tree().create_timer(1.0 if mode == "client" else 2.0).timeout
		game.address_input.text = "127.0.0.1"
		game.port_input.text = "24567"
		game._client_join_room("",-1,"spectator" if mode == "spectator" else "player")
		await get_tree().create_timer(4.0).timeout
		print("CLIENT_MODE ", mode, " ROLE ", game.net_role, " SCREEN ", game.screen)
		print("CLIENT_ROSTER ", game.room_players, " ROLES ", game.room_roles)
		print("CLIENT_TARGET ", game.player.get("name",""), " REMOTES ", game.remote_players.keys())
		await get_tree().create_timer(4.0).timeout
		print("CLIENT_FINAL ROLE ", game.net_role, " SCREEN ", game.screen, " TARGET ", game.player.get("name",""), " REMOTES ", game.remote_players.keys())
		get_tree().quit()
