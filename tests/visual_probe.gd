extends Node

const OUT_DIR := "/var/folders/v1/g89w7dvs4rj4q25jmmvxx09m0000gn/T/opencode/br2d_shots"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var game = load("res://scenes/main.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame
	game.fullscreen_enabled = false
	game._apply_display_settings()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280,720))
	await get_tree().process_frame
	DisplayServer.window_set_size(Vector2i(1280,720))
	await get_tree().process_frame
	await get_tree().process_frame
	await _save(game, "01_menu")
	game.screen = "settings"
	await _frames(3)
	await _save(game, "02_settings")
	game.screen = "lobby"
	game.lobby_tab = "browse"
	await _frames(3)
	await _save(game, "03_lobby_browse")
	game.lobby_tab = "host"
	await _frames(3)
	await _save(game, "03b_lobby_host")
	game.lobby_tab = "direct"
	await _frames(3)
	await _save(game, "03c_lobby_direct")
	game.lobby_tab = "room"
	await _frames(3)
	await _save(game, "03d_lobby_room_empty")
	game.screen = "connecting"
	game.net_status = "Connecting to playit.gg tunnel..."
	await _frames(3)
	await _save(game, "03e_connecting")
	game.screen = "lobby"
	game.lobby_tab = "host"
	await _frames(2)
	game._host_create_room()
	await _frames(4)
	await _save(game, "03f_lobby_room_host")
	game._leave_network()
	game._start_level(0)
	await _frames(8)
	await _save(game, "04_gameplay")
	game.screen = "victory"
	game.finish_time = 1.2
	await _frames(3)
	await _save(game, "05_victory")
	game.screen = "gameover"
	game.finish_time = 1.2
	await _frames(3)
	await _save(game, "06_defeat")
	game.screen = "pause"
	await _frames(3)
	await _save(game, "07_pause")
	get_tree().quit()

func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw

func _save(game, label: String) -> void:
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		game.fullscreen_enabled = false
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		await get_tree().process_frame
		DisplayServer.window_set_size(Vector2i(1280,720))
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png(OUT_DIR + "/" + label + ".png")
	print("SHOT ", label, " ", image.get_size())
