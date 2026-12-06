extends Node2D

# Battle Rush: a compact, self-contained platform shooter. Art is drawn in code
# so the project opens without external asset dependencies.
const W := 1280.0
const H := 720.0
const WORLD_WIDTH := 4600.0
const GRAVITY := 1100.0
const WEAPON_NAMES := ["PISTOL", "ASSAULT RIFLE", "SHOTGUN", "SNIPER RIFLE", "MACHINE GUN"]
const WEAPON_DAMAGE := [36.0, 21.0, 18.0, 78.0, 12.0]
const PROJECTILE_SPEEDS := [1050.0, 1180.0, 850.0, 1650.0, 1120.0]
const MAGAZINES := [12, 30, 6, 5, 60]
const FIRE_DELAYS := [0.30, 0.09, 0.66, 0.88, 0.055]
const ENEMY_UNIFORMS := [Color("526f57"), Color("865448"), Color("526d82"), Color("8b7448"), Color("70557e")]
const ENEMY_SKINS := [Color("e5b28a"), Color("d89c7d"), Color("c9876c"), Color("edc59b"), Color("dba47c")]
const MISSION_BACKDROPS := [
	"res://assets/backgrounds/missions/level_01.svg",
	"res://assets/backgrounds/missions/level_02.svg",
	"res://assets/backgrounds/missions/level_03.svg",
	"res://assets/backgrounds/missions/level_04.svg",
	"res://assets/backgrounds/missions/level_05.svg",
	"res://assets/backgrounds/missions/level_06.svg",
	"res://assets/backgrounds/missions/level_07.svg",
	"res://assets/backgrounds/missions/level_08.svg",
	"res://assets/backgrounds/missions/level_09.svg",
	"res://assets/backgrounds/missions/level_10.svg"
]
const LEVELS := [
	{"name":"DESERT MILITARY BASE", "sky":Color("e9a85e"), "ground":Color("725139"), "accent":Color("d4a458"), "objective":"CLEAR THE OUTPOST", "enemy_count":6, "description":"Sand, armor and watchtowers."},
	{"name":"ABANDONED WARZONE", "sky":Color("817c76"), "ground":Color("494542"), "accent":Color("a96c4d"), "objective":"SECURE THE RUINS", "enemy_count":8, "description":"Ruined streets and burning wrecks."},
	{"name":"MILITARY INDUSTRIAL ZONE", "sky":Color("607487"), "ground":Color("41464f"), "accent":Color("c47a47"), "objective":"BREACH THE STEELWORKS", "enemy_count":10, "description":"Foundries, cranes and steel."},
	{"name":"NIGHT MOUNTAIN FOOTHILLS", "sky":Color("17223c"), "ground":Color("242b37"), "accent":Color("55a7c8"), "objective":"ADVANCE THROUGH THE FOOTHILLS", "enemy_count":11, "description":"Night patrols guard the lower ridge."},
	{"name":"MOUNTAIN SUMMIT HEADQUARTERS", "sky":Color("4a3336"), "ground":Color("39363b"), "accent":Color("e25c4d"), "objective":"CLIMB TO THE SUMMIT / DEFEAT COMMANDER", "enemy_count":12, "description":"Climb the fortress ridge and defeat its boss."},
	{"name":"ALPINE SUPPLY PASS", "sky":Color("9fcfe0"), "ground":Color("596a72"), "accent":Color("bce5ed"), "objective":"SECURE THE HIGH PASS", "enemy_count":14, "description":"Snow bridges, pine cliffs, and a convoy wreck."},
	{"name":"JUNGLE RIVER RUINS", "sky":Color("78b99a"), "ground":Color("435848"), "accent":Color("86bd67"), "objective":"CROSS THE RUINED CANOPY", "enemy_count":15, "description":"Overgrown ruins above a flooded ravine."},
	{"name":"COASTAL FORTRESS", "sky":Color("8bc1ca"), "ground":Color("6e6254"), "accent":Color("e6c276"), "objective":"BREACH THE SHORE BATTERY", "enemy_count":16, "description":"Sea cliffs, bunkers, and a fortified pier."},
	{"name":"VOLCANIC FOUNDRY", "sky":Color("573b46"), "ground":Color("40343a"), "accent":Color("ff8b4c"), "objective":"SHUT DOWN THE LAVA WORKS", "enemy_count":17, "description":"A smelter carved into an active volcano."},
	{"name":"ARCTIC COMMAND", "sky":Color("40536e"), "ground":Color("3e4e60"), "accent":Color("8ddbed"), "objective":"TAKE THE FINAL COMMAND POST", "enemy_count":18, "description":"Storm the polar base and eliminate its general."}
]
var screen := "menu"
var selected_level := 0
var unlocked_level := 0
var level_index := 0
var level_enemy_total := 0
var level_elapsed := 0.0
var victory_elapsed := 0.0
var level_transition_alpha := 0.0
var backdrop: Texture2D
var backdrop_sky := Color("0b1214")
var backdrop_ground := Color("0b1214")
var corner_logo: Texture2D
var match_mode := "campaign"
var battle_royale_elapsed := 0.0
var battle_royale_zone_center := Vector2(2300.0, 390.0)
var battle_royale_zone_radius := 2300.0
var battle_royale_zone_tick := 0.0
var battle_royale_winner_id := 0
var battle_royale_rating := 1000
var battle_royale_result_saved := false
var extraction_open := false
var extraction_rect: Rect2 = Rect2(WORLD_WIDTH - 175.0, 545.0, 115.0, 105.0)
var camera_x: float = 0.0
var player := {"pos":Vector2(150, 520), "vel":Vector2.ZERO, "health":100.0, "fuel":100.0, "grounded":false, "facing":1.0, "invuln":0.0}
var enemies: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var pickups: Array[Dictionary] = []
var platforms: Array[Rect2] = []
var platform_surfaces: Array[PackedVector2Array] = []
var ammo := [12, 30, 6, 5, 60]
var reserve_ammo := [0, 90, 24, 20, 180]
var weapon := 0
var kills := 0
var score := 0
var fire_timer := 0.0
var reload_timer := 0.0
var jet_fx := 0.0
var shake := 0.0
var message_timer := 0.0
var last_mouse := Vector2.ZERO
var screen_shake_enabled := true
var effects: Array[Dictionary] = []
var sfx_players: Dictionary = {}
var was_jetting := false
var audio_output_available := true
var reloading_weapon := -1
var ui_font: Font = ThemeDB.fallback_font
var music_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer
var audio_levels := {"music":0.42, "shooting":0.72, "explosions":0.72, "environment":0.48}
var audio_muted := false
var settings_return_screen := "menu"
var local_paused := false
var username_input: LineEdit
var address_input: LineEdit
var net_status := "Create a room or join a host by IP address."
var net_host := false
var net_active := false
var room_port := 24567
var remote_players: Dictionary = {}
var room_players: Dictionary = {}
var net_snapshot_timer := 0.0
var net_input_timer := 0.0
var network_jump_pressed := false
var network_reload_pressed := false
var network_player_name := "Ranger"
var network_bullet_count := 0
var network_seen_kills := 0
var pending_touch: Dictionary = {}
var touch_move := 0.0
var touch_move_vector := Vector2.ZERO
var movement_touch_id := -1
var touch_jump := false
var touch_jump_pressed := false
var touch_jet := false
var touch_fire := false
var show_touch_controls := false
var touch_controls_preview := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_configure_display()
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	audio_output_available = DisplayServer.get_name() != "headless"
	show_touch_controls = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	var font_resource: Font = load("res://assets/fonts/Rajdhani-SemiBold.ttf") as Font
	if font_resource != null: ui_font = font_resource
	corner_logo = load("res://assets/branding/uin_logo.png") as Texture2D
	var profile := ConfigFile.new()
	profile.load("user://player_profile.cfg")
	battle_royale_rating = int(profile.get_value("ranked", "rating", 1000))
	unlocked_level = clampi(int(profile.get_value("campaign", "unlocked_level", 0)),0,LEVELS.size()-1)
	username_input = LineEdit.new()
	username_input.position = Vector2(445, 262)
	username_input.size = Vector2(390, 42)
	username_input.placeholder_text = "CALLSIGN"
	username_input.text = "Player 1"
	username_input.add_theme_font_override("font", ui_font)
	username_input.add_theme_font_size_override("font_size", 20)
	add_child(username_input)
	address_input = LineEdit.new()
	address_input.position = Vector2(445, 350)
	address_input.size = Vector2(390, 42)
	address_input.placeholder_text = "HOST PUBLIC / LAN IP ADDRESS"
	address_input.text = "127.0.0.1"
	address_input.add_theme_font_override("font", ui_font)
	address_input.add_theme_font_size_override("font_size", 20)
	add_child(address_input)
	_sync_control_positions()
	music_player = AudioStreamPlayer.new()
	var music_stream: AudioStreamWAV = load("res://assets/audio/music_loop.wav") as AudioStreamWAV
	music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	music_stream.loop_end = music_stream.mix_rate * 8
	music_player.stream = music_stream
	_load_audio_settings()
	music_player.volume_db = _volume_db("music", 0.0)
	add_child(music_player)
	ambience_player = AudioStreamPlayer.new()
	var ambient_stream: AudioStreamWAV = load("res://assets/audio/field_ambience.wav") as AudioStreamWAV
	ambient_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	ambient_stream.loop_end = ambient_stream.mix_rate * 8
	ambience_player.stream = ambient_stream
	ambience_player.volume_db = _volume_db("environment", 0.0)
	add_child(ambience_player)
	set_process(true)
	set_process_input(true)
	for sound_name in ["shoot", "jump", "jetpack", "explosion", "reload"]:
		var player_node := AudioStreamPlayer.new()
		player_node.stream = load("res://assets/audio/%s.wav" % sound_name)
		player_node.volume_db = -7.0 if sound_name != "jetpack" else -13.0
		add_child(player_node)
		sfx_players[sound_name] = player_node
	if audio_output_available: music_player.play()

func _view_size() -> Vector2:
	return get_viewport().get_visible_rect().size

func _view_origin() -> Vector2:
	# The 1280x720 design area stays centered while the world fills the rest.
	var view: Vector2 = _view_size()
	return Vector2(maxf(0.0,(view.x-W)*0.5), maxf(0.0,(view.y-H)*0.5))

func _ui_point(point: Vector2) -> Vector2:
	return point - _view_origin()

func _aim_point(point: Vector2) -> Vector2:
	return Vector2(point.x, point.y - _view_origin().y)

func _sync_control_positions() -> void:
	var origin: Vector2 = _view_origin()
	if username_input != null: username_input.position = Vector2(445,262) + origin
	if address_input != null: address_input.position = Vector2(445,350) + origin

func _on_viewport_size_changed() -> void:
	_sync_control_positions()
	queue_redraw()

func _configure_display() -> void:
	if DisplayServer.get_name() == "headless": return
	if OS.has_feature("mobile"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE)
	else:
		DisplayServer.window_set_min_size(Vector2i(960,540))

func _toggle_fullscreen() -> void:
	if DisplayServer.get_name() == "headless": return
	var mode: int = DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _update_backdrop_colors() -> void:
	var data: Dictionary = LEVELS[level_index]
	backdrop_sky = data["sky"]
	backdrop_ground = data["ground"]
	if backdrop == null: return
	var image: Image = backdrop.get_image()
	if image == null or image.is_empty(): return
	backdrop_sky = image.get_pixel(image.get_width()/2,0)

func _camera_view_width() -> float:
	return maxf(W, _view_size().x)

func _camera_target_for(focus_x: float) -> float:
	var view_width: float = _camera_view_width()
	return clampf(focus_x - view_width * 0.38, 0.0, maxf(0.0, WORLD_WIDTH - view_width))

func _exit_tree() -> void:
	# Stop streamed playback before scene shutdown so the audio server can release
	# the looped WAV playback resources cleanly (notably in headless QA runs).
	if music_player != null and music_player.playing:
		music_player.stop()
	if music_player != null:
		music_player.stream = null
	if ambience_player != null and ambience_player.playing:
		ambience_player.stop()
	if ambience_player != null:
		ambience_player.stream = null
	for player_node in sfx_players.values():
		if is_instance_valid(player_node) and player_node.playing:
			player_node.stop()
		if is_instance_valid(player_node):
			player_node.stream = null

func _process(delta: float) -> void:
	_update_overlay_visibility()
	if screen == "victory": victory_elapsed += delta
	if screen == "playing": level_transition_alpha = maxf(0.0,level_transition_alpha-delta*1.8)
	if net_active:
		if net_host:
			if screen == "playing":
				_update_game(delta)
				_update_remote_players(delta)
				ambience_player.volume_db = _volume_db("environment", -13.0)
				if audio_output_available and not ambience_player.playing: ambience_player.play()
			else:
				if ambience_player.playing: ambience_player.stop()
			net_snapshot_timer += delta
			if net_snapshot_timer >= 0.05:
				net_snapshot_timer = 0.0
				if multiplayer.has_multiplayer_peer(): _rpc_receive_snapshot.rpc(_make_network_snapshot())
		else:
			if screen == "playing":
				_send_network_input(delta)
				ambience_player.volume_db = _volume_db("environment", -13.0)
				if audio_output_available and not ambience_player.playing: ambience_player.play()
			elif ambience_player.playing:
				ambience_player.stop()
	else:
		if screen == "playing": _update_game(delta)
		if screen == "playing":
			ambience_player.volume_db = _volume_db("environment", -13.0)
			if audio_output_available and not ambience_player.playing: ambience_player.play()
		elif ambience_player.playing:
			ambience_player.stop()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		_toggle_fullscreen()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if screen == "playing":
			match event.keycode:
				KEY_ESCAPE:
					local_paused = net_active and not net_host
					screen = "pause"
					if local_paused and multiplayer.has_multiplayer_peer():
						server_submit_input.rpc_id(1,{"move":0.0,"jet":false,"jump":false,"fire":false,"reload":false,"weapon":weapon,"aim":Vector2(player.facing,0)})
				KEY_1: weapon = 0
				KEY_2: weapon = 1
				KEY_3: weapon = 2
				KEY_4: weapon = 3
				KEY_5: weapon = 4
				KEY_R:
					if net_active and not net_host: _send_network_input_edge_reload()
					else: _reload()
				KEY_SPACE:
					network_jump_pressed = true
					if (not net_active or net_host) and player.grounded:
						player.vel.y = -450
						_play_sfx("jump")
		elif event.keycode == KEY_ESCAPE and screen == "pause" and (not net_active or net_host or local_paused):
			if net_active and not net_host and not local_paused:
				net_status = "The host controls shared pause."
			else:
				local_paused = false
				screen = "playing"
	if event is InputEventMouseButton and event.pressed:
		var mouse_ui: Vector2 = _ui_point(event.position)
		last_mouse = _aim_point(event.position)
		if screen == "playing" and event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_ui.x > W-92 and mouse_ui.y < 82:
				local_paused = net_active and not net_host
				screen = "pause"
			elif mouse_ui.y > H-64 and mouse_ui.x >= 610 and mouse_ui.x < 1110:
				weapon = clampi(int((mouse_ui.x-610.0)/100.0),0,WEAPON_NAMES.size()-1)
			elif not net_active or net_host: _shoot(false)
		elif screen == "playing" and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			weapon = posmod(weapon + 1, WEAPON_NAMES.size())
		elif screen == "playing" and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			weapon = posmod(weapon - 1, WEAPON_NAMES.size())
		elif screen != "playing":
			_handle_click(mouse_ui)
	if event is InputEventScreenTouch:
		if screen == "playing":
			var touch_ui: Vector2 = _ui_point(event.position)
			if event.pressed:
				if touch_ui.x > W-92.0 and touch_ui.y < 82.0:
					local_paused = net_active and not net_host
					screen = "pause"
				elif _touch_button_at(touch_ui) == "weapon":
					weapon = posmod(weapon+1,WEAPON_NAMES.size())
				elif _touch_button_at(touch_ui) == "reload":
					if net_active and not net_host: _send_network_input_edge_reload()
					else: _reload()
				elif touch_ui.x < 300.0 and touch_ui.y > H-245.0:
					movement_touch_id = event.index
					pending_touch[event.index] = touch_ui
				else:
					if _touch_button_at(touch_ui) == "jump":
						touch_jump_pressed = true
						network_jump_pressed = true
					if _touch_button_at(touch_ui) in ["fire","jump","jet"]:
						pending_touch[event.index] = touch_ui
					else:
						# Tap a target to aim, then hold FIRE with another finger.
						last_mouse = _aim_point(event.position)
			else:
				pending_touch.erase(event.index)
				if movement_touch_id == event.index: movement_touch_id = -1
			_update_touch_controls()
		elif event.pressed:
			_handle_click(_ui_point(event.position))
	if event is InputEventScreenDrag and screen == "playing":
		if int(event.index) == movement_touch_id:
			pending_touch[event.index] = _ui_point(event.position)
			_update_touch_controls()
		else:
			last_mouse = _aim_point(event.position)
	if event is InputEventMouseMotion:
		last_mouse = _aim_point(event.position)
		if screen == "settings" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _handle_click(_ui_point(event.position))

func _play_sfx(sound_name: String) -> void:
	if not audio_output_available: return
	var player_node: AudioStreamPlayer = sfx_players.get(sound_name)
	if player_node:
		var category: String = "explosions" if sound_name == "explosion" else ("environment" if sound_name in ["jump", "jetpack"] else "shooting")
		player_node.volume_db = _volume_db(category, -7.0 if sound_name != "jetpack" else -13.0)
		player_node.stop()
		player_node.play()

func _volume_db(category: String, fallback_db: float) -> float:
	if audio_muted: return -80.0
	var level: float = float(audio_levels.get(category, 0.65))
	if level <= 0.001: return -80.0
	return linear_to_db(level) + fallback_db

func _load_audio_settings() -> void:
	var config := ConfigFile.new()
	if config.load("user://battlerush_settings.cfg") != OK: return
	for category in ["music", "shooting", "explosions", "environment"]:
		audio_levels[category] = clampf(float(config.get_value("audio",category,audio_levels[category])),0.0,1.0)
	audio_muted = bool(config.get_value("audio","muted",false))

func _save_audio_settings() -> void:
	var config := ConfigFile.new()
	for category in ["music", "shooting", "explosions", "environment"]:
		config.set_value("audio",category,audio_levels[category])
	config.set_value("audio","muted",audio_muted)
	config.save("user://battlerush_settings.cfg")
	music_player.volume_db = _volume_db("music",0.0)
	ambience_player.volume_db = _volume_db("environment",0.0)

func _update_overlay_visibility() -> void:
	if username_input != null:
		username_input.visible = screen == "lobby"
		address_input.visible = screen == "lobby"

func _update_touch_controls() -> void:
	touch_move_vector = Vector2.ZERO
	touch_move = 0.0
	touch_jump = false
	touch_jet = false
	touch_fire = false
	for touch_id in pending_touch.keys():
		var touch_pos: Vector2 = pending_touch[touch_id]
		var point: Vector2 = touch_pos
		if int(touch_id) == movement_touch_id:
			var stick_center: Vector2 = _touch_layout()["stick"]
			touch_move_vector = (point - stick_center).limit_length(66.0) / 66.0
			touch_move = touch_move_vector.x
		elif _touch_button_at(point) == "fire": touch_fire = true
		elif _touch_button_at(point) == "jump": touch_jump = true
		elif _touch_button_at(point) == "jet": touch_jet = true

func _touch_layout() -> Dictionary:
	return {
		"stick":Vector2(130.0,H-118.0),
		"weapon":Vector2(690.0,H-88.0),
		"reload":Vector2(800.0,H-88.0),
		"fire":Vector2(W-225.0,H-112.0),
		"jump":Vector2(W-105.0,H-91.0),
		"jet":Vector2(W-105.0,H-218.0)
	}

func _touch_button_at(point: Vector2) -> String:
	var layout: Dictionary = _touch_layout()
	for button_name in ["weapon","reload","fire","jump","jet"]:
		var radius: float = 70.0 if button_name == "fire" else 48.0
		if point.distance_to(layout[button_name]) <= radius:
			return button_name
	return ""

func _host_create_room() -> void:
	var peer := ENetMultiplayerPeer.new()
	var result: Error = peer.create_server(room_port, 7)
	if result != OK:
		net_status = "Could not open UDP port %d (%s)." % [room_port, error_string(result)]
		return
	_leave_network(false)
	multiplayer.multiplayer_peer = peer
	net_host = true
	net_active = true
	network_player_name = _callsign()
	room_players = {str(multiplayer.get_unique_id()):network_player_name}
	remote_players.clear()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	net_status = "Room open on UDP %d. Share your public IP with players." % room_port
	screen = "lobby"
	_broadcast_room_roster()

func _client_join_room() -> void:
	var address: String = address_input.text.strip_edges()
	if address.is_empty():
		net_status = "Enter the host's public or LAN IP address first."
		return
	_leave_network(false)
	var peer := ENetMultiplayerPeer.new()
	var result: Error = peer.create_client(address, room_port)
	if result != OK:
		net_status = "Could not start connection (%s)." % error_string(result)
		screen = "lobby"
		return
	multiplayer.multiplayer_peer = peer
	net_host = false
	net_active = true
	network_player_name = _callsign()
	net_status = "Connecting to %s:%d..." % [address, room_port]
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	screen = "connecting"

func _callsign() -> String:
	var value: String = username_input.text.strip_edges()
	if value == "Player 1": return "Player 1" if net_host else "Player 2"
	if value.is_empty(): return "Ranger 1" if net_host else "Ranger 2"
	return value.substr(0,18)

func _leave_network(show_menu: bool = true) -> void:
	if multiplayer.peer_connected.is_connected(_on_peer_connected): multiplayer.peer_connected.disconnect(_on_peer_connected)
	if multiplayer.peer_disconnected.is_connected(_on_peer_disconnected): multiplayer.peer_disconnected.disconnect(_on_peer_disconnected)
	if multiplayer.connected_to_server.is_connected(_on_connected_to_server): multiplayer.connected_to_server.disconnect(_on_connected_to_server)
	if multiplayer.connection_failed.is_connected(_on_connection_failed): multiplayer.connection_failed.disconnect(_on_connection_failed)
	if multiplayer.server_disconnected.is_connected(_on_server_disconnected): multiplayer.server_disconnected.disconnect(_on_server_disconnected)
	if multiplayer.has_multiplayer_peer():
		if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
			multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	net_active = false
	net_host = false
	remote_players.clear()
	room_players.clear()
	if show_menu: screen = "menu"

func _on_peer_connected(id: int) -> void:
	if not net_host: return
	var key: String = str(id)
	remote_players[key] = _new_remote_player(id)
	room_players[key] = "Joining..."
	_broadcast_room_roster()

func _on_peer_disconnected(id: int) -> void:
	var key: String = str(id)
	remote_players.erase(key)
	room_players.erase(key)
	if net_host: _broadcast_room_roster()

func _on_connected_to_server() -> void:
	net_status = "Connected. Joining the room..."
	server_register_name.rpc_id(1, network_player_name)
	if screen == "connecting": screen = "lobby"

func _on_connection_failed() -> void:
	net_status = "Connection failed. Check the IP and UDP port %d." % room_port
	_leave_network(false)
	screen = "lobby"

func _on_server_disconnected() -> void:
	net_status = "The host disconnected."
	_leave_network(false)
	screen = "lobby"

func _new_remote_player(id: int) -> Dictionary:
	return {"pos":Vector2(150.0 + (id % 5) * 38.0,535.0), "vel":Vector2.ZERO, "health":100.0, "fuel":100.0, "grounded":false, "facing":1.0, "invuln":0.0, "name":"Ranger", "ammo":[12,30,6,5,60], "reserve":[0,90,24,20,180], "weapon":0, "input":{}, "fire_timer":0.0, "reload_timer":0.0, "muzzle":0.0, "dead":false}

func _on_multiplayer_lobby_started() -> void:
	if not net_host: return
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

@rpc("any_peer", "call_remote", "reliable")
func server_register_name(callsign: String) -> void:
	if not net_host: return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender <= 1 or sender > 2147483647: return
	var safe_name: String = callsign.strip_edges().substr(0, 18)
	if safe_name.is_empty(): safe_name = "Ranger"
	var key: String = str(sender)
	safe_name = _make_callsign_unique(safe_name,key)
	if not remote_players.has(key): remote_players[key] = _new_remote_player(sender)
	remote_players[key].name = safe_name
	room_players[key] = safe_name
	_broadcast_room_roster()
	_rpc_room_roster.rpc_id(sender, room_players.duplicate(true), net_status, match_mode, selected_level)

func _make_callsign_unique(candidate: String, ignore_key: String) -> String:
	var base_name: String = candidate.strip_edges().substr(0,18)
	var suffix_base: String = base_name
	if base_name.begins_with("Player "): suffix_base = "Player"
	elif base_name.begins_with("Ranger "): suffix_base = "Ranger"
	var suffix_index: int = 2
	while true:
		var duplicate_name: bool = false
		for key in room_players.keys():
			if str(key) != ignore_key and str(room_players[key]).to_lower() == base_name.to_lower():
				duplicate_name = true
				break
		if not duplicate_name: return base_name
		var suffix: String = " %d" % suffix_index
		base_name = suffix_base.substr(0,mini(suffix_base.length(),18-suffix.length()))+suffix
		suffix_index += 1
		if suffix_index > 99: return base_name
	return base_name

func _broadcast_room_roster() -> void:
	if not net_host: return
	_rpc_room_roster.rpc(room_players.duplicate(true), net_status, match_mode, selected_level)

@rpc("authority", "call_remote", "reliable")
func _rpc_room_roster(roster: Dictionary, status_text: String, host_mode: String, host_level: int) -> void:
	room_players = roster.duplicate(true)
	var local_peer_key: String = str(multiplayer.get_unique_id())
	if room_players.has(local_peer_key): network_player_name = str(room_players[local_peer_key])
	net_status = status_text
	match_mode = host_mode
	selected_level = clampi(host_level,0,LEVELS.size()-1)
	if screen == "connecting": screen = "lobby"

func _host_start_match() -> void:
	if not net_host: return
	if match_mode == "battle_royale":
		if room_players.size() < 2:
			net_status = "Battle Royale needs at least 2 connected players."
			return
		_start_battle_royale_host()
		return
	_start_level(selected_level)
	for key in remote_players.keys():
		remote_players[key] = _new_remote_player(int(key))
		remote_players[key].name = room_players.get(key, "Ranger")
	var host_spawn: Vector2 = Vector2(150.0,_ground_surface_y(150.0)-20.0)
	player.pos = host_spawn
	for spawn_index in remote_players.keys().size():
		var spawn_key: String = str(remote_players.keys()[spawn_index])
		var remote_spawn_x: float = 280.0 + float(spawn_index)*150.0
		remote_players[spawn_key].pos = Vector2(remote_spawn_x,_ground_surface_y(remote_spawn_x)-20.0)
	_rpc_start_match.rpc(selected_level, false)
	net_status = "Campaign co-op in progress"

func _start_battle_royale_host() -> void:
	_start_level(1)
	match_mode = "battle_royale"
	_configure_battle_royale_arena()
	var spawn_points: Array[Vector2] = [Vector2(230,605),Vector2(800,605),Vector2(1370,605),Vector2(1940,605),Vector2(2660,605),Vector2(3230,605),Vector2(3800,605),Vector2(4370,605)]
	player.pos = Vector2(spawn_points[0].x,_ground_surface_y(spawn_points[0].x)-20.0)
	var peer_keys: Array = remote_players.keys()
	peer_keys.sort()
	for i in peer_keys.size():
		var key: String = str(peer_keys[i])
		remote_players[key] = _new_remote_player(int(key))
		remote_players[key].name = room_players.get(key, "Ranger")
		var remote_spawn: Vector2 = spawn_points[mini(i + 1, spawn_points.size() - 1)]
		remote_players[key].pos = Vector2(remote_spawn.x,_ground_surface_y(remote_spawn.x)-20.0)
	_rpc_start_match.rpc(1, true)
	net_status = "Private Battle Royale in progress • 8-player room"

func _configure_battle_royale_arena() -> void:
	match_mode = "battle_royale"
	enemies.clear()
	level_enemy_total = 0
	kills = 0
	score = 0
	extraction_open = false
	battle_royale_elapsed = 0.0
	battle_royale_zone_center = Vector2(WORLD_WIDTH * 0.5, 390.0)
	battle_royale_zone_radius = 2300.0
	battle_royale_zone_tick = 0.5
	battle_royale_winner_id = 0
	battle_royale_result_saved = false
	bullets.clear()
	pickups.clear()
	for i in 14:
		var pickup_x: float = 320.0 + float(i) * 300.0
		pickups.append({"pos":Vector2(pickup_x,_ground_surface_y(pickup_x)-13.0),"kind":1 + (i % 4)})

@rpc("authority", "call_remote", "reliable")
func _rpc_start_match(index: int, is_battle_royale: bool = false) -> void:
	_start_level(index)
	match_mode = "battle_royale" if is_battle_royale else "campaign"
	if is_battle_royale:
		_configure_battle_royale_arena()
		var spawn_points: Array[Vector2] = [Vector2(230,605),Vector2(800,605),Vector2(1370,605),Vector2(1940,605),Vector2(2660,605),Vector2(3230,605),Vector2(3800,605),Vector2(4370,605)]
		var local_spawn: Vector2 = spawn_points[posmod(multiplayer.get_unique_id(),spawn_points.size())]
		player.pos = Vector2(local_spawn.x,_ground_surface_y(local_spawn.x)-20.0)
		camera_x = _camera_target_for(player.pos.x)

func _send_network_input(delta: float) -> void:
	if not multiplayer.has_multiplayer_peer() or multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED: return
	net_input_timer -= delta
	if net_input_timer > 0.0: return
	net_input_timer = 0.05
	var move_x: float = 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): move_x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): move_x += 1.0
	move_x += touch_move
	var aim: Vector2 = last_mouse + Vector2(camera_x,0.0) - player.pos + Vector2(0,13)
	if aim.length() < 3.0: aim = Vector2(player.facing,0)
	var input_packet := {"move":clampf(move_x,-1.0,1.0), "jet":Input.is_key_pressed(KEY_SHIFT) or touch_jet, "jump":network_jump_pressed, "fire":Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_J) or Input.is_key_pressed(KEY_K) or touch_fire, "reload":network_reload_pressed, "weapon":weapon, "aim":aim.normalized()}
	server_submit_input.rpc_id(1,input_packet)
	network_jump_pressed = false
	touch_jump_pressed = false
	network_reload_pressed = false

@rpc("any_peer", "call_remote", "unreliable_ordered")
func server_submit_input(input_packet: Dictionary) -> void:
	if not net_host or screen != "playing": return
	var sender: int = multiplayer.get_remote_sender_id()
	var key: String = str(sender)
	if sender <= 1 or not remote_players.has(key): return
	var state: Dictionary = remote_players[key]
	var received_aim: Variant = input_packet.get("aim",Vector2.RIGHT)
	var validated_aim: Vector2 = received_aim if received_aim is Vector2 else Vector2.RIGHT
	var safe_packet: Dictionary = {
		"move":clampf(float(input_packet.get("move",0.0)),-1.0,1.0),
		"jet":bool(input_packet.get("jet",false)),
		"jump":bool(input_packet.get("jump",false)),
		"fire":bool(input_packet.get("fire",false)),
		"reload":bool(input_packet.get("reload",false)),
		"weapon":clampi(int(input_packet.get("weapon",0)),0,WEAPON_NAMES.size()-1),
		"aim":validated_aim.normalized()
	}
	state.input = safe_packet
	state.weapon = safe_packet.weapon
	remote_players[key] = state

func _update_remote_players(delta: float) -> void:
	for key in remote_players.keys():
		var state: Dictionary = remote_players[key]
		if state.health <= 0.0: continue
		var packet: Dictionary = state.get("input", {})
		state.invuln = maxf(0.0,float(state.invuln)-delta)
		state.muzzle = maxf(0.0,float(state.muzzle)-delta)
		state.fire_timer = maxf(0.0,float(state.fire_timer)-delta)
		var was_reloading: bool = state.reload_timer > 0.0
		state.reload_timer = maxf(0.0,float(state.reload_timer)-delta)
		if was_reloading and state.reload_timer == 0.0:
			var loaded_weapon: int = int(state.weapon)
			var loaded_ammo: Array = state.ammo
			var loaded_reserve: Array = state.reserve
			var loaded_count: int = mini(MAGAZINES[loaded_weapon]-loaded_ammo[loaded_weapon],loaded_reserve[loaded_weapon])
			loaded_ammo[loaded_weapon] += loaded_count
			loaded_reserve[loaded_weapon] -= loaded_count
			state.ammo = loaded_ammo
			state.reserve = loaded_reserve
		if bool(packet.get("jump",false)) and state.grounded:
			state.vel.y = -450.0
			state.grounded = false
			_play_sfx("jump")
		var move_x: float = float(packet.get("move",0.0))
		if move_x != 0.0: state.facing = signf(move_x)
		state.vel.x = move_x * 260.0
		var remote_jet: bool = bool(packet.get("jet",false)) and state.fuel > 0.0
		if remote_jet and not bool(state.get("was_jetting",false)): _play_sfx("jetpack")
		state.was_jetting = remote_jet
		if remote_jet:
			state.vel.y = move_toward(state.vel.y,-360.0,1350.0*delta)
			state.fuel = maxf(0.0,state.fuel-37.0*delta)
		else:
			state.vel.y += GRAVITY*delta
			state.fuel = minf(100.0,state.fuel+16.0*delta)
		var was_grounded: bool = bool(state.grounded)
		state.pos.x = clampf(state.pos.x + state.vel.x*delta,28.0,WORLD_WIDTH-28.0)
		var previous_y: float = state.pos.y
		state.pos.y += state.vel.y*delta
		state.grounded = false
		var landed_y: float = _find_landing_surface(state.pos.x,previous_y+20.0,state.pos.y+20.0,was_grounded,state.vel.y>=0.0)
		if not is_inf(landed_y):
			state.pos.y = landed_y-20.0
			state.vel.y = 0.0
			state.grounded = true
		if state.pos.y > 800.0: state.health = 0.0
		if bool(packet.get("reload",false)): _reload_remote_player(state)
		if bool(packet.get("fire",false)): _shoot_remote_player(state,int(key))
		remote_players[key] = state

func _reload_remote_player(state: Dictionary) -> void:
	var remote_weapon: int = int(state.weapon)
	var remote_ammo: Array = state.ammo
	var remote_reserve: Array = state.reserve
	if remote_weapon > 0 and state.reload_timer <= 0.0 and remote_ammo[remote_weapon] < MAGAZINES[remote_weapon] and remote_reserve[remote_weapon] > 0:
		state.reload_timer = [0.0,1.15,1.25,1.55,1.4][remote_weapon]
		_play_sfx("reload")

func _shoot_remote_player(state: Dictionary, shooter_id: int = -1) -> void:
	var remote_weapon: int = int(state.weapon)
	if state.fire_timer > 0.0 or state.reload_timer > 0.0: return
	var remote_ammo: Array = state.ammo
	var remote_reserve: Array = state.reserve
	if remote_ammo[remote_weapon] <= 0:
		_reload_remote_player(state)
		return
	if remote_weapon != 0: remote_ammo[remote_weapon] -= 1
	state.ammo = remote_ammo
	state.fire_timer = FIRE_DELAYS[remote_weapon]
	state.muzzle = 0.12
	var aim: Vector2 = state.input.get("aim",Vector2(state.facing,0)).normalized()
	var pellet_count: int = 7 if remote_weapon == 2 else 1
	for i in pellet_count:
		var spread: float = deg_to_rad(randf_range(-14.0,14.0)) if remote_weapon == 2 else (randf_range(-0.025,0.025) if remote_weapon != 3 else 0.0)
		var direction: Vector2 = aim.rotated(spread)
		bullets.append({"pos":state.pos+Vector2(0,-13)+direction*29,"vel":direction*PROJECTILE_SPEEDS[remote_weapon],"damage":WEAPON_DAMAGE[remote_weapon],"friendly":true,"life":[1.55,1.35,0.78,2.1,1.1][remote_weapon],"owner_id":shooter_id})
	_play_sfx("shoot")

func _make_network_snapshot() -> Dictionary:
	var players: Dictionary = {}
	var host_state: Dictionary = player.duplicate(true)
	host_state.name = network_player_name
	host_state.weapon = weapon
	host_state.ammo = ammo.duplicate()
	host_state.reserve = reserve_ammo.duplicate()
	host_state.reload_timer = reload_timer
	players[str(multiplayer.get_unique_id())] = host_state
	for key in remote_players.keys(): players[key] = (remote_players[key] as Dictionary).duplicate(true)
	var published_screen: String = "pause" if screen == "settings" else screen
	return {"screen":published_screen,"level":level_index,"camera":camera_x,"players":players,"enemies":enemies.duplicate(true),"bullets":bullets.duplicate(true),"pickups":pickups.duplicate(true),"kills":kills,"score":score,"enemy_total":level_enemy_total,"extraction":extraction_open,"room_players":room_players.duplicate(true),"match_mode":match_mode,"br_elapsed":battle_royale_elapsed,"br_zone_radius":battle_royale_zone_radius,"br_winner_id":battle_royale_winner_id,"level_elapsed":level_elapsed}

@rpc("authority", "call_remote", "unreliable_ordered")
func _rpc_receive_snapshot(snapshot: Dictionary) -> void:
	if net_host: return
	var old_local_health: float = float(player.get("health",100.0))
	var old_kills: int = kills
	var old_bullet_count: int = network_bullet_count
	match_mode = str(snapshot.get("match_mode",match_mode))
	battle_royale_elapsed = float(snapshot.get("br_elapsed",battle_royale_elapsed))
	battle_royale_zone_radius = float(snapshot.get("br_zone_radius",battle_royale_zone_radius))
	battle_royale_winner_id = int(snapshot.get("br_winner_id",battle_royale_winner_id))
	var new_level: int = int(snapshot.get("level",0))
	if new_level != level_index:
		_start_level(new_level)
		match_mode = str(snapshot.get("match_mode",match_mode))
	var player_states: Dictionary = snapshot.get("players",{})
	var my_id: String = str(multiplayer.get_unique_id())
	remote_players.clear()
	for key in player_states.keys():
		var state: Dictionary = player_states[key]
		if str(key) == my_id:
			var previous_input: Dictionary = player.get("input",{})
			var previous_reload_timer: float = float(player.get("reload_timer",0.0))
			player = state.duplicate(true)
			weapon = int(player.get("weapon",weapon))
			ammo = player.get("ammo",ammo)
			reserve_ammo = player.get("reserve",reserve_ammo)
			reload_timer = float(player.get("reload_timer",reload_timer))
			var current_input: Dictionary = player.get("input",{})
			if bool(current_input.get("jump",false)) and not bool(previous_input.get("jump",false)): _play_sfx("jump")
			if bool(current_input.get("jet",false)) and not bool(previous_input.get("jet",false)): _play_sfx("jetpack")
			if reload_timer > 0.0 and previous_reload_timer <= 0.0: _play_sfx("reload")
		else:
			remote_players[str(key)] = state.duplicate(true)
	enemies = snapshot.get("enemies",[])
	bullets = snapshot.get("bullets",[])
	network_bullet_count = bullets.size()
	pickups = snapshot.get("pickups",[])
	kills = int(snapshot.get("kills",kills))
	if kills > old_kills and screen == "playing": _play_sfx("explosion")
	score = int(snapshot.get("score",score))
	level_enemy_total = int(snapshot.get("enemy_total",level_enemy_total))
	level_elapsed = float(snapshot.get("level_elapsed",level_elapsed))
	extraction_open = bool(snapshot.get("extraction",extraction_open))
	room_players = snapshot.get("room_players",room_players)
	camera_x = _camera_target_for(_spectator_focus_x())
	if screen != "settings" and not local_paused:
		var host_screen: String = str(snapshot.get("screen",screen))
		if match_mode == "battle_royale" and host_screen in ["victory", "gameover"]:
			screen = "victory" if battle_royale_winner_id == multiplayer.get_unique_id() else "gameover"
			_apply_battle_royale_rating(battle_royale_winner_id == multiplayer.get_unique_id())
		else:
			screen = host_screen
	if bullets.size() > old_bullet_count and screen == "playing": _play_sfx("shoot")
	if player.health < old_local_health and player.health > 0.0: _play_sfx("explosion")

func _send_network_input_edge_reload() -> void:
	network_reload_pressed = true

func _damage_remote_player(peer_key: String, amount: float) -> void:
	if not remote_players.has(peer_key): return
	var state: Dictionary = remote_players[peer_key]
	if state.health <= 0.0 or state.invuln > 0.0: return
	state.health = maxf(0.0,float(state.health)-amount)
	state.invuln = 0.55
	remote_players[peer_key] = state
	_spawn_explosion(state.pos+Vector2(0,-12),Color("ff725e"))
	if screen_shake_enabled: shake = 5.0

func _start_level(index: int) -> void:
	match_mode = "campaign"
	level_index = clampi(index, 0, LEVELS.size() - 1)
	backdrop = load(MISSION_BACKDROPS[level_index]) as Texture2D
	_update_backdrop_colors()
	camera_x = 0.0
	extraction_open = false
	selected_level = level_index
	level_elapsed = 0.0
	victory_elapsed = 0.0
	level_transition_alpha = 0.9
	player = {"pos":Vector2(120, 535), "vel":Vector2.ZERO, "health":100.0, "fuel":100.0, "grounded":false, "facing":1.0, "invuln":0.0}
	ammo = [12, 30, 6, 5, 60]
	reserve_ammo = [0, 90, 24, 20, 180]
	reload_timer = 0.0
	reloading_weapon = -1
	weapon = 0
	kills = 0
	score = 0
	bullets.clear()
	effects.clear()
	pickups.clear()
	enemies.clear()
	_build_level()
	player.pos = Vector2(player.pos.x,_ground_surface_y(player.pos.x)-20.0)
	screen = "playing"

func _build_level() -> void:
	platforms = [Rect2(0.0, 650.0, WORLD_WIDTH, 70.0)]
	platform_surfaces.clear()
	platform_surfaces.append(_generate_ground_surface())
	# Each mission is a multi-screen route with different platform rhythms.
	var layouts: Array = [
		[Rect2(250,535,180,22), Rect2(540,465,190,22), Rect2(850,545,175,22), Rect2(1130,440,180,22), Rect2(1460,520,220,22), Rect2(1770,455,170,22), Rect2(2050,535,210,22), Rect2(2390,420,190,22), Rect2(2700,510,220,22), Rect2(3040,455,180,22), Rect2(3330,530,220,22), Rect2(3670,410,190,22), Rect2(3970,500,220,22)],
		[Rect2(210,535,190,22), Rect2(510,450,180,22), Rect2(800,515,210,22), Rect2(1120,400,185,22), Rect2(1440,500,210,22), Rect2(1760,420,190,22), Rect2(2070,525,220,22), Rect2(2390,385,190,22), Rect2(2700,495,230,22), Rect2(3050,410,180,22), Rect2(3340,520,220,22), Rect2(3680,380,200,22), Rect2(4010,485,210,22)],
		[Rect2(230,525,210,22), Rect2(550,435,180,22), Rect2(850,515,220,22), Rect2(1190,380,190,22), Rect2(1500,490,230,22), Rect2(1850,415,190,22), Rect2(2160,520,220,22), Rect2(2500,360,205,22), Rect2(2830,485,240,22), Rect2(3190,400,190,22), Rect2(3500,515,230,22), Rect2(3850,365,210,22), Rect2(4140,480,190,22)],
		[Rect2(240,520,200,22), Rect2(550,420,190,22), Rect2(850,510,220,22), Rect2(1180,370,210,22), Rect2(1510,480,220,22), Rect2(1840,410,200,22), Rect2(2160,505,230,22), Rect2(2500,355,205,22), Rect2(2830,470,240,22), Rect2(3190,390,200,22), Rect2(3510,500,220,22), Rect2(3850,350,220,22), Rect2(4160,465,210,22)],
		[Rect2(220,520,210,22), Rect2(540,430,200,22), Rect2(860,500,210,22), Rect2(1190,365,200,22), Rect2(1510,480,230,22), Rect2(1850,405,200,22), Rect2(2170,510,220,22), Rect2(2500,350,210,22), Rect2(2840,470,220,22), Rect2(3180,390,210,22), Rect2(3510,500,220,22), Rect2(3850,355,220,22), Rect2(4160,470,210,22)],
		[Rect2(190,520,240,22), Rect2(500,440,210,22), Rect2(810,510,220,22), Rect2(1110,385,210,22), Rect2(1430,475,240,22), Rect2(1750,360,220,22), Rect2(2070,490,225,22), Rect2(2380,335,225,22), Rect2(2700,450,230,22), Rect2(3020,320,220,22), Rect2(3350,430,240,22), Rect2(3680,300,220,22), Rect2(4010,420,240,22)],
		[Rect2(220,520,210,22), Rect2(510,455,220,22), Rect2(820,510,230,22), Rect2(1140,390,220,22), Rect2(1460,480,240,22), Rect2(1790,350,220,22), Rect2(2110,470,230,22), Rect2(2440,330,230,22), Rect2(2760,460,240,22), Rect2(3090,350,220,22), Rect2(3410,485,240,22), Rect2(3740,365,230,22), Rect2(4070,445,230,22)],
		[Rect2(210,525,230,22), Rect2(520,450,220,22), Rect2(840,500,230,22), Rect2(1170,385,220,22), Rect2(1490,480,240,22), Rect2(1820,355,230,22), Rect2(2150,470,240,22), Rect2(2480,330,230,22), Rect2(2810,455,240,22), Rect2(3140,345,220,22), Rect2(3470,480,230,22), Rect2(3800,350,240,22), Rect2(4120,430,220,22)],
		[Rect2(190,515,225,22), Rect2(495,430,230,22), Rect2(810,495,240,22), Rect2(1135,365,225,22), Rect2(1460,460,235,22), Rect2(1785,335,230,22), Rect2(2110,455,240,22), Rect2(2440,320,230,22), Rect2(2765,440,230,22), Rect2(3090,330,240,22), Rect2(3420,465,230,22), Rect2(3750,335,230,22), Rect2(4070,420,230,22)],
		[Rect2(210,520,220,22), Rect2(510,430,220,22), Rect2(820,495,230,22), Rect2(1140,360,230,22), Rect2(1470,460,240,22), Rect2(1800,335,220,22), Rect2(2120,450,230,22), Rect2(2450,315,230,22), Rect2(2780,440,240,22), Rect2(3110,330,220,22), Rect2(3430,460,240,22), Rect2(3760,330,230,22), Rect2(4080,415,230,22)]
	]
	platforms.append_array(layouts[level_index])
	for surface_index in range(1,platforms.size()):
		platform_surfaces.append(_generate_platform_surface(platforms[surface_index],surface_index))
	if level_index in [4,9]:
		var summit_y: float = 320.0 if level_index == 4 else 285.0
		var summit_ledge: Rect2 = Rect2(WORLD_WIDTH-390.0,summit_y,250.0,22.0)
		platforms.append(summit_ledge)
		platform_surfaces.append(_generate_platform_surface(summit_ledge,platforms.size()-1))
		extraction_rect = Rect2(WORLD_WIDTH-185.0,summit_y-105.0,120.0,105.0)
	else:
		extraction_rect = Rect2(WORLD_WIDTH - 175.0, 545.0, 115.0, 105.0)
	var solo_count: int = LEVELS[level_index].enemy_count
	var count: int = solo_count * 2 if net_active and match_mode == "campaign" else solo_count
	var boss_count: int = 0 if level_index not in [4,9] else (2 if net_active and match_mode == "campaign" else 1)
	level_enemy_total = count + boss_count
	for i in count:
		var x: float = 500.0 + (float(i) + 0.5) * ((WORLD_WIDTH - 1000.0) / float(maxi(count, 1)))
		var y: float = _ground_surface_y(x) - 18.0
		for platform in platforms:
			if platform.position.y < 640.0 and platform.position.x < x and x < platform.end.x and platform.position.y < y and platform.position.y > y - 150.0: y = platform.position.y - 36.0
		var advanced: bool = level_index > 0 and i % 3 == 2
		var enemy_health: float = (50.0 + level_index * 8.0) if not advanced else (80.0 + level_index * 10.0)
		enemies.append({"pos":Vector2(x,y), "vel":Vector2.ZERO, "health":enemy_health, "max_health":enemy_health, "advanced":advanced, "boss":false, "variant":i % ENEMY_UNIFORMS.size(), "flash":0.0, "muzzle":0.0, "dir":-1.0, "fire":0.6 + randf(), "patrol":x, "grounded":false, "jump_timer":randf_range(0.15,0.75), "dead":false})
	for boss_index in boss_count:
		var boss_x: float = WORLD_WIDTH - 390.0 - float(boss_index)*240.0
		var boss_y: float = (320.0 if level_index == 4 else 285.0)-18.0 if level_index in [4,9] and boss_index == 0 else _ground_surface_y(boss_x)-18.0
		var boss_pos := Vector2(boss_x,boss_y)
		var commander_health: float = 420.0 if boss_count == 1 else 210.0
		enemies.append({"pos":boss_pos, "vel":Vector2.ZERO, "health":commander_health, "max_health":commander_health, "advanced":true, "boss":true, "variant":1+boss_index, "flash":0.0, "muzzle":0.0, "dir":-1.0, "fire":0.8, "patrol":boss_pos.x, "grounded":false, "jump_timer":0.8, "dead":false})
	for i in 12:
		var pickup_x: float = 420.0 + i * 520.0
		pickups.append({"pos":Vector2(pickup_x, _ground_surface_y(pickup_x)-13.0), "kind":(i % 5)})

func _generate_ground_surface() -> PackedVector2Array:
	var heights: Array[float]
	match level_index:
		0: heights = [622,618,604,580,548,522,535,566,600,616,606,576,542,515,530,568,604,620,594,560,532,548,588,615]
		1: heights = [616,610,590,604,625,600,566,528,550,590,620,610,574,540,562,600,625,604,570,532,550,592,620,612]
		2: heights = [624,616,602,578,594,568,544,580,610,620,596,572,586,550,532,565,604,620,590,560,574,610,622,608]
		3: heights = [620,614,600,575,590,564,538,574,606,616,592,568,582,546,528,560,600,616,586,556,570,606,620,608]
		4: heights = [626,618,602,574,590,556,520,548,586,614,624,594,560,524,542,580,614,626,596,556,532,560,600,622]
		5: heights = [630,624,610,586,552,520,540,578,612,626,606,570,532,510,536,576,610,628,604,562,526,548,590,620]
		6: heights = [620,608,586,550,562,600,624,602,570,536,520,556,594,618,596,560,530,548,586,616,624,594,558,610]
		7: heights = [626,614,588,560,574,610,628,602,566,540,558,594,618,622,590,552,530,564,606,624,594,554,536,604]
		8: heights = [624,610,584,552,520,548,590,616,598,560,530,552,594,622,604,568,532,510,548,592,620,600,566,612]
		_: heights = [630,620,596,562,530,510,542,584,616,628,602,566,524,508,540,580,612,630,604,560,520,544,586,622]
	var result := PackedVector2Array()
	var step_x: float = 46.0
	var sample_count: int = int(ceil(WORLD_WIDTH/step_x))
	for sample_index in range(sample_count+1):
		var world_x: float = minf(float(sample_index)*step_x,WORLD_WIDTH)
		var normalized: float = world_x/WORLD_WIDTH*float(heights.size()-1)
		var knot: int = mini(int(normalized),heights.size()-2)
		var blend: float = normalized-float(knot)
		var smooth_blend: float = blend*blend*(3.0-2.0*blend)
		var height: float = lerpf(heights[knot],heights[knot+1],smooth_blend)
		height += sin(world_x*0.013+float(level_index)*1.7)*3.4 + sin(world_x*0.031+float(knot)*2.8)*2.2 + sin(world_x*0.073+float(level_index)*3.1)*1.0
		result.append(Vector2(world_x,clampf(height,505.0,632.0)))
	return result

func _generate_platform_surface(platform: Rect2, seed_index: int) -> PackedVector2Array:
	var result := PackedVector2Array()
	# Give every ledge its own angular rock profile. Seeded variation stays
	# stable between frames so the drawn edge and landing surface agree.
	var rng := RandomNumberGenerator.new()
	rng.seed = int(seed_index + 1) * 7919 + int(level_index + 1) * 104729
	var steps: int = maxi(6,int(ceil(platform.size.x/24.0)))
	for i in range(steps+1):
		var x: float = platform.position.x+platform.size.x*float(i)/float(steps)
		var edge_variation: float = rng.randf_range(-3.2,3.2)
		if i == 0 or i == steps: edge_variation *= 0.45
		result.append(Vector2(x,platform.position.y+edge_variation))
	return result

func _surface_y_at(profile: PackedVector2Array, world_x: float) -> float:
	if profile.size() < 2: return INF
	for point_index in range(profile.size()-1):
		var start: Vector2 = profile[point_index]
		var finish: Vector2 = profile[point_index+1]
		if world_x < start.x or world_x > finish.x: continue
		var width: float = maxf(0.001,finish.x-start.x)
		return lerpf(start.y,finish.y,(world_x-start.x)/width)
	return INF

func _ground_surface_y(world_x: float) -> float:
	if platform_surfaces.is_empty(): return 630.0
	return _surface_y_at(platform_surfaces[0],clampf(world_x,0.0,WORLD_WIDTH))

func _find_landing_surface(world_x: float, previous_feet: float, next_feet: float, was_grounded: bool, falling: bool) -> float:
	var best_y: float = INF
	var best_distance: float = INF
	for profile in platform_surfaces:
		var surface_y: float = _surface_y_at(profile,world_x)
		if is_inf(surface_y): continue
		if was_grounded and falling:
			var distance: float = absf(surface_y-previous_feet)
			if distance <= 32.0 and distance < best_distance:
				best_y = surface_y
				best_distance = distance
		elif falling and previous_feet <= surface_y+2.0 and next_feet >= surface_y-2.0:
			if surface_y < best_y: best_y = surface_y
	return best_y

func _update_game(delta: float) -> void:
	level_elapsed += delta
	if screen == "victory": victory_elapsed += delta
	fire_timer = maxf(0, fire_timer - delta)
	var reloading_before_update: bool = reload_timer > 0.0
	reload_timer = maxf(0, reload_timer - delta)
	if reloading_before_update and reload_timer == 0 and reloading_weapon > 0:
		var needed: int = MAGAZINES[reloading_weapon] - ammo[reloading_weapon]
		var loaded: int = mini(needed, reserve_ammo[reloading_weapon])
		ammo[reloading_weapon] += loaded
		reserve_ammo[reloading_weapon] -= loaded
		reloading_weapon = -1
	message_timer = maxf(0, message_timer - delta)
	shake = maxf(0, shake - delta * 24)
	player.invuln = maxf(0, player.invuln - delta)
	# Read left/right keys once so default UI actions and WASD cannot double-count.
	var move: float = 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): move -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): move += 1.0
	move += touch_move
	move = clampf(move, -1.0, 1.0)
	if move != 0: player.facing = signf(move)
	player.vel.x = move * 260
	if touch_jump_pressed and player.grounded:
		player.vel.y = -450.0
		_play_sfx("jump")
	touch_jump_pressed = false
	var jetting: bool = (Input.is_key_pressed(KEY_SHIFT) or touch_jet) and player.fuel > 0.0
	if jetting and not was_jetting: _play_sfx("jetpack")
	was_jetting = jetting
	if jetting:
		player.vel.y = move_toward(player.vel.y, -360, 1350 * delta)
		player.fuel = maxf(0, player.fuel - 37 * delta)
		jet_fx += delta * 18
	else:
		player.vel.y += GRAVITY * delta
		player.fuel = minf(100, player.fuel + 16 * delta)
	var player_was_grounded: bool = bool(player.grounded)
	var player_previous_y: float = player.pos.y
	player.pos.x = clampf(player.pos.x + player.vel.x * delta, 28.0, WORLD_WIDTH - 28.0)
	player.pos.y += player.vel.y * delta
	player.grounded = false
	var player_landed_y: float = _find_landing_surface(player.pos.x,player_previous_y+20.0,player.pos.y+20.0,player_was_grounded,player.vel.y>=0.0)
	if not is_inf(player_landed_y):
		player.pos.y = player_landed_y - 20.0
		player.vel.y = 0.0
		player.grounded = true
	var camera_target: float = _camera_target_for(_spectator_focus_x())
	camera_x = lerpf(camera_x, camera_target, 1.0 - exp(-6.0 * delta))
	if player.pos.y > 800: _damage_player(100)
	if player.health > 0.0 and (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or touch_fire):
		_shoot(false)
	elif player.health > 0.0 and (Input.is_key_pressed(KEY_J) or Input.is_key_pressed(KEY_K)):
		_shoot(true)
	for b in bullets:
		b.pos += b.vel * delta
		b.life -= delta
		if b.friendly:
			if net_host and match_mode == "battle_royale":
				var shooter_id: int = int(b.get("owner_id", -1))
				if shooter_id != multiplayer.get_unique_id() and player.health > 0.0 and player.invuln <= 0.0 and b.pos.distance_to(player.pos + Vector2(0,-10)) < 24.0:
					_damage_player(float(b.damage))
					_spawn_hit_sparks(player.pos + Vector2(0,-12))
					b.life = 0
					if player.health <= 0.0: kills += 1
				else:
					for peer_key in remote_players.keys():
						var target_state: Dictionary = remote_players[peer_key]
						if int(peer_key) == shooter_id or target_state.health <= 0.0 or target_state.invuln > 0.0: continue
						if b.pos.distance_to(target_state.pos + Vector2(0,-10)) < 24.0:
							var previous_health: float = float(target_state.health)
							_damage_remote_player(peer_key,float(b.damage))
							_spawn_hit_sparks(target_state.pos + Vector2(0,-12))
							b.life = 0
							if previous_health > 0.0 and float(remote_players[peer_key].health) <= 0.0: kills += 1
							break
			else:
				for e in enemies:
					if e.dead: continue
					var hit_radius: float = 68.0 if bool(e.get("boss", false)) else 36.0
					if b.pos.distance_to(e.pos + Vector2(0,-12)) < hit_radius:
						e.health -= b.damage
						e.flash = 0.18
						_spawn_hit_sparks(e.pos + Vector2(0,-13))
						b.life = 0
						if e.health <= 0:
							e.dead = true
							_spawn_explosion(e.pos + Vector2(0,-10), Color("ffb44e"))
							_play_sfx("explosion")
							kills += 1
							score += 100 if not e.advanced else 150
							if randf() < 0.55: pickups.append({"pos":e.pos + Vector2(0,10), "kind":1})
						break
		else:
			var target_id: int = int(b.get("target_id",multiplayer.get_unique_id()))
			if target_id == multiplayer.get_unique_id() and b.pos.distance_to(player.pos + Vector2(0,-10)) < 21 and player.invuln <= 0:
				_damage_player(b.damage)
				_spawn_explosion(player.pos + Vector2(0,-12), Color("ff725e"))
				b.life = 0
			elif net_active and net_host and remote_players.has(str(target_id)):
				var remote_hit: Dictionary = remote_players[str(target_id)]
				if remote_hit.health > 0.0 and remote_hit.invuln <= 0.0 and b.pos.distance_to(remote_hit.pos+Vector2(0,-10)) < 24.0:
					_damage_remote_player(str(target_id),float(b.damage))
					b.life = 0
	bullets = bullets.filter(func(item): return item.life > 0 and item.pos.x > -30 and item.pos.x < WORLD_WIDTH + 30.0 and item.pos.y > -30 and item.pos.y < 750)
	for effect in effects:
		effect.life -= delta
		effect.pos += effect.vel * delta
		effect.vel.y += 210 * delta
	effects = effects.filter(func(effect): return effect.life > 0)
	for enemy in enemies:
		if enemy.dead: continue
		_update_enemy(enemy, delta)
	for item in pickups:
		var collected: bool = false
		if player.pos.distance_to(item.pos) < 34:
			if item.kind == 0:
				ammo[int(weapon)] = MAGAZINES[int(weapon)]
			else:
				var pickup_weapon: int = clampi(int(item.kind),0,MAGAZINES.size()-1)
				reserve_ammo[pickup_weapon] += MAGAZINES[pickup_weapon]
			collected = true
		if net_active and net_host and not collected:
			for peer_key in remote_players.keys():
				var pickup_player: Dictionary = remote_players[peer_key]
				if pickup_player.health > 0.0 and pickup_player.pos.distance_to(item.pos) < 34.0:
					var pickup_weapon: int = int(pickup_player.weapon) if int(item.kind) == 0 else clampi(int(item.kind),0,MAGAZINES.size()-1)
					var pickup_reserve: Array = pickup_player.reserve
					if int(item.kind) == 0: pickup_player.ammo[pickup_weapon] = MAGAZINES[pickup_weapon]
					else: pickup_reserve[pickup_weapon] += MAGAZINES[pickup_weapon]
					pickup_player.reserve = pickup_reserve
					remote_players[peer_key] = pickup_player
					collected = true
					break
		if collected: item.pos = Vector2(-1000,-1000)
	pickups = pickups.filter(func(item): return item.pos.x > -500)
	enemies = enemies.filter(func(e): return not e.dead)
	if net_host and match_mode == "battle_royale":
		_update_battle_royale(delta)
	else:
		var team_alive: bool = player.health > 0.0
		var team_at_extraction: bool = extraction_rect.has_point(player.pos)
		if net_active and net_host:
			for peer_key in remote_players.keys():
				var teammate: Dictionary = remote_players[peer_key]
				if teammate.health > 0.0:
					team_alive = true
					if extraction_rect.has_point(teammate.pos): team_at_extraction = true
		if (net_active and net_host and not team_alive) or (not net_active and player.health <= 0.0):
			screen = "gameover"
		elif _alive_count() == 0:
			extraction_open = true
			if (net_active and net_host and team_at_extraction) or (not net_active and extraction_rect.has_point(player.pos)):
				screen = "victory"
				var previous_unlock: int = unlocked_level
				unlocked_level = maxi(unlocked_level, mini(LEVELS.size() - 1, level_index + 1))
				if unlocked_level > previous_unlock: _save_campaign_progress()

func _save_campaign_progress() -> void:
	var profile := ConfigFile.new()
	profile.load("user://player_profile.cfg")
	profile.set_value("campaign","unlocked_level",unlocked_level)
	profile.save("user://player_profile.cfg")


func _spectator_focus_x() -> float:
	if match_mode != "battle_royale" or float(player.get("health",0.0)) > 0.0: return float(player.pos.x)
	for peer_key in remote_players.keys():
		var state: Dictionary = remote_players[peer_key]
		if float(state.get("health",0.0)) > 0.0: return float(state.pos.x)
	return float(player.pos.x)

func _battle_royale_alive_count() -> int:
	var alive: int = 1 if float(player.get("health",0.0)) > 0.0 else 0
	for state_value in remote_players.values():
		var state: Dictionary = state_value
		if float(state.get("health",0.0)) > 0.0: alive += 1
	return alive

func _update_battle_royale(delta: float) -> void:
	battle_royale_elapsed += delta
	var shrink_start: float = 22.0
	var shrink_duration: float = 150.0
	var final_radius: float = 320.0
	var shrink_progress: float = clampf((battle_royale_elapsed-shrink_start)/shrink_duration,0.0,1.0)
	battle_royale_zone_radius = lerpf(2300.0,final_radius,shrink_progress)
	battle_royale_zone_tick -= delta
	if battle_royale_zone_tick <= 0.0:
		battle_royale_zone_tick = 0.5
		if player.health > 0.0 and player.pos.distance_to(battle_royale_zone_center) > battle_royale_zone_radius:
			_damage_player(7.0)
			_spawn_hit_sparks(player.pos)
		for peer_key in remote_players.keys():
			var state: Dictionary = remote_players[peer_key]
			if state.health > 0.0 and state.pos.distance_to(battle_royale_zone_center) > battle_royale_zone_radius:
				_damage_remote_player(peer_key,7.0)
	if _battle_royale_alive_count() <= 1:
		battle_royale_winner_id = multiplayer.get_unique_id() if player.health > 0.0 else 0
		for peer_key in remote_players.keys():
			if float(remote_players[peer_key].health) > 0.0: battle_royale_winner_id = int(peer_key)
		screen = "victory" if battle_royale_winner_id == multiplayer.get_unique_id() else "gameover"
		_apply_battle_royale_rating(battle_royale_winner_id == multiplayer.get_unique_id())

func _apply_battle_royale_rating(won: bool) -> void:
	if battle_royale_result_saved: return
	battle_royale_result_saved = true
	var profile := ConfigFile.new()
	profile.load("user://player_profile.cfg")
	battle_royale_rating = int(profile.get_value("ranked", "rating", 1000))
	battle_royale_rating = maxi(100, battle_royale_rating + (25 if won else -12))
	profile.set_value("ranked", "rating", battle_royale_rating)
	profile.save("user://player_profile.cfg")

func _update_enemy(enemy: Dictionary, delta: float) -> void:
	enemy.flash = maxf(0.0, enemy.flash - delta)
	enemy.muzzle = maxf(0.0, float(enemy.get("muzzle", 0.0)) - delta)
	enemy.jump_timer = maxf(0.0, enemy.jump_timer - delta)
	var target_pos: Vector2 = player.pos
	var target_id: int = multiplayer.get_unique_id()
	var distance: float = absf(target_pos.x-enemy.pos.x)
	if net_active and net_host and player.health <= 0.0: distance = INF
	if net_active and net_host:
		for peer_key in remote_players.keys():
			var teammate: Dictionary = remote_players[peer_key]
			if teammate.health > 0.0:
				var teammate_distance: float = absf(teammate.pos.x-enemy.pos.x)
				if teammate_distance < distance:
					target_pos = teammate.pos
					target_id = int(peer_key)
					distance = teammate_distance
	var dx: float = target_pos.x - enemy.pos.x
	distance = absf(dx)
	var player_is_higher: bool = target_pos.y < enemy.pos.y - 55.0 and distance < 390.0
	var player_is_lower: bool = target_pos.y > enemy.pos.y + 55.0 and distance < 390.0
	var move_direction: float = enemy.dir
	var move_speed: float = 45.0
	if distance < 500.0:
		if absf(dx) > 1.0: move_direction = signf(dx)
		enemy.dir = move_direction
		if distance > 180.0:
			move_speed = 175.0 if enemy.advanced else 125.0
		elif player_is_lower:
			move_speed = 90.0
		elif enemy.advanced:
			move_speed = 55.0
		else:
			move_speed = 0.0
	else:
		if absf(enemy.pos.x - enemy.patrol) > 120.0: enemy.dir *= -1.0
		move_direction = enemy.dir
		move_speed = 44.0
	# Look for a nearby platform above the enemy and approach its edge before jumping.
	var standing_y: float = enemy.pos.y + 18.0
	var best_platform_score: float = INF
	var jump_platform_found: bool = false
	for platform in platforms:
		var rise: float = standing_y - platform.position.y
		if rise < 24.0 or rise > 158.0: continue
		var horizontal_gap: float = INF
		if move_direction >= 0.0 and platform.end.x > enemy.pos.x + 10.0 and platform.position.x < enemy.pos.x + 195.0:
			horizontal_gap = maxf(0.0, platform.position.x - enemy.pos.x)
		elif move_direction < 0.0 and platform.position.x < enemy.pos.x - 10.0 and platform.end.x > enemy.pos.x - 195.0:
			horizontal_gap = maxf(0.0, enemy.pos.x - platform.end.x)
		if horizontal_gap < INF:
			var platform_score: float = horizontal_gap + rise * 0.35
			if platform_score < best_platform_score:
				best_platform_score = platform_score
				jump_platform_found = true
	if enemy.grounded and enemy.jump_timer <= 0.0 and (jump_platform_found or player_is_higher):
		enemy.vel.y = -590.0 if enemy.advanced else -550.0
		enemy.grounded = false
		enemy.jump_timer = randf_range(0.45, 1.05) if enemy.advanced else randf_range(0.7, 1.45)
	var enemy_was_grounded: bool = bool(enemy.grounded)
	var previous_y: float = enemy.pos.y
	enemy.pos.x = clampf(enemy.pos.x + move_direction * move_speed * delta, 24.0, WORLD_WIDTH - 24.0)
	enemy.vel.y = minf(enemy.vel.y + GRAVITY * delta, 720.0)
	enemy.pos.y += enemy.vel.y * delta
	enemy.grounded = false
	var enemy_landed_y: float = _find_landing_surface(enemy.pos.x,previous_y+18.0,enemy.pos.y+18.0,enemy_was_grounded,enemy.vel.y>=0.0)
	if not is_inf(enemy_landed_y):
		enemy.pos.y = enemy_landed_y-18.0
		enemy.vel.y = 0.0
		enemy.grounded = true
	# Shoot at the player from any height when within the combat radius.
	enemy.fire -= delta
	if distance < 460.0 and enemy.fire <= 0.0:
		var origin: Vector2 = enemy.pos + Vector2(enemy.dir * 22.0, -17.0)
		var target: Vector2 = target_pos + Vector2(0.0, -14.0)
		bullets.append({"pos":origin, "vel":(target-origin).normalized() * 470.0, "damage":(11 if enemy.advanced else 8), "friendly":false, "life":1.8, "target_id":target_id})
		enemy.muzzle = 0.11
		enemy.fire = (0.72 if enemy.advanced else 1.15) + randf() * 0.45

func _alive_count() -> int:
	var n := 0
	for e in enemies:
		if not e.dead: n += 1
	return n

func _spawn_explosion(at: Vector2, tint: Color) -> void:
	for i in 12:
		var direction := Vector2.RIGHT.rotated(randf_range(0, TAU))
		effects.append({"pos":at, "vel":direction * randf_range(45, 180), "life":randf_range(0.18, 0.48), "color":tint})

func _spawn_muzzle_flash(at: Vector2, forward: Vector2) -> void:
	for i in 5:
		var spread: float = randf_range(-0.48, 0.48)
		var velocity: Vector2 = forward.rotated(spread) * randf_range(130.0, 280.0)
		effects.append({"pos":at, "vel":velocity, "life":0.11, "color":Color("ffd36a")})

func _spawn_hit_sparks(at: Vector2) -> void:
	for i in 6:
		var direction: Vector2 = Vector2.RIGHT.rotated(randf_range(0.0, TAU))
		effects.append({"pos":at, "vel":direction * randf_range(35.0, 105.0), "life":0.20, "color":Color("fff0a0")})

func _damage_player(amount: float) -> void:
	if player.invuln > 0: return
	player.health = maxf(0, player.health - amount)
	player.invuln = 0.55
	_play_sfx("explosion")
	if screen_shake_enabled: shake = 7

func _reload() -> void:
	if reload_timer <= 0 and weapon != 0 and ammo[weapon] < MAGAZINES[weapon] and reserve_ammo[weapon] > 0:
		reload_timer = [0.0, 1.15, 1.25, 1.55, 1.4][weapon]
		reloading_weapon = weapon
		_play_sfx("reload")

func _shoot(keyboard_aim: bool = false) -> void:
	if screen != "playing" or fire_timer > 0 or reload_timer > 0: return
	if ammo[weapon] <= 0: _reload(); return
	if weapon != 0: ammo[weapon] -= 1
	fire_timer = FIRE_DELAYS[weapon]
	var player_position: Vector2 = player["pos"]
	var aim: Vector2
	if keyboard_aim:
		aim = Vector2(float(player["facing"]), 0.0)
		if Input.is_key_pressed(KEY_UP): aim.y = -0.65
		elif Input.is_key_pressed(KEY_DOWN): aim.y = 0.65
	else:
		aim = last_mouse + Vector2(camera_x, 0.0) - player_position + Vector2(0.0, 13.0)
		if aim.length() < 5.0: aim = Vector2(float(player["facing"]), 0.0)
	var count: int = 7 if weapon == 2 else 1
	for i in count:
		var spread: float = deg_to_rad(randf_range(-14,14)) if weapon == 2 else (0.0 if weapon == 3 else randf_range(-0.07,0.07) if weapon == 4 else randf_range(-0.025,0.025))
		var direction: Vector2 = aim.normalized().rotated(spread)
		var bullet_velocity: Vector2 = direction * PROJECTILE_SPEEDS[weapon]
		var ranges: Array[float] = [1.55,1.35,0.78,2.1,1.1]
		bullets.append({"pos":player_position + Vector2(0,-13) + direction * 29, "vel":bullet_velocity, "damage":WEAPON_DAMAGE[weapon], "friendly":true, "life":ranges[weapon], "owner_id":multiplayer.get_unique_id()})
		if i == 0: _spawn_muzzle_flash(player_position + Vector2(0,-13) + direction * 25.0, direction)
	_play_sfx("shoot")
	if ammo[weapon] == 0: message_timer = 1.0

func _handle_click(point: Vector2) -> void:
	if screen == "settings":
		if point.y >= 250 and point.y <= 278 and point.x >= 640 and point.x <= 900:
			_set_audio_level("music",(point.x-644.0)/252.0)
		elif point.y >= 320 and point.y <= 348 and point.x >= 640 and point.x <= 900:
			_set_audio_level("shooting",(point.x-644.0)/252.0)
		elif point.y >= 390 and point.y <= 418 and point.x >= 640 and point.x <= 900:
			_set_audio_level("explosions",(point.x-644.0)/252.0)
		elif point.y >= 460 and point.y <= 488 and point.x >= 640 and point.x <= 900:
			_set_audio_level("environment",(point.x-644.0)/252.0)
		elif point.y >= 520 and point.y <= 560:
			if point.x < 630: audio_muted = not audio_muted
			else: screen_shake_enabled = not screen_shake_enabled
			_save_audio_settings()
		elif point.y >= 565 and point.y <= 610 and point.x >= 350 and point.x <= 930:
			touch_controls_preview = not touch_controls_preview
			show_touch_controls = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or touch_controls_preview
		elif point.y >= 615 and point.y <= 655 and point.x >= 420 and point.x <= 860:
			screen = settings_return_screen
	elif screen == "menu":
		if point.y >= 290 and point.y <= 350 and point.x >= 450 and point.x <= 830: screen = "select"
		elif point.y >= 352 and point.y <= 410 and point.x >= 450 and point.x <= 830: screen = "select"
		elif point.y >= 412 and point.y <= 470 and point.x >= 450 and point.x <= 830: screen = "lobby"
		elif point.y >= 472 and point.y <= 530 and point.x >= 450 and point.x <= 830:
			settings_return_screen = "menu"
			screen = "settings"
		elif point.y >= 532 and point.y <= 595 and point.x >= 450 and point.x <= 830: get_tree().quit()
	elif screen == "lobby":
		if point.y >= 205 and point.y <= 245 and point.x >= 355 and point.x < 640:
			if not net_active or net_host:
				match_mode = "battle_royale" if match_mode == "campaign" else "campaign"
				net_status = "Private Battle Royale selected." if match_mode == "battle_royale" else "Campaign co-op selected."
				_broadcast_room_roster()
			else:
				net_status = "Only the host can choose the room match mode."
		elif point.y >= 205 and point.y <= 245 and point.x >= 640 and point.x <= 925:
			if (not net_active or net_host) and match_mode == "campaign":
				selected_level = posmod(selected_level + 1, LEVELS.size())
				net_status = "Co-op mission set to %s." % LEVELS[selected_level].name
				_broadcast_room_roster()
			elif net_active and not net_host:
				net_status = "Only the host can choose the co-op mission."
		elif point.y >= 535 and point.y <= 590 and point.x >= 355 and point.x <= 625:
			_host_create_room()
		elif point.y >= 535 and point.y <= 590 and point.x >= 655 and point.x <= 925:
			_client_join_room()
		elif point.y >= 595 and point.y <= 650 and point.x >= 355 and point.x <= 625:
			if net_host: _host_start_match()
			else: net_status = "Only the room host can start the match."
		elif point.y >= 595 and point.y <= 650 and point.x >= 655 and point.x <= 925:
			_leave_network()
	elif screen == "connecting":
		if point.y >= 540 and point.y <= 610: _leave_network()
	elif screen == "select":
		if point.y >= 150 and point.y < 530 and point.x >= 225 and point.x < 1055:
			var row: int = clampi(floori((point.y-150.0)/77.0),0,4)
			var column: int = 0 if point.x < 640.0 else 1
			var index: int = row*2+column
			if index < LEVELS.size() and index <= unlocked_level: selected_level = index
		elif point.y > 555 and point.y < 615 and point.x > 360 and point.x < 910:
			if point.x < 620: _start_level(selected_level)
			else: screen = "menu"
	elif screen == "pause":
		if point.x > 440 and point.x < 840 and point.y > 235 and point.y < 300:
			if net_active and not net_host and not local_paused:
				net_status = "The host controls shared pause."
			else:
				local_paused = false
				screen = "playing"
		elif point.x > 440 and point.x < 840 and point.y > 300 and point.y < 365:
			settings_return_screen = "pause"
			screen = "settings"
		elif point.x > 440 and point.x < 840 and point.y > 365 and point.y < 430:
			if net_active: _leave_network()
			else: screen = "menu"
		elif point.x > 440 and point.x < 840 and point.y > 430 and point.y < 500: get_tree().quit()
	elif screen == "victory":
		if match_mode == "battle_royale":
			if point.x > 440 and point.x < 840 and point.y > 310 and point.y < 375:
				if net_active and net_host: _host_start_match()
				elif net_active: net_status = "Waiting for the host to start the rematch."
			elif point.x > 440 and point.x < 840 and point.y > 380 and point.y < 450:
				if net_active: _leave_network()
				else: screen = "menu"
		else:
			if point.x > 440 and point.x < 840 and point.y > 388 and point.y < 448:
				if net_active and net_host:
					if level_index < LEVELS.size()-1:
						selected_level = level_index + 1
						_host_start_match()
					else: _leave_network()
				elif net_active: net_status = "Waiting for the host to advance the co-op campaign."
				elif level_index < LEVELS.size()-1: _start_level(level_index + 1)
				else: screen = "menu"
			elif point.x > 440 and point.x < 840 and point.y > 460 and point.y < 520:
				if net_active and net_host:
					selected_level = level_index
					_host_start_match()
				elif net_active: net_status = "Waiting for the host to replay this mission."
				else: _start_level(level_index)
			elif point.x > 440 and point.x < 840 and point.y > 532 and point.y < 590:
				if net_active: _leave_network()
				else: screen = "menu"
	elif screen == "gameover":
		if point.x > 440 and point.x < 840 and point.y > 240 and point.y < 305:
			if net_active and net_host:
				selected_level = level_index
				_host_start_match()
			elif net_active: net_status = "Waiting for the host to retry the match."
			else: _start_level(level_index)
		elif point.x > 440 and point.x < 840 and point.y > 310 and point.y < 375:
			if net_active: _leave_network()
			else: screen = "menu"

func _set_audio_level(category: String, value: float) -> void:
	audio_levels[category] = clampf(value,0.0,1.0)
	_save_audio_settings()
	for sound_name in sfx_players.keys():
		var category_for_sound: String = "explosions" if sound_name == "explosion" else ("environment" if sound_name in ["jump","jetpack"] else "shooting")
		if category_for_sound == category:
			var audio_player: AudioStreamPlayer = sfx_players[sound_name]
			audio_player.volume_db = _volume_db(category,-7.0 if sound_name != "jetpack" else -13.0)

func _draw() -> void:
	var origin: Vector2 = _view_origin()
	var view: Vector2 = _view_size()
	draw_rect(Rect2(Vector2.ZERO, view), Color("0b1214"))
	if screen in ["playing", "pause", "victory", "gameover"]:
		draw_rect(Rect2(Vector2.ZERO, view), backdrop_sky)
		_draw_world()
		if origin.y > 0.5:
			draw_rect(Rect2(0.0,origin.y+H,view.x,origin.y), backdrop_ground)
		draw_set_transform(origin, 0.0, Vector2.ONE)
		_draw_hud()
		if screen == "playing" and level_transition_alpha > 0.0:
			draw_rect(Rect2(-origin,view),Color(0.025,0.035,0.045,level_transition_alpha))
		if screen == "pause": _draw_pause_menu()
		elif screen == "victory":
			if match_mode == "battle_royale":
				var center_action: String = ("PLAY AGAIN" if net_host else "WAIT FOR HOST") if net_active else "PLAY AGAIN"
				_draw_overlay("BATTLE ROYALE CHAMPION", ["LOCAL RATING  %d" % battle_royale_rating, center_action, "LEAVE MATCH"])
			else:
				var next_action: String = "WAIT FOR HOST" if net_active and not net_host else ("NEXT LEVEL" if level_index < LEVELS.size()-1 else "CAMPAIGN COMPLETE")
				var replay_action: String = "WAIT FOR HOST" if net_active and not net_host else "REPLAY LEVEL"
				_draw_campaign_victory(next_action, replay_action)
		elif screen == "gameover":
			if match_mode == "battle_royale":
				_draw_overlay("ELIMINATED", ["REMATCH" if net_host else "WAIT FOR HOST", "LEAVE MATCH"])
				draw_string(ui_font,Vector2(460,230),"LOCAL RATING  %d" % battle_royale_rating,HORIZONTAL_ALIGNMENT_CENTER,360,15,Color("d2dbc9"))
			else: _draw_overlay("SQUAD ELIMINATED", ["RETRY MATCH" if net_active else "RETRY LEVEL", "MAIN MENU"])
		if screen == "playing" and match_mode == "battle_royale" and player.health <= 0.0:
			draw_rect(Rect2(388,96,504,42),Color(0.08,0.10,0.12,0.88),true)
			draw_string(ui_font,Vector2(405,124),"ELIMINATED  •  SPECTATING",HORIZONTAL_ALIGNMENT_CENTER,470,18,Color("ffbb7a"))
	else:
		draw_set_transform(origin, 0.0, Vector2.ONE)
		if screen == "menu": _draw_menu()
		elif screen == "select": _draw_select()
		elif screen == "lobby": _draw_lobby()
		elif screen == "connecting": _draw_connecting()
		elif screen == "settings": _draw_settings()
	_draw_corner_logo()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_corner_logo() -> void:
	if corner_logo == null: return
	# Keep the supplied university badge visible without covering the game HUD.
	var logo_rect := Rect2(15.0,14.0,54.0,54.0)
	draw_circle(logo_rect.get_center(),30.0,Color(0.015,0.035,0.035,0.38))
	draw_texture_rect(corner_logo,logo_rect,false,Color(1.0,1.0,1.0,0.96))

func _draw_pause_menu() -> void:
	var host_has_paused: bool = net_active and not net_host and not local_paused
	var title: String = "PAUSED ON THIS DEVICE" if local_paused else ("HOST PAUSED" if host_has_paused else "PAUSED")
	_panel(title)
	_button(Rect2(445,235,390,52), "WAITING FOR HOST" if host_has_paused else "RESUME", not host_has_paused)
	_button(Rect2(445,300,390,52), "SETTINGS", false)
	_button(Rect2(445,365,390,52), "LEAVE ROOM" if net_active else "MAIN MENU", false)
	_button(Rect2(445,430,390,52), "QUIT GAME", false)

func _draw_campaign_victory(next_action: String, replay_action: String) -> void:
	# A full-screen veil keeps the report legible while leaving the mission visible.
	var origin: Vector2 = _view_origin()
	var view: Vector2 = _view_size()
	draw_rect(Rect2(-origin,view), Color(0.025,0.045,0.052,0.78), true)
	# Light confetti and a warm top glow add a small celebration without obscuring controls.
	for i in 30:
		var confetti_x: float = fposmod(float(i)*137.0+sin(victory_elapsed*1.7+float(i))*24.0, view.x)
		var confetti_y: float = fposmod(float(i)*83.0+victory_elapsed*(28.0+float(i%4)*7.0), view.y+20.0)-10.0
		var confetti_color: Color = [Color("f0b94f"),Color("78d4bd"),Color("e97e5e"),Color("d9e6d4")][i%4]
		draw_set_transform(Vector2(confetti_x,confetti_y), sin(victory_elapsed*2.0+float(i))*0.25, Vector2.ONE)
		draw_rect(Rect2(-3,-7,6,14), Color(confetti_color.r,confetti_color.g,confetti_color.b,0.58), true)
	draw_set_transform(origin,0.0,Vector2.ONE)
	var card := Rect2(330,54,620,610)
	draw_rect(card.grow(12), Color(0.0,0.0,0.0,0.32), true)
	draw_rect(card, Color("111c20"), true)
	draw_rect(card, Color("5d756c"), false, 2.0)
	draw_rect(Rect2(card.position.x,card.position.y,card.size.x,7), Color("e9ae4e"), true)
	draw_rect(Rect2(card.position.x+18,card.position.y+18,card.size.x-36,card.size.y-36), Color(0.07,0.11,0.12,0.74), false, 1.0)
	draw_string(ui_font,Vector2(380,105),"MISSION REPORT     /     %02d OF %02d" % [level_index+1,LEVELS.size()],HORIZONTAL_ALIGNMENT_CENTER,520,13,Color("9eafa5"))
	draw_string(ui_font,Vector2(360,157),"MISSION COMPLETE",HORIZONTAL_ALIGNMENT_CENTER,560,42,Color("f7e6c2"))
	draw_string(ui_font,Vector2(370,188),LEVELS[level_index].name,HORIZONTAL_ALIGNMENT_CENTER,540,17,Color("d5a954"))
	var medal_count: int = 1 + int(score >= 650) + int(score >= 1400)
	var medal_word: String = "ELITE PERFORMANCE" if medal_count == 3 else ("MISSION DISTINCTION" if medal_count == 2 else "MISSION CLEARED")
	draw_string(ui_font,Vector2(440,222),medal_word,HORIZONTAL_ALIGNMENT_CENTER,400,13,Color("b8c9bd"))
	for i in 3:
		var medal_color: Color = Color("ffc64e") if i < medal_count else Color("53615e")
		if i < medal_count:
			draw_circle(Vector2(580.0+float(i)*60.0,254.0),25.0,Color(1.0,0.73,0.25,0.09))
		_draw_star(Vector2(580.0+float(i)*60.0,254.0),20.0,9.0,medal_color)
	# Three compact stat tiles give the score and mission pace clear hierarchy.
	var stat_x := [378.0,561.0,744.0]
	var stat_labels := ["TOTAL SCORE","HOSTILES CLEARED","MISSION TIME"]
	var stat_values := ["%05d" % score,"%02d / %02d" % [kills,level_enemy_total],_format_elapsed(level_elapsed)]
	for i in 3:
		var tile := Rect2(stat_x[i],278,158,82)
		draw_rect(tile,Color("202d30"),true)
		draw_rect(tile,Color("53625e"),false,1.0)
		draw_string(ui_font,Vector2(tile.position.x+6,302),stat_labels[i],HORIZONTAL_ALIGNMENT_CENTER,146,10,Color("9faf9f"))
		draw_string(ui_font,Vector2(tile.position.x+6,342),stat_values[i],HORIZONTAL_ALIGNMENT_CENTER,146,24,Color("f1e4c6"))
	draw_string(ui_font,Vector2(390,381),"NEXT OPERATION  /  %s" % (LEVELS[level_index+1].name if level_index < LEVELS.size()-1 else "CAMPAIGN COMPLETE"),HORIZONTAL_ALIGNMENT_CENTER,500,12,Color("a9b9ad"))
	_button(Rect2(445,393,390,52),next_action,true)
	_button(Rect2(445,465,390,52),replay_action,false)
	_button(Rect2(445,537,390,52),"MAIN MENU",false)

func _draw_star(center: Vector2, outer_radius: float, inner_radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var radius: float = outer_radius if i%2 == 0 else inner_radius
		var angle: float = -PI*0.5+float(i)*PI/5.0
		points.append(center+Vector2(cos(angle),sin(angle))*radius)
	draw_colored_polygon(points,color)
	points.append(points[0])
	draw_polyline(points,Color("fff0c6",0.82),1.5,true)

func _draw_extraction_beacon(clock: float) -> void:
	var zone := extraction_rect
	var center: Vector2 = zone.get_center()
	var pulse: float = 0.5+0.5*sin(clock*3.2)
	var color: Color = Color("72f0c1") if extraction_open else Color("e9b45c")
	var glow_alpha: float = 0.06+0.09*pulse if extraction_open else 0.025+0.025*pulse
	# Soft locator bloom and a pair of transparent signal beams.
	draw_circle(Vector2(center.x,zone.position.y+12),32.0+7.0*pulse,Color(color.r,color.g,color.b,glow_alpha))
	if extraction_open:
		var beam_top: float = zone.position.y-150.0-24.0*pulse
		draw_colored_polygon(PackedVector2Array([Vector2(center.x-5,zone.position.y+9),Vector2(center.x+5,zone.position.y+9),Vector2(center.x+34,beam_top),Vector2(center.x-34,beam_top)]),Color(color.r,color.g,color.b,0.055+0.035*pulse))
		draw_colored_polygon(PackedVector2Array([Vector2(center.x-1.5,zone.position.y+8),Vector2(center.x+1.5,zone.position.y+8),Vector2(center.x+9,beam_top+10),Vector2(center.x-9,beam_top+10)]),Color(color.r,color.g,color.b,0.15+0.10*pulse))
	# Landing pad: inset armored deck, striped approach edges, and a lit perimeter.
	draw_rect(zone.grow(10),Color(0.025,0.055,0.058,0.76),true)
	draw_rect(zone.grow(10),Color(color.r,color.g,color.b,0.34+0.30*pulse),false,2.0)
	draw_rect(zone,Color("172326",0.94),true)
	draw_rect(zone,Color(color.r,color.g,color.b,0.58+0.34*pulse),false,2.0)
	draw_rect(Rect2(zone.position.x+7,zone.position.y+7,zone.size.x-14,zone.size.y-14),Color(0.09,0.14,0.14,0.88),true)
	# Short runway dashes and hazard bars distinguish the pad from a generic square.
	for i in 5:
		var dash_x: float = zone.position.x+13.0+float(i)*19.0
		draw_rect(Rect2(dash_x,zone.position.y+4,10,3),Color(color.r,color.g,color.b,0.46+0.38*pulse),true)
	for i in 4:
		var stripe_x: float = zone.position.x+zone.size.x-26.0+float(i%2)*7.0
		var stripe_y: float = zone.position.y+zone.size.y-30.0+float(i/2)*7.0
		draw_line(Vector2(stripe_x,stripe_y+5),Vector2(stripe_x+5,stripe_y),Color("e9b45c",0.8),2.0)
	# Four corner brackets form a clear landing target.
	var corners := [Vector2(zone.position.x+10,zone.position.y+10),Vector2(zone.end.x-10,zone.position.y+10),Vector2(zone.position.x+10,zone.end.y-10),Vector2(zone.end.x-10,zone.end.y-10)]
	for i in corners.size():
		var c: Vector2 = corners[i]
		var sx: float = 1.0 if i%2 == 0 else -1.0
		var sy: float = 1.0 if i < 2 else -1.0
		draw_line(c,c+Vector2(15.0*sx,0),color,3.0)
		draw_line(c,c+Vector2(0,15.0*sy),color,3.0)
	# Helipad-style H inside the pulsing target ring.
	draw_arc(center,25.0+2.0*pulse,0.0,TAU,36,Color(color.r,color.g,color.b,0.38+0.40*pulse),1.5)
	draw_line(center+Vector2(-10,-8),center+Vector2(-10,8),Color("d8e5d7",0.9),3.0)
	draw_line(center+Vector2(10,-8),center+Vector2(10,8),Color("d8e5d7",0.9),3.0)
	draw_line(center+Vector2(-10,0),center+Vector2(10,0),Color("d8e5d7",0.9),3.0)
	# Beacon mast, locator lens, and a small animated chevron.
	var mast_x: float = zone.position.x+16.0
	var mast_bottom: float = zone.position.y+zone.size.y-21.0
	var mast_top: float = zone.position.y+23.0
	draw_line(Vector2(mast_x,mast_bottom),Vector2(mast_x,mast_top),Color("202e31"),7.0)
	draw_line(Vector2(mast_x,mast_bottom),Vector2(mast_x,mast_top),color,2.5)
	draw_line(Vector2(mast_x-5,mast_bottom),Vector2(mast_x+7,mast_bottom),Color("d9e5d7"),2.0)
	draw_circle(Vector2(mast_x,mast_top),5.5+2.0*pulse,color)
	draw_circle(Vector2(mast_x,mast_top),2.0,Color.WHITE)
	var arrow_y: float = zone.position.y-10.0+sin(clock*4.0)*3.0
	draw_colored_polygon(PackedVector2Array([Vector2(center.x-8,arrow_y-5),Vector2(center.x+8,arrow_y-5),Vector2(center.x,arrow_y+5)]),color)
	var label: String = "EXTRACTION READY" if extraction_open else "LANDING ZONE  /  LOCKED"
	var label_width: float = 180.0
	draw_rect(Rect2(center.x-label_width*0.5,zone.position.y-37.0,label_width,22.0),Color("111a1b",0.86),true)
	draw_rect(Rect2(center.x-label_width*0.5,zone.position.y-37.0,label_width,22.0),Color(color.r,color.g,color.b,0.60),false,1.0)
	draw_string(ui_font,Vector2(center.x-(label_width-8.0)*0.5,zone.position.y-22.0),label,HORIZONTAL_ALIGNMENT_CENTER,label_width-8.0,11,color)
	if extraction_open:
		for i in 7:
			var spark_y: float = zone.position.y-28.0-fposmod(clock*34.0+float(i)*19.0,105.0)
			var spark_x: float = center.x+sin(clock*2.0+float(i)*1.7)*24.0
			draw_circle(Vector2(spark_x,spark_y),1.2+float(i%2),Color(color.r,color.g,color.b,0.42))

func _draw_world() -> void:
	var shake_offset: Vector2 = Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0.0 else Vector2.ZERO
	var data: Dictionary = LEVELS[level_index]
	var sky: Color = data["sky"]
	var accent: Color = data["accent"]
	var clock: float = Time.get_ticks_msec() / 1000.0
	# The old farm panorama contained a conspicuous flat road that fought the
	# rocky terrain. Use a level-colored illustrated sky and original ridge layers.
	draw_set_transform(Vector2(-camera_x * 0.50 + shake_offset.x * 0.2, _view_origin().y + shake_offset.y * 0.2), 0.0, Vector2.ONE)
	if backdrop != null:
		draw_texture_rect(backdrop,Rect2(0.0,0.0,WORLD_WIDTH,H),false)
	else:
		_draw_mission_sky(sky)
		_draw_distant_hills()
	# Slow drifting clouds on day missions, with no pale haze over night scenes.
	if level_index == 0:
		for i in int(WORLD_WIDTH / 300.0):
			var cloud_x: float = fposmod(float(i) * 300.0 + clock * 13.0, WORLD_WIDTH)
			var cloud_y: float = 115.0 + float(i % 4) * 42.0 + sin(clock + float(i)) * 5.0
			draw_circle(Vector2(cloud_x,cloud_y),25,Color(1,1,1,0.14))
			draw_circle(Vector2(cloud_x+25,cloud_y+3),32,Color(1,1,1,0.16))
			draw_circle(Vector2(cloud_x+54,cloud_y+2),22,Color(1,1,1,0.13))
	# Small animated bird flocks in the far sky.
	if level_index == 0:
		for flock in 6:
			var bird_x: float = fposmod(float(flock) * 790.0 + clock * (34.0 + flock * 2.0), WORLD_WIDTH)
			var bird_y: float = 205.0 + float(flock % 3) * 35.0 + sin(clock * 2.0 + flock) * 10.0
			var wing: float = 3.0 + absf(sin(clock * 5.0 + flock)) * 5.0
			draw_line(Vector2(bird_x-7,bird_y+wing),Vector2(bird_x,bird_y),Color(0.14,0.18,0.19,0.62),1.7)
			draw_line(Vector2(bird_x,bird_y),Vector2(bird_x+7,bird_y+wing),Color(0.14,0.18,0.19,0.62),1.7)
	# Foreground follows the player while scenery retains its slow parallax drift.
	draw_set_transform(Vector2(-camera_x + shake_offset.x, _view_origin().y + shake_offset.y), 0.0, Vector2.ONE)
	if match_mode == "battle_royale":
		var zone_color: Color = Color("64e5dc") if battle_royale_elapsed < 22.0 else Color("ff795e")
		draw_arc(battle_royale_zone_center, battle_royale_zone_radius, 0.0, TAU, 96, Color(zone_color.r,zone_color.g,zone_color.b,0.20), 22.0)
		draw_arc(battle_royale_zone_center, battle_royale_zone_radius, 0.0, TAU, 96, zone_color, 4.0)
		var zone_status: String = "ZONE SHRINKS IN %02d" % maxi(0,int(22.0-battle_royale_elapsed)) if battle_royale_elapsed < 22.0 else "SAFE ZONE CLOSING"
		draw_string(ui_font,Vector2(camera_x+_view_size().x*0.5-105,116),zone_status,HORIZONTAL_ALIGNMENT_CENTER,210,14,zone_color)
	# Sweeping searchlights on night operations and hot industrial glow on foundry.
	if level_index in [3,4,8,9]:
		for i in 4:
			var beam_x: float = fposmod(float(i)*1120.0 + clock*(42.0 if i%2==0 else -34.0), WORLD_WIDTH)
			var beam_color: Color = Color(0.32,0.72,1.0,0.055) if level_index in [3,9] else Color(1.0,0.24,0.16,0.045)
			draw_colored_polygon(PackedVector2Array([Vector2(beam_x-10,170),Vector2(beam_x+10,170),Vector2(beam_x+150,640),Vector2(beam_x-180,640)]),beam_color)
	# Large environmental silhouettes provide landmarks at skyline scale.
	if level_index == 2:
		for crane_index in 7:
			var crane_x: float = 270.0+float(crane_index)*680.0
			draw_line(Vector2(crane_x,570),Vector2(crane_x,315),Color("394b52"),8.0)
			draw_line(Vector2(crane_x-95,330),Vector2(crane_x+180,330),Color("465d64"),7.0)
			draw_line(Vector2(crane_x+132,330),Vector2(crane_x+132,410),Color("465d64"),3.0)
			draw_rect(Rect2(crane_x+119,405,27,17),Color("b57442"),true)
	elif level_index == 6:
		# Layered canopy at different depths keeps the jungle silhouette from tiling.
		for canopy_index in int(WORLD_WIDTH/240.0):
			var canopy_x: float = float(canopy_index)*240.0+120.0
			var canopy_y: float = 430.0+float(canopy_index%3)*37.0
			var canopy_color: Color = Color("2e5c4b") if canopy_index%2==0 else Color("397055")
			draw_circle(Vector2(canopy_x,canopy_y),35.0+float(canopy_index%4)*7.0,canopy_color)
	elif level_index == 7:
		# Blue-grey sea plane and distant breaker strokes behind the cliff route.
		draw_rect(Rect2(0,493,WORLD_WIDTH,100),Color("4d8d9a",0.56),true)
		for wave_index in int(WORLD_WIDTH/115.0):
			var wave_x: float = float(wave_index)*115.0+fposmod(clock*9.0,115.0)
			var wave_y: float = 516.0+float(wave_index%4)*17.0
			draw_line(Vector2(wave_x,wave_y),Vector2(wave_x+27,wave_y-2),Color(0.78,0.91,0.86,0.24),2.0)
	elif level_index == 8:
		# A dark volcanic cone and its glowing broken caldera outline.
		var volcano := PackedVector2Array([Vector2(2700,560),Vector2(3060,285),Vector2(3270,355),Vector2(3560,560)])
		draw_colored_polygon(volcano,Color("382f3b"))
		draw_line(Vector2(3060,285),Vector2(3150,300),Color("ff7540",0.55),7.0)
		draw_line(Vector2(3150,300),Vector2(3270,355),Color("ffad58",0.4),4.0)
	# Level-specific props and animated atmosphere repeat along the route.
	for i in int(WORLD_WIDTH / 510.0):
		var x: float = 90.0 + i * 510.0
		if level_index == 0:
			if i % 2 == 0:
				draw_rect(Rect2(x,555,78,95),Color("806447")); draw_rect(Rect2(x+7,568,64,35),Color("b78c55")); draw_line(Vector2(x+5,568),Vector2(x+75,568),Color("e0be78"),4)
			else:
				draw_rect(Rect2(x+8,592,100,24),Color("74634a"),true); draw_circle(Vector2(x+30,593),15,Color("b48855")); draw_circle(Vector2(x+62,591),17,Color("c89b5f")); draw_circle(Vector2(x+94,594),14,Color("a77e4e"))
		elif level_index == 1:
			# Cracked barricades, burned drums and broken road blocks.
			draw_rect(Rect2(x,565,112,42),Color("56504a"),true); draw_rect(Rect2(x+8,572,96,8),Color("8b6048"),true)
			draw_line(Vector2(x+22,558),Vector2(x+36,533),Color("373534"),5); draw_line(Vector2(x+36,533),Vector2(x+52,556),Color("373534"),4)
			var ember: float = 0.5 + 0.5 * sin(clock * 4.0 + float(i))
			draw_circle(Vector2(x+80,560),5+ember*3,Color(1.0,0.30,0.08,0.45))
		elif level_index == 2:
			# Steelworks service sheds, vent stack, and warning lamps.
			draw_rect(Rect2(x+10,520,128,105),Color("3f4b50"),true)
			draw_rect(Rect2(x+21,537,106,33),Color("697779"),true)
			draw_rect(Rect2(x+42,582,42,43),Color("252d32"),true)
			draw_rect(Rect2(x+104,468,19,52),Color("56636a"),true)
			var warning: float = 0.35+0.65*absf(sin(clock*3.0+float(i)))
			draw_circle(Vector2(x+112,465),10.0,Color(1.0,0.28,0.12,0.12*warning))
			draw_circle(Vector2(x+112,465),3.0,Color(1.0,0.46,0.21,warning))
		elif level_index == 4:
			# Mountain foothills use a rugged timber checkpoint and cool lamps.
			draw_rect(Rect2(x+12,552,128,64),Color("3c4148"),true)
			draw_rect(Rect2(x+20,540,112,12),Color("7c5b4d"),true)
			draw_rect(Rect2(x+51,573,47,43),Color("242d38"),true)
			draw_line(Vector2(x+18,541),Vector2(x+18,506),Color("7c5b4d"),5)
			draw_circle(Vector2(x+18,502),5.0,Color("ffd38b"))
		elif level_index == 3:
			draw_rect(Rect2(x+8,515,95,135),Color("303b4b")); draw_rect(Rect2(x+22,532,67,36),Color("465568")); draw_line(Vector2(x+14,515),Vector2(x+96,515),Color("76a8c0"),3)
			var light_on: bool = sin(clock * 2.0 + float(i)) > -0.15
			draw_circle(Vector2(x+54,505),19,Color(0.24,0.72,0.98,0.12) if light_on else Color(0.16,0.20,0.27,0.2))
			draw_circle(Vector2(x+54,505),5,Color("79c9e7") if light_on else Color("34404b"))
		elif level_index == 5:
			# Alpine relay station, signal mast, and snow-loaded fir silhouette.
			draw_rect(Rect2(x+12,535,112,72),Color("465967"),true)
			draw_rect(Rect2(x+22,546,92,27),Color("8198a0"),true)
			draw_rect(Rect2(x+50,575,35,32),Color("303e49"),true)
			draw_line(Vector2(x+136,540),Vector2(x+136,455),Color("3d5360"),4)
			draw_line(Vector2(x+122,474),Vector2(x+150,474),Color("b7e1e8"),3)
			draw_colored_polygon(PackedVector2Array([Vector2(x+160,603),Vector2(x+187,520),Vector2(x+214,603)]),Color("31534f"))
			draw_line(Vector2(x+174,546),Vector2(x+200,546),Color("edf6f2"),5)
		elif level_index == 6:
			# Mossy ruin gate threaded with hanging vines and broad jungle leaves.
			draw_rect(Rect2(x+12,525,28,105),Color("635f48"),true)
			draw_rect(Rect2(x+98,510,28,120),Color("514f40"),true)
			draw_rect(Rect2(x+27,515,92,18),Color("796f4d"),true)
			draw_rect(Rect2(x+47,555,47,75),Color("293d35"),true)
			for leaf in 4:
				draw_line(Vector2(x+62+leaf*12,524),Vector2(x+56+leaf*14,565+leaf*6),Color("8cac53"),3)
			draw_circle(Vector2(x+14,515),20,Color("416748")); draw_circle(Vector2(x+128,500),24,Color("58794a"))
		elif level_index == 7:
			# Coastal concrete pillbox with slit windows, floodlamp, and sea marker.
			draw_rect(Rect2(x+8,535,132,82),Color("77766a"),true)
			draw_rect(Rect2(x+20,551,108,11),Color("293d42"),true)
			draw_rect(Rect2(x+57,574,38,43),Color("3f4544"),true)
			draw_line(Vector2(x+123,535),Vector2(x+123,493),Color("3d4948"),4)
			draw_circle(Vector2(x+123,490),12,Color(0.95,0.82,0.48,0.24))
			draw_circle(Vector2(x+123,490),4,Color("f6d991"))
		elif level_index == 8:
			# Foundry stack, slag hopper and a pulsing furnace window.
			draw_rect(Rect2(x+14,505,116,125),Color("413a41"),true)
			draw_rect(Rect2(x+29,520,85,28),Color("6b4a43"),true)
			draw_rect(Rect2(x+46,568,48,35),Color("f06b32"),true)
			var furnace_pulse: float = 0.55+absf(sin(clock*2.4+float(i)))*0.4
			draw_rect(Rect2(x+50,572,40,27),Color(1.0,0.38,0.12,furnace_pulse),true)
			draw_rect(Rect2(x+100,465,22,42),Color("51454a"),true)
		elif level_index == 9:
			# Polar command bunker, antenna array, and cold beacon.
			draw_rect(Rect2(x+12,520,128,95),Color("45576a"),true)
			draw_rect(Rect2(x+27,534,98,31),Color("6d8492"),true)
			draw_rect(Rect2(x+53,574,48,41),Color("27394a"),true)
			draw_line(Vector2(x+151,540),Vector2(x+151,465),Color("b4d8e2"),3)
			draw_line(Vector2(x+136,487),Vector2(x+166,487),Color("b4d8e2"),2)
			draw_circle(Vector2(x+151,460),13,Color(0.37,0.86,1.0,0.16))
			draw_circle(Vector2(x+151,460),4,Color("8ddbed"))
		else:
			draw_rect(Rect2(x,500,120,150),Color("4e5963")); draw_rect(Rect2(x+12,518,95,33),Color("c7834e")); draw_rect(Rect2(x+24,463,70,38),Color("687987")); draw_line(Vector2(x+8,500),Vector2(x+112,500),Color("adb8bc"),4)
			var light_on: bool = sin(clock * 2.0 + float(i)) > -0.15
			draw_rect(Rect2(x+31,475,12,9),Color("ffcf6b") if light_on else Color("504c45"))
	# Level-specific particles sit behind the walkable foreground.
	if level_index == 0:
		for particle_index in 30:
			var dust_x: float = fposmod(float(particle_index)*193.0+clock*85.0,WORLD_WIDTH)
			var dust_y: float = 495.0+float(particle_index%6)*25.0+sin(clock+float(particle_index))*4.0
			draw_line(Vector2(dust_x,dust_y),Vector2(dust_x+16,dust_y-1),Color(1.0,0.85,0.61,0.32),1.5)
	elif level_index in [1,6,7]:
		for mote_index in 24:
			var mote_x: float = fposmod(float(mote_index)*257.0+clock*9.0,WORLD_WIDTH)
			var mote_y: float = 455.0+float(mote_index%5)*32.0+sin(clock*1.8+float(mote_index))*12.0
			var glow: float = 0.35+absf(sin(clock*3.0+float(mote_index)))*0.65
			var mote_color: Color = Color(1.0,0.42,0.18,glow) if level_index == 1 else (Color(0.8,1.0,0.55,glow) if level_index == 6 else Color(0.55,0.9,1.0,glow))
			draw_circle(Vector2(mote_x,mote_y),2.0+glow,mote_color)
	elif level_index == 3:
		for beacon_index in 12:
			var pulse: float = 0.35+0.65*absf(sin(clock*1.5+float(beacon_index)))
			var beacon_x: float = 240.0+float(beacon_index)*360.0
			draw_circle(Vector2(beacon_x,490.0),34.0,Color(0.3,0.72,1.0,0.035*pulse))
			draw_circle(Vector2(beacon_x,490.0),5.0,Color(0.48,0.83,1.0,pulse))
	elif level_index == 8:
		for ember_index in 32:
			var ember_x: float = fposmod(float(ember_index)*151.0+clock*(18.0+float(ember_index%5)*4.0),WORLD_WIDTH)
			var ember_y: float = 485.0+float(ember_index%6)*25.0-fposmod(clock*18.0+float(ember_index*19),130.0)
			draw_circle(Vector2(ember_x,ember_y),1.6+float(ember_index%3)*0.6,Color(1.0,0.42,0.15,0.4))
	elif level_index in [5,9]:
		for flake_index in 42:
			var flake_x: float = fposmod(float(flake_index)*137.0+clock*10.0,WORLD_WIDTH)
			var flake_y: float = fposmod(float(flake_index)*61.0+clock*15.0,430.0)
			draw_circle(Vector2(flake_x,flake_y),1.0+float(flake_index%3)*0.45,Color(0.9,0.96,1.0,0.42))
	else:
		for stack_index in 7:
			var stack_x: float = 330.0+stack_index*650.0
			var smoke_phase: float = fposmod(clock*20.0+stack_index*23.0,105.0)
			for puff in 3:
				var smoke_y: float = 460.0-smoke_phase-float(puff)*28.0
				var smoke_alpha: float = 0.16*(1.0-float(puff)/4.0)*(1.0-smoke_phase/150.0)
				draw_circle(Vector2(stack_x+sin(clock+float(puff))*8.0,smoke_y),10.0+float(puff)*4.0,Color(0.55,0.62,0.64,maxf(0.0,smoke_alpha)))
	# Hand-drawn rock islands replace the flat road and wood-like zigzag ridge.
	var platform_index: int = 0
	for platform in platforms:
		_draw_rock_platform(platform, platform_index, clock)
		platform_index += 1
	# A marked landing pad and animated locator beacon make the extraction goal legible.
	if match_mode != "battle_royale": _draw_extraction_beacon(clock)
	# Pickups
	for item in pickups:
		draw_circle(item.pos, 14, Color("f1ca57")); draw_rect(Rect2(item.pos.x-8,item.pos.y-5,16,10), Color("454a38")); draw_string(ui_font, item.pos+Vector2(-5,5), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	for effect in effects:
		draw_circle(effect.pos, 2.2 + (1.0 - effect.life) * 5.0, effect.color)
	for b in bullets:
		var col: Color = Color("ffe08a") if bool(b["friendly"]) else Color("ff785c")
		var trail_length: float = 15.0 if b.friendly else 9.0
		draw_line(b.pos - b.vel.normalized() * trail_length, b.pos, Color(col.r, col.g, col.b, 0.30), 7.0 if b.friendly else 4.0)
		draw_line(b.pos - b.vel.normalized() * trail_length * 0.55, b.pos, col, 3.5)
		draw_circle(b.pos, 4.0 if b.friendly else 3.0, Color.WHITE)
	for e in enemies:
		var is_boss: bool = bool(e.get("boss", false))
		_draw_soldier(e.pos, e.dir, true, e.advanced, e.health / e.max_health, int(e.variant), e.flash > 0.0, is_boss)
		if float(e.get("muzzle", 0.0)) > 0.0:
			var muzzle_at: Vector2 = e.pos + Vector2(e.dir * (58.0 if is_boss else 31.0), -23.0 if is_boss else -18.0)
			draw_circle(muzzle_at, 12.0 if is_boss else 8.0, Color(1.0,0.42,0.12,0.25))
			draw_colored_polygon(PackedVector2Array([muzzle_at,muzzle_at+Vector2(e.dir*20,-5),muzzle_at+Vector2(e.dir*12,2)]),Color("ffe39a"))
	for peer_key in remote_players.keys():
		var squadmate: Dictionary = remote_players[peer_key]
		if float(squadmate.get("health",0.0)) <= 0.0: continue
		var squad_aim: Vector2 = squadmate.get("input",{}).get("aim",Vector2(float(squadmate.facing),0.0))
		_draw_soldier(squadmate.pos,squadmate.facing,false,false,squadmate.health/100.0,0,false,false,int(squadmate.get("weapon",0)),squad_aim,squadmate.vel)
		draw_rect(Rect2(squadmate.pos.x-53,squadmate.pos.y-63,106,18),Color(0.04,0.07,0.08,0.72),true)
		draw_string(ui_font,squadmate.pos+Vector2(-50,-49),str(squadmate.get("name","Player 2")),HORIZONTAL_ALIGNMENT_CENTER,100,13,Color("fff4d5"))
	_draw_soldier(player.pos, player.facing, false, false, player.health/100.0)
	if net_active:
		draw_rect(Rect2(player.pos.x-53,player.pos.y-63,106,18),Color(0.04,0.07,0.08,0.72),true)
		draw_string(ui_font,player.pos+Vector2(-50,-49),network_player_name,HORIZONTAL_ALIGNMENT_CENTER,100,13,Color("78c7ff"))
	if Input.is_key_pressed(KEY_SHIFT) and player.fuel > 0:
		var flame_len: float = 18.0 + sin(jet_fx) * 6.0
		draw_circle(player.pos + Vector2(-4, 16), 12.0 + sin(jet_fx) * 2.0, Color(1.0,0.36,0.08,0.22))
		draw_colored_polygon(PackedVector2Array([player.pos+Vector2(-11,8),player.pos+Vector2(-2,flame_len+13),player.pos+Vector2(5,8)]), Color("ff8a2f"))
		draw_colored_polygon(PackedVector2Array([player.pos+Vector2(-7,8),player.pos+Vector2(-2,flame_len),player.pos+Vector2(1,8)]), Color("fff0a2"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_rock_platform(platform: Rect2, platform_index: int, clock: float) -> void:
	var rock: Color
	var rock_shadow: Color
	var rock_light: Color
	var turf: Color
	var turf_light: Color
	match level_index:
		0:
			rock = Color("78634d")
			rock_shadow = Color("4b4036")
			rock_light = Color("b59a74")
			turf = Color("718f57")
			turf_light = Color("a7c16b")
		1:
			rock = Color("655c54")
			rock_shadow = Color("373638")
			rock_light = Color("a08b79")
			turf = Color("707a52")
			turf_light = Color("a0a06a")
		2:
			rock = Color("56636a")
			rock_shadow = Color("303b43")
			rock_light = Color("87969a")
			turf = Color("687e70")
			turf_light = Color("a6b97a")
		3:
			rock = Color("42566a")
			rock_shadow = Color("243448")
			rock_light = Color("7f9aab")
			turf = Color("527d7b")
			turf_light = Color("93c1b0")
		4:
			rock = Color("5e4949")
			rock_shadow = Color("342d33")
			rock_light = Color("a47b70")
			turf = Color("65564b")
			turf_light = Color("b17b59")
		5:
			rock = Color("788792")
			rock_shadow = Color("45535f")
			rock_light = Color("c1d0d5")
			turf = Color("b7d7dc")
			turf_light = Color("eff8f5")
		6:
			rock = Color("5b5844")
			rock_shadow = Color("353c32")
			rock_light = Color("9a8760")
			turf = Color("42684a")
			turf_light = Color("9ac36b")
		7:
			rock = Color("776955")
			rock_shadow = Color("49473f")
			rock_light = Color("c1a477")
			turf = Color("6a9e91")
			turf_light = Color("b8d7b2")
		8:
			rock = Color("554448")
			rock_shadow = Color("302d36")
			rock_light = Color("a46a52")
			turf = Color("523b3e")
			turf_light = Color("f28a4c")
		_:
			rock = Color("536273")
			rock_shadow = Color("303d50")
			rock_light = Color("a5c3d0")
			turf = Color("b8d3db")
			turf_light = Color("e8f7f8")
	var x0: float = platform.position.x
	var y0: float = platform.position.y
	var width: float = platform.size.x
	var is_ground: bool = y0 >= 640.0
	var depth: float = platform.size.y if is_ground else maxf(platform.size.y + 27.0, 43.0)
	var top_edge: PackedVector2Array = platform_surfaces[platform_index] if platform_index < platform_surfaces.size() else _generate_platform_surface(platform,platform_index)
	var segments: int = maxi(4, top_edge.size()-1)
	var silhouette := top_edge.duplicate()
	silhouette.append(Vector2(x0+width,y0+depth-5.0))
	for segment in range(segments-1,0,-1):
		var ratio: float = float(segment) / float(segments)
		var tooth: float = fposmod(float(segment*7+platform_index*13),13.0)
		silhouette.append(Vector2(x0+width*ratio,y0+depth-5.0+tooth))
	silhouette.append(Vector2(x0,y0+depth-5.0))
	draw_colored_polygon(silhouette,rock)
	var silhouette_outline := silhouette.duplicate()
	silhouette_outline.append(silhouette[0])
	draw_polyline(silhouette_outline,rock_shadow,3.2,true)
	# Faceted stone faces and small cracks make each ledge read as a rocky island.
	var stone_count: int = maxi(2,int(width/92.0))
	for stone_index in stone_count:
		var stone_x: float = x0 + 24.0 + float(stone_index)*((width-40.0)/float(stone_count))
		var stone_y: float = y0 + 18.0 + fposmod(float(stone_index*17+platform_index*9),maxf(8.0,depth-25.0))
		var stone_w: float = 7.0 + fposmod(float(stone_index*5+platform_index),8.0)
		var stone_h: float = 4.0 + fposmod(float(stone_index*3+platform_index),5.0)
		var pebble := PackedVector2Array([Vector2(stone_x-stone_w,stone_y),Vector2(stone_x-2,stone_y-stone_h),Vector2(stone_x+stone_w,stone_y-2),Vector2(stone_x+stone_w-3,stone_y+stone_h),Vector2(stone_x-5,stone_y+stone_h+1)])
		draw_colored_polygon(pebble,rock_light.darkened(0.12))
		var pebble_outline := pebble.duplicate()
		pebble_outline.append(pebble[0])
		draw_polyline(pebble_outline,rock_shadow,1.6,true)
		draw_line(Vector2(stone_x-3,stone_y-2),Vector2(stone_x+stone_w-3,stone_y-2),Color(rock_light.r,rock_light.g,rock_light.b,0.68),1.2)
	# A narrow grassy or mineral cap follows the playable top edge.
	var cap := top_edge.duplicate()
	for point_index in range(top_edge.size()-1,-1,-1):
		var point: Vector2 = top_edge[point_index]
		cap.append(Vector2(point.x,point.y+8.0))
	draw_colored_polygon(cap,turf)
	draw_polyline(top_edge,turf_light,2.2,true)
	draw_line(Vector2(x0+6,y0+8),Vector2(x0+width-6,y0+8),Color(turf_light.r,turf_light.g,turf_light.b,0.55),1.4)
	# Tufts and low bushes cling to uneven ledge edges; deterministic positions
	# keep the decoration consistent with the platform collision profile.
	var vegetation_rng := RandomNumberGenerator.new()
	vegetation_rng.seed = int(platform_index + 7) * 3571 + int(level_index + 3) * 65537
	for detail_index in int(width/42.0):
		var detail_x: float = x0 + 18.0 + float(detail_index)*42.0
		var tuft_y: float = _surface_y_at(top_edge,detail_x) + vegetation_rng.randf_range(-1.5,1.5)
		if level_index in [0,1,6,7]:
			var blade_count: int = vegetation_rng.randi_range(2,4)
			for blade_index in blade_count:
				var blade_x: float = detail_x + vegetation_rng.randf_range(-8.0,8.0)
				var blade_height: float = vegetation_rng.randf_range(4.0,10.0)
				draw_line(Vector2(blade_x,tuft_y+4),Vector2(blade_x+vegetation_rng.randf_range(-4.0,4.0),tuft_y-blade_height),turf_light,1.4)
			if detail_index % 4 == 1:
				var bush_color: Color = turf.darkened(0.12)
				draw_circle(Vector2(detail_x+4,tuft_y-2),vegetation_rng.randf_range(4.0,7.0),bush_color)
				draw_circle(Vector2(detail_x+9,tuft_y-1),vegetation_rng.randf_range(3.0,5.0),turf_light.darkened(0.15))
		elif level_index == 2:
			if detail_index % 3 == 0: draw_rect(Rect2(detail_x,tuft_y+3,5,2),Color("e6a15d"))
		elif level_index == 3:
			var glow: float = 0.35 + absf(sin(clock*2.0+detail_x))*0.45
			draw_circle(Vector2(detail_x,tuft_y+1),2.0,Color(0.36,0.86,0.94,glow))
		elif level_index in [5,9]:
			if detail_index%2==0:
				draw_colored_polygon(PackedVector2Array([Vector2(detail_x-4,tuft_y+5),Vector2(detail_x,tuft_y-5),Vector2(detail_x+4,tuft_y+5)]),Color("eaf8f8"))
		elif level_index == 8:
			var lava_glow: float = 0.35+absf(sin(clock*2.2+detail_x))*0.55
			if detail_index%3==0: draw_line(Vector2(detail_x,tuft_y+3),Vector2(detail_x+8,tuft_y+1),Color(1.0,0.34,0.10,lava_glow),2.0)
		else:
			if detail_index % 4 == 0: draw_line(Vector2(detail_x,tuft_y+4),Vector2(detail_x+8,tuft_y+1),Color("df7557"),2.0)
	# Ground has no painted highway: scattered gravel blends the ledge into the arena.
	if is_ground:
		for chip_index in int(width/29.0):
			var chip_x: float = x0 + 12.0 + float(chip_index)*29.0
			var chip_y: float = y0 + 23.0 + fposmod(float(chip_index*11),34.0)
			draw_circle(Vector2(chip_x,chip_y),1.1+fposmod(float(chip_index),2.0)*0.55,Color(rock_light.r,rock_light.g,rock_light.b,0.36))

func _draw_distant_hills() -> void:
	var far_color: Color = Color("9a895e")
	var near_color: Color = Color("736044")
	match level_index:
		1:
			far_color = Color("77766a")
			near_color = Color("55584f")
		2:
			far_color = Color("526c70")
			near_color = Color("394e50")
		3:
			far_color = Color("314c62")
			near_color = Color("203648")
		4:
			far_color = Color("59444a")
			near_color = Color("392f39")
	var rng := RandomNumberGenerator.new()
	rng.seed = int(level_index + 11) * 65537
	for layer in 2:
		var points := PackedVector2Array()
		var baseline: float = 442.0 if layer == 0 else 554.0
		if level_index in [5,9]: baseline -= 34.0
		elif level_index == 6: baseline -= 18.0
		elif level_index == 7: baseline += 8.0
		elif level_index == 8: baseline -= 10.0
		var spacing: float = 118.0 if layer == 0 else 154.0
		var x: float = -60.0
		var ridge_y: float = baseline + rng.randf_range(-24.0,18.0)
		points.append(Vector2(x,650.0))
		points.append(Vector2(x,ridge_y))
		while x < WORLD_WIDTH + 80.0:
			x += spacing * rng.randf_range(0.72,1.32)
			ridge_y = baseline + rng.randf_range(-75.0,32.0)
			points.append(Vector2(x,ridge_y))
		points.append(Vector2(WORLD_WIDTH + 80.0,650.0))
		draw_colored_polygon(points,far_color if layer == 0 else near_color)
		var outline := PackedVector2Array()
		for point in points:
			if point.y < 650.0: outline.append(point)
		if outline.size() > 1:
			draw_polyline(outline,far_color.lightened(0.10) if layer == 0 else near_color.lightened(0.12),2.2,true)
		# Sparse shrubs soften the ridge without making a repeated tile pattern.
		if layer == 1:
			for shrub_index in int(WORLD_WIDTH/175.0):
				var shrub_x: float = float(shrub_index)*175.0 + rng.randf_range(-40.0,40.0)
				var shrub_y: float = baseline + rng.randf_range(-23.0,12.0)
				var shrub_color: Color = near_color.lightened(0.16)
				draw_circle(Vector2(shrub_x,shrub_y),rng.randf_range(5.0,11.0),shrub_color)
				draw_circle(Vector2(shrub_x+8,shrub_y+2),rng.randf_range(4.0,8.0),near_color.lightened(0.09))
	if level_index in [3,4,5,9]:
		var ridge_base: float = 600.0
		var peak_x: float = WORLD_WIDTH-470.0
		var peak_top: float = 165.0 if level_index in [4,9] else (275.0 if level_index == 5 else 265.0)
		var peak_color: Color = Color("26394e") if level_index == 3 else Color("44343b")
		if level_index == 5: peak_color = Color("82969e")
		elif level_index == 9: peak_color = Color("6c8494")
		var peak := PackedVector2Array([
			Vector2(peak_x-750,ridge_base),Vector2(peak_x-620,485),Vector2(peak_x-520,430),
			Vector2(peak_x-415,350),Vector2(peak_x-342,peak_top+82),Vector2(peak_x-278,peak_top+110),
			Vector2(peak_x-218,peak_top),Vector2(peak_x-142,peak_top+66),Vector2(peak_x-40,peak_top+31),
			Vector2(peak_x+54,peak_top+124),Vector2(peak_x+170,388),Vector2(peak_x+290,445),
			Vector2(peak_x+390,510),Vector2(peak_x+470,ridge_base)
		])
		draw_colored_polygon(peak,peak_color)
		draw_polyline(peak,peak_color.lightened(0.12),3.0,true)
		for stratum in 9:
			var stratum_x: float = peak_x-560.0+float(stratum)*112.0
			var stratum_y: float = 455.0-float(stratum%4)*42.0
			draw_line(Vector2(stratum_x,stratum_y),Vector2(stratum_x+45.0,stratum_y-8.0),peak_color.lightened(0.18),2.0)

func _draw_mission_sky(base_color: Color) -> void:
	var top_color: Color = base_color.darkened(0.12)
	var horizon_color: Color = Color("e9c48b")
	match level_index:
		0:
			top_color = Color("5796ad")
			horizon_color = Color("e8c58c")
		1:
			top_color = Color("555f69")
			horizon_color = Color("b98b69")
		2:
			top_color = Color("536f86")
			horizon_color = Color("b17d5a")
		3:
			top_color = Color("101a31")
			horizon_color = Color("334966")
		4:
			top_color = Color("362b3d")
			horizon_color = Color("c36d58")
		5:
			top_color = Color("6aa3c1")
			horizon_color = Color("e6d7b4")
		6:
			top_color = Color("2f7169")
			horizon_color = Color("9bc17d")
		7:
			top_color = Color("45899b")
			horizon_color = Color("f1c88b")
		8:
			top_color = Color("342f46")
			horizon_color = Color("df7544")
		_:
			top_color = Color("263951")
			horizon_color = Color("9bb7c2")
	var band_height: float = 24.0
	for band_index in 20:
		var blend: float = float(band_index)/19.0
		var band_color: Color = top_color.lerp(horizon_color,blend)
		draw_rect(Rect2(0.0,float(band_index)*band_height,WORLD_WIDTH,band_height+1.0),band_color)
	if level_index in [3,4,8,9]:
		var star_rng := RandomNumberGenerator.new()
		star_rng.seed = int(level_index+51)*9817
		for star_index in 110:
			var star_pos := Vector2(star_rng.randf_range(0.0,WORLD_WIDTH),star_rng.randf_range(18.0,345.0))
			var twinkle: float = 0.35+0.65*absf(sin(Time.get_ticks_msec()*0.0015+float(star_index)))
			draw_circle(star_pos,star_rng.randf_range(0.7,1.8),Color(0.9,0.93,1.0,twinkle))
	if level_index == 3 or level_index == 9:
		draw_circle(Vector2(720,115),40.0,Color(0.68,0.83,0.95,0.8))
		draw_circle(Vector2(735,104),39.0,top_color.lightened(0.08))
	elif level_index in [0,1,2,4,8]:
		draw_circle(Vector2(760,130),50.0,Color(1.0,0.78,0.49,0.16))
		draw_circle(Vector2(760,130),33.0,Color("ffd58e"))
	if level_index in [5,9]:
		# Distant airborne snow drifts add motion to the alpine and polar skies.
		for flake in 44:
			var flake_x: float = fposmod(float(flake)*137.0+Time.get_ticks_msec()*0.012,WORLD_WIDTH)
			var flake_y: float = fposmod(float(flake)*61.0+Time.get_ticks_msec()*0.018,390.0)
			draw_circle(Vector2(flake_x,flake_y),1.0+float(flake%3)*0.45,Color(0.9,0.96,1.0,0.42))
	if level_index == 6:
		# Tropical canopy silhouettes in front of the distant ridge.
		for tree_index in int(WORLD_WIDTH/310.0):
			var tree_x: float = float(tree_index)*310.0+90.0
			var tree_height: float = 50.0+fposmod(float(tree_index*17),45.0)
			draw_line(Vector2(tree_x,580),Vector2(tree_x,580-tree_height),Color("374f3f"),5.0)
			for leaf_index in 4:
				var leaf_dir: float = -1.0 if leaf_index%2==0 else 1.0
				var leaf_y: float = 545.0-tree_height+float(leaf_index/2)*20.0
				draw_line(Vector2(tree_x,leaf_y),Vector2(tree_x+leaf_dir*26.0,leaf_y-9.0),Color("3c7655"),5.0)

func _draw_soldier(pos: Vector2, facing: float, enemy: bool, advanced: bool, hp: float, variant: int = 0, damaged: bool = false, boss: bool = false, weapon_override: int = -1, aim_override: Vector2 = Vector2.ZERO, velocity_override: Vector2 = Vector2.ZERO) -> void:
	if enemy:
		_draw_enemy_character(pos, facing, hp, variant, advanced, damaged, boss)
		return
	_draw_player_character(pos, facing, hp, weapon_override, aim_override, velocity_override)

func _draw_player_character(pos: Vector2, facing: float, hp: float, weapon_override: int = -1, aim_override: Vector2 = Vector2.ZERO, velocity_override: Vector2 = Vector2.ZERO) -> void:
	var flip: float = -1.0 if facing < 0.0 else 1.0
	var velocity: Vector2 = player["vel"] if weapon_override < 0 else velocity_override
	var selected_weapon: int = weapon if weapon_override < 0 else clampi(weapon_override,0,WEAPON_NAMES.size()-1)
	var airborne: bool = not player.grounded
	var stride: float = sin(Time.get_ticks_msec() * 0.012) * 3.5 if absf(velocity.x) > 5.0 and not airborne else 0.0
	var tuck: float = -4.0 if airborne else 0.0
	draw_circle(pos + Vector2(0, 19), 14, Color(0.1,0.1,0.1,0.25))
	draw_line(pos+Vector2(-5*flip,3),pos+Vector2(-11*flip+stride,15+tuck),Color("292d31"),7)
	draw_line(pos+Vector2(-11*flip+stride,15+tuck),pos+Vector2(-9*flip+stride,20+tuck),Color("31343a"),6)
	draw_line(pos+Vector2(6*flip,3),pos+Vector2(11*flip-stride,15+tuck),Color("292d31"),7)
	draw_line(pos+Vector2(11*flip-stride,15+tuck),pos+Vector2(13*flip-stride,20+tuck),Color("31343a"),6)
	draw_rect(Rect2(pos.x-12,pos.y-3,24,19), Color("786c4b"), true)
	draw_rect(Rect2(pos.x-10,pos.y+1,20,9), Color("5f583f"), true)
	draw_rect(Rect2(pos.x-12,pos.y-3,24,3), Color("b2a071"), true)
	draw_rect(Rect2(pos.x-8,pos.y+1,7,7), Color("d0b565"))
	draw_line(pos+Vector2(-8,-2),pos+Vector2(5,13),Color("d7c69c"),2)
	draw_line(pos+Vector2(8,-2),pos+Vector2(-5,13),Color("d7c69c"),2)
	draw_rect(Rect2(pos.x-15,pos.y-3,4,13), Color("403f39"), true)
	draw_circle(pos+Vector2(0,-18), 15, Color("e5b28a"))
	draw_circle(pos+Vector2(-7,-20), 2.0, Color("ca9473"))
	draw_arc(pos+Vector2(0,-19), 16, PI, TAU, 12, Color("332f2a"), 7)
	draw_rect(Rect2(pos.x-14,pos.y-33,28,7), Color("485444"), true)
	draw_rect(Rect2(pos.x-7,pos.y-38,14,7), Color("667253"), true)
	draw_circle(pos+Vector2(5*flip,-17), 2.0, Color("232b2d"))
	draw_line(pos+Vector2(3*flip,-11),pos+Vector2(7*flip,-10),Color("965f51"),1.5)
	var aim: Vector2 = aim_override if aim_override.length() > 0.01 else last_mouse + Vector2(camera_x, 0.0) - pos + Vector2(0,13)
	var gun_direction: Vector2 = aim.normalized() if aim.length() > 2.0 else Vector2(flip,0)
	var gun_side: Vector2 = Vector2(-gun_direction.y,gun_direction.x)
	var gun_start: Vector2 = pos + Vector2(6.0*flip,-8.0)
	var gun_lengths: Array[float] = [24.0,32.0,27.0,43.0,34.0]
	var gun_length: float = gun_lengths[selected_weapon]
	var gun_end: Vector2 = gun_start + gun_direction * gun_length
	draw_line(gun_start,gun_end,Color("252b2d"),8 if selected_weapon in [1,4] else 6)
	draw_line(gun_start+gun_direction*4+gun_side*2,gun_end-gun_direction*3+gun_side*2,Color("75817c"),2)
	draw_line(gun_start+gun_direction*8,gun_start+gun_direction*6+gun_side*9,Color("252b2d"),4)
	if selected_weapon == 1: draw_line(gun_start+gun_direction*15-gun_side*3,gun_start+gun_direction*22-gun_side*3,Color("657370"),5)
	if selected_weapon == 2: draw_line(gun_start+gun_direction*19+gun_side*4,gun_start+gun_direction*27+gun_side*4,Color("b1a17c"),2)
	if selected_weapon == 3:
		draw_circle(gun_start+gun_direction*15-gun_side*6,4,Color("9da590"))
		draw_line(gun_start+gun_direction*15-gun_side*6,gun_start+gun_direction*15+gun_side*6,Color("252b2d"),2)
	if selected_weapon == 4: draw_rect(Rect2(gun_start.x-8,gun_start.y+4,10,9),Color("424b48"),true)
	if weapon_override < 0 and fire_timer > FIRE_DELAYS[selected_weapon] - 0.06:
		draw_circle(gun_end,9,Color(1.0,0.72,0.22,0.28))
		draw_colored_polygon(PackedVector2Array([gun_end,gun_end+gun_direction*19+gun_side*4,gun_end+gun_side*2]),Color("fff0a0"))

func _draw_enemy_character(pos: Vector2, facing: float, hp: float, variant: int, advanced: bool, damaged: bool, boss: bool = false) -> void:
	# Each class has its own silhouette, scale, face, gear and signature accessory.
	var kinds: Array[float] = [0.82, 1.28, 0.91, 1.04, 1.12]
	var kind: int = posmod(variant, kinds.size())
	var size: float = kinds[kind] * (2.25 if boss else (1.14 if advanced else 1.0))
	var flip: float = -1.0 if facing < 0.0 else 1.0
	var uniform: Color = ENEMY_UNIFORMS[kind]
	if advanced: uniform = Color("713d49")
	if boss: uniform = Color("492d39")
	var skin: Color = ENEMY_SKINS[kind]
	var helmet: Color = Color("b83e44") if boss else uniform.darkened(0.34)
	var center: Vector2 = pos
	var bob: float = sin(Time.get_ticks_msec()*0.009 + float(kind)) * 1.0
	var stride: float = sin(Time.get_ticks_msec()*0.014 + float(kind)) * 3.0 * size
	draw_circle(center+Vector2(0,18*size),14*size,Color(0.08,0.09,0.08,0.30))
	# Different leg spacing and body widths make the classes readable at a glance.
	var leg_spread: float = (9.0 if kind == 1 else 6.0) * size
	draw_line(center+Vector2(-4*flip*size,5*size),center+Vector2(-leg_spread*flip+stride,16*size),Color("252a2e"),6.0*size)
	draw_line(center+Vector2(-leg_spread*flip+stride,16*size),center+Vector2((-leg_spread-2)*flip+stride,20*size),Color("171c20"),6.0*size)
	draw_line(center+Vector2(4*flip*size,5*size),center+Vector2(leg_spread*flip-stride,16*size),Color("252a2e"),6.0*size)
	draw_line(center+Vector2(leg_spread*flip-stride,16*size),center+Vector2((leg_spread+2)*flip-stride,20*size),Color("171c20"),6.0*size)
	# Backpacks and armor shapes vary by soldier class.
	var body_width: float = [18.0,31.0,18.0,23.0,27.0][kind] * size
	var body_height: float = [17.0,22.0,24.0,24.0,19.0][kind] * size
	draw_rect(Rect2(center.x-body_width*0.5-5*size,center.y-1*size,7*size,14*size),helmet,true)
	if kind == 1:
		draw_rect(Rect2(center.x-body_width*0.5,center.y-5*size,body_width,body_height),uniform,true)
		draw_circle(center+Vector2(-body_width*0.48,0),7*size,uniform.lightened(0.12))
		draw_circle(center+Vector2(body_width*0.48,0),7*size,uniform.lightened(0.12))
	elif kind == 2:
		draw_colored_polygon(PackedVector2Array([center+Vector2(-body_width*0.4,-5*size),center+Vector2(body_width*0.4,-5*size),center+Vector2(body_width*0.5,body_height*0.45),center+Vector2(0,body_height),center+Vector2(-body_width*0.5,body_height*0.45)]),uniform)
	else:
		draw_rect(Rect2(center.x-body_width*0.5,center.y-5*size,body_width,body_height),uniform,true)
	# Class-specific chest equipment.
	match kind:
		0: # Scout: bright scarf and a small shoulder radio.
			draw_rect(Rect2(center.x-8*size,center.y-2*size,16*size,5*size),Color("52c1bd"),true)
			draw_rect(Rect2(center.x+body_width*0.22,center.y-2*size,5*size,7*size),Color("30373a"),true)
		1: # Heavy: layered chest plate and oversized shoulder guards.
			draw_rect(Rect2(center.x-10*size,center.y-1*size,20*size,12*size),Color("353b40"),true)
			draw_line(center+Vector2(-8*size,4*size),center+Vector2(8*size,4*size),Color("d5a452"),3*size)
		2: # Sniper: diagonal sling and a long weapon silhouette.
			draw_line(center+Vector2(-7*size,-3*size),center+Vector2(7*size,11*size),Color("d3c29b"),2*size)
		3: # Medic: pale vest and red medical cross.
			draw_rect(Rect2(center.x-8*size,center.y-1*size,16*size,12*size),Color("e3dfc9"),true)
			draw_rect(Rect2(center.x-2*size,center.y+1*size,4*size,9*size),Color("cc4d4c"),true)
			draw_rect(Rect2(center.x-5*size,center.y+4*size,10*size,3*size),Color("cc4d4c"),true)
		4: # Raider: asymmetrical orange shoulder pad and dark face wrap.
			draw_circle(center+Vector2(10*flip*size,-2*size),6*size,Color("d8793e"))
			draw_rect(Rect2(center.x-8*size,center.y-22*size,16*size,7*size),Color("373a39"),true)
	if advanced:
		draw_rect(Rect2(center.x-body_width*0.56,center.y-6*size,body_width*1.12,4*size),Color("e15c52"),true)
	# Heads, hats, masks and advanced visor are also class-specific.
	var head_radius: float = (13.0 if kind == 1 else (10.0 if kind == 2 else 12.0)) * size
	var head: Vector2 = center+Vector2(0,-18*size+bob)
	if kind == 2:
		draw_colored_polygon(PackedVector2Array([head+Vector2(-head_radius*1.3,-head_radius*0.1),head+Vector2(0,-head_radius*1.8),head+Vector2(head_radius*1.3,-head_radius*0.1),head+Vector2(head_radius,head_radius*1.6),head+Vector2(-head_radius,head_radius*1.6)]),helmet)
	else:
		draw_circle(head,head_radius,skin)
	if kind == 0:
		draw_arc(head+Vector2(0,-2*size),head_radius*1.15,PI,TAU,12,helmet,5*size)
		draw_circle(head+Vector2(0,-head_radius),3.0*size,Color("79c8bd"))
	elif kind == 1:
		draw_rect(Rect2(head.x-head_radius*1.5,head.y-head_radius*0.65,head_radius*3,head_radius*0.75),helmet,true)
		draw_rect(Rect2(head.x-head_radius*1.7,head.y,head_radius*3.4,4*size),Color("252b30"),true)
	elif kind == 2:
		draw_arc(head,head_radius*1.35,PI,TAU,12,helmet,7*size)
	elif kind == 3:
		draw_rect(Rect2(head.x-head_radius,head.y-head_radius*0.85,head_radius*2,head_radius*0.55),Color("e7e2ca"),true)
		draw_rect(Rect2(head.x-2*size,head.y-head_radius*0.8,4*size,10*size),Color("c94e4c"),true)
	else:
		draw_colored_polygon(PackedVector2Array([head+Vector2(-head_radius*1.2,0),head+Vector2(-head_radius*0.6,-head_radius*1.5),head+Vector2(head_radius*1.2,-head_radius*0.9),head+Vector2(head_radius*1.1,0)]),helmet)
	# Eye, face wrap, or illuminated elite visor.
	if advanced:
		draw_rect(Rect2(head.x-head_radius*0.8,head.y-2*size,head_radius*1.6,4*size),Color("ffd363"),true)
	else:
		draw_circle(head+Vector2(4*flip*size,-2*size),1.8*size,Color("202528"))
	if kind == 4 and not advanced:
		draw_rect(Rect2(head.x-head_radius,head.y+2*size,head_radius*2,5*size),Color("333638"),true)
	# Individual weapon silhouettes: heavy carbine, long sniper rifle, medical sidearm.
	var aim_direction: Vector2 = Vector2(flip,0.0)
	var weapon_length: float = [22.0,27.0,42.0,20.0,29.0][kind] * size
	var gun_start: Vector2 = center+Vector2(7*flip*size,-7*size)
	var gun_end: Vector2 = gun_start+aim_direction*weapon_length
	draw_line(gun_start,gun_end,Color("20262a"),7.0*size if kind == 1 else 4.5*size)
	draw_line(gun_start+Vector2(4*flip*size,-2*size),gun_end-Vector2(3*flip*size,-2*size),Color("9ba29b"),1.5*size)
	if advanced:
		draw_circle(gun_end,5.0*size,Color(1.0,0.35,0.2,0.35))
	if damaged:
		draw_circle(center+Vector2(0,-8*size),body_width*0.65,Color(1.0,0.28,0.16,0.42))
	# Persistent health bars make hits and remaining health visible; boss gets a banner bar.
	if boss:
		draw_rect(Rect2(center.x-66,center.y-108,132,13),Color("17191d"),true)
		draw_rect(Rect2(center.x-63,center.y-105,126*clampf(hp,0.0,1.0),7),Color("ff594e") if hp > 0.3 else Color("ffb249"),true)
		draw_string(ui_font,center+Vector2(-48,-115),"COMMANDER",HORIZONTAL_ALIGNMENT_LEFT,100,11,Color("ffe0b4"))
	else:
		draw_rect(Rect2(center.x-17*size,center.y-43*size,34*size,5*size),Color("302d2c"))
		draw_rect(Rect2(center.x-16*size,center.y-42*size,32*size*clampf(hp,0.0,1.0),3*size),Color("72e28b") if hp > 0.35 else Color("f06b58"))

func _draw_hud() -> void:
	var origin: Vector2 = _view_origin()
	draw_rect(Rect2(-origin.x,0,_view_size().x,83), Color(0.08,0.11,0.12,0.82))
	draw_string(ui_font, Vector2(82,29), "BATTLE RUSH  /  %s" % LEVELS[level_index].name, HORIZONTAL_ALIGNMENT_LEFT, 285, 15, Color("f5e4bd"))
	var objective_text: String
	if match_mode == "battle_royale":
		objective_text = "LAST SOLDIER STANDING  •  %02d ALIVE" % _battle_royale_alive_count()
	elif extraction_open:
		objective_text = "REACH THE EXTRACTION BEACON"
	else:
		objective_text = "ELIMINATE HOSTILES  %02d / %02d" % [kills, level_enemy_total]
	draw_string(ui_font, Vector2(82,58), objective_text, HORIZONTAL_ALIGNMENT_LEFT, 285, 12, Color("b4c5bd"))
	_draw_bar(Vector2(380,24), 185, 16, player.health/100, Color("da574e"), "HEALTH")
	_draw_bar(Vector2(610,24), 170, 16, player.fuel/100, Color("e7b849"), "JETPACK")
	draw_string(ui_font, Vector2(830,31), "ELIMS  %02d" % kills if match_mode == "battle_royale" else "KILLS  %02d / %02d" % [kills, level_enemy_total], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("ecdfc4"))
	draw_string(ui_font, Vector2(830,58), "RATING  %d" % battle_royale_rating if match_mode == "battle_royale" else "SCORE  %05d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("b4c5bd"))
	var weapon_card: Rect2 = Rect2(1024,10,174,62)
	draw_rect(weapon_card,Color("182226",0.92),true)
	draw_rect(weapon_card,Color("d5a54e"),false,2)
	draw_rect(Rect2(1033,19,26,26),Color("373f3c"),true)
	draw_string(ui_font,Vector2(1038,39),"%d" % (weapon+1),HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("f4dbab"))
	draw_string(ui_font, Vector2(1067,31), WEAPON_NAMES[weapon], HORIZONTAL_ALIGNMENT_LEFT, 120, 15, Color("f6d070"))
	draw_string(ui_font, Vector2(1067,55), ("RELOADING..." if reload_timer > 0 else ("AMMO  ∞" if weapon == 0 else "AMMO  %s / %s" % [ammo[weapon], reserve_ammo[weapon]])), HORIZONTAL_ALIGNMENT_LEFT, 120, 14, Color("ecdfc4"))
	draw_rect(Rect2(1204,12,64,58),Color("273437"),true)
	draw_rect(Rect2(1204,12,64,58),Color("9aa99f"),false,2)
	draw_string(ui_font,Vector2(1219,48),"Ⅱ",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("fff1d2"))
	if show_touch_controls:
		_draw_touch_controls()
	else:
		_draw_weapon_slots()

func _draw_weapon_slots() -> void:
	var short_names: Array[String] = ["PISTOL","RIFLE","SHOTGUN","SNIPER","MACHINE"]
	for i in WEAPON_NAMES.size():
		var slot: Rect2 = Rect2(610.0+float(i)*100.0,665.0,92.0,45.0)
		var active: bool = i == weapon
		draw_rect(slot,Color("182226",0.94),true)
		draw_rect(slot,Color("e5b252") if active else Color("65736e"),false,2.0)
		draw_string(ui_font,Vector2(slot.position.x+7,slot.position.y+17),"%d" % (i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e9bf6b"))
		draw_string(ui_font,Vector2(slot.position.x+7,slot.position.y+36),short_names[i],HORIZONTAL_ALIGNMENT_LEFT,80,13,Color("f2ead7"))

func _draw_touch_controls() -> void:
	var layout: Dictionary = _touch_layout()
	var stick_center: Vector2 = layout["stick"]
	var stick_offset: Vector2 = touch_move_vector * 66.0
	draw_circle(stick_center,78.0,Color(0.035,0.055,0.07,0.35))
	draw_arc(stick_center,75.0,0.0,TAU,48,Color(0.93,0.94,0.91,0.82),5.0)
	draw_circle(stick_center+stick_offset,39.0,Color(0.33,0.40,0.48,0.76))
	draw_arc(stick_center+stick_offset,38.0,0.0,TAU,40,Color(1.0,1.0,0.98,0.95),4.0)
	draw_line(stick_center+Vector2(-12,0),stick_center+Vector2(12,0),Color(1,1,1,0.48),3)
	draw_line(stick_center+Vector2(0,-12),stick_center+Vector2(0,12),Color(1,1,1,0.48),3)
	_draw_touch_button(layout["weapon"],38.0,"WPN",false,Color("d5a54e"))
	_draw_touch_button(layout["reload"],38.0,"R",false,Color("82a9b6"))
	_draw_touch_button(layout["fire"],65.0,"FIRE",touch_fire,Color("e56550"))
	_draw_touch_button(layout["jump"],43.0,"JUMP",touch_jump_pressed,Color("e8e6d7"))
	_draw_touch_button(layout["jet"],43.0,"JET",touch_jet,Color("f3bd4e"))
	draw_string(ui_font,layout["weapon"]+Vector2(15,31),"%d" % (weapon+1),HORIZONTAL_ALIGNMENT_CENTER,26,13,Color("fff1d2"))
	draw_string(ui_font,layout["reload"]+Vector2(13,30),"RELOAD",HORIZONTAL_ALIGNMENT_CENTER,58,10,Color("e7e5dd"))

func _draw_touch_button(center: Vector2, radius: float, label: String, pressed: bool, accent: Color) -> void:
	var fill: Color = Color(accent.r,accent.g,accent.b,0.43 if pressed else 0.24)
	draw_circle(center,radius,Color(0.035,0.055,0.07,0.38))
	draw_circle(center,radius-6.0,fill)
	draw_arc(center,radius-2.0,0.0,TAU,40,Color(0.96,0.96,0.92,0.92),4.0)
	draw_string(ui_font,center+Vector2(-radius,7.0),label,HORIZONTAL_ALIGNMENT_CENTER,radius*2.0,15 if label.length() < 5 else 12,Color("fff3db"))

func _draw_bar(pos: Vector2, width: float, height: float, value: float, color: Color, label: String) -> void:
	draw_string(ui_font, pos+Vector2(0,-3), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("c5d0c9"))
	draw_rect(Rect2(pos.x-2,pos.y-2,width+4,height+4), Color("101719",0.92), true)
	draw_rect(Rect2(pos.x,pos.y,width,height), Color("263035"), true)
	var fill_width: float = (width-4)*clampf(value,0,1)
	if fill_width > 0.0:
		draw_rect(Rect2(pos.x+2,pos.y+2,fill_width,height-4), color, true)
		draw_rect(Rect2(pos.x+2,pos.y+2,fill_width,2), color.lightened(0.28), true)

func _panel(title: String) -> void:
	var origin: Vector2 = _view_origin()
	draw_rect(Rect2(-origin,_view_size()), Color(0.04,0.06,0.08,0.65))
	draw_rect(Rect2(340,120,600,490), Color("182226"))
	draw_rect(Rect2(340,120,600,5), Color("e0a64f"))
	draw_string(ui_font, Vector2(360,190), title, HORIZONTAL_ALIGNMENT_CENTER, 560, 34, Color("f4dbab"))

func _draw_overlay(title: String, options: Array) -> void:
	_panel(title)
	for i in options.size():
		var y := 280 + i*72
		if title in ["MISSION COMPLETE", "BATTLE ROYALE CHAMPION"] and i < (2 if title == "MISSION COMPLETE" else 1):
			var font_size: int = 20 if i == 0 else 16
			var text_color: Color = Color("d2dbc9") if i == 0 else Color("aebfb7")
			draw_string(ui_font, Vector2(380,y), options[i], HORIZONTAL_ALIGNMENT_CENTER, 520, font_size, text_color)
		else:
			_button(Rect2(445,y-35,390,52), options[i], i == (2 if title == "MISSION COMPLETE" else 1))

func _format_elapsed(seconds: float) -> String:
	var total_seconds: int = maxi(0,int(seconds))
	return "%02d:%02d" % [floori(float(total_seconds)/60.0),total_seconds%60]

func _draw_menu() -> void:
	_draw_title_background()
	draw_string(ui_font, Vector2(0,165), "BATTLE", HORIZONTAL_ALIGNMENT_CENTER, W, 68, Color("f5e1b5"))
	draw_string(ui_font, Vector2(0,225), "RUSH", HORIZONTAL_ALIGNMENT_CENTER, W, 58, Color("e5a649"))
	draw_string(ui_font, Vector2(0,258), "TACTICAL CARTOON COMBAT  /  SOLO + ONLINE CO-OP", HORIZONTAL_ALIGNMENT_CENTER, W, 15, Color("c1cdc0"))
	_button(Rect2(465,288,350,52), "CAMPAIGN", true)
	_button(Rect2(465,349,350,52), "LEVEL SELECT", false)
	_button(Rect2(465,410,350,52), "MULTIPLAYER / BATTLE ROYALE", false)
	_button(Rect2(465,471,350,52), "SOUND & GAME SETTINGS", false)
	_button(Rect2(465,532,350,52), "QUIT GAME", false)
	draw_string(ui_font, Vector2(0,665), "A ORIGINAL SIDE-SCROLLING SHOOTER  •  TEN MISSIONS", HORIZONTAL_ALIGNMENT_CENTER, W, 14, Color("b4c0b8"))

func _draw_title_background() -> void:
	var origin: Vector2 = _view_origin()
	var view: Vector2 = _view_size()
	draw_rect(Rect2(-origin,view), Color("647c76"))
	var title_ridge := PackedVector2Array([Vector2(-80,590),Vector2(-40,510),Vector2(60,470),Vector2(135,489),Vector2(240,430),Vector2(312,466),Vector2(388,450),Vector2(475,500),Vector2(560,465),Vector2(655,420),Vector2(745,456),Vector2(840,470),Vector2(930,425),Vector2(1020,468),Vector2(1105,440),Vector2(1210,488),Vector2(1350,450),Vector2(1410,590)])
	title_ridge.append(Vector2(1410,660)); title_ridge.append(Vector2(-80,660))
	var title_ridge_outline := PackedVector2Array(title_ridge.slice(0,17))
	var tile_count: int = int(ceil(view.x / W)) + 2
	for tile_index in range(-tile_count,tile_count+1):
		var tile_offset := Vector2(float(tile_index)*W,0.0)
		var tile_ridge := PackedVector2Array()
		for point in title_ridge:
			tile_ridge.append(point+tile_offset)
		draw_colored_polygon(tile_ridge,Color("405b55"))
		var tile_outline := PackedVector2Array()
		for point in title_ridge_outline:
			tile_outline.append(point+tile_offset)
		draw_polyline(tile_outline,Color("526d5a"),4.0,true)
	for tile_index in range(-tile_count,tile_count+1):
		var base_x: float = float(tile_index)*W
		for i in 22:
			var shrub_x: float = base_x+float(i)*67.0-20.0
			var shrub_y: float = 490.0+sin(float(i)*2.1)*24.0
			draw_circle(Vector2(shrub_x,shrub_y),9.0+fposmod(float(i*3),7.0),Color("4a654d"))
	draw_rect(Rect2(-origin.x,590,view.x,view.y-590), Color("373f3b"))
	for i in 4: _draw_soldier(Vector2(420+i*150,565), 1, i%2==1, false, 1)

func _draw_select() -> void:
	_draw_title_background()
	draw_string(ui_font, Vector2(0,105), "SELECT MISSION  /  %02d AVAILABLE" % LEVELS.size(), HORIZONTAL_ALIGNMENT_CENTER, W, 32, Color("f4dbab"))
	for i in LEVELS.size():
		var row: int = floori(float(i)/2.0)
		var column: int = i%2
		var rect := Rect2(225+column*425, 150+row*77, 405, 66)
		var unlocked := i <= unlocked_level
		var active := i == selected_level
		draw_rect(rect, Color("263238") if unlocked else Color("1b2123"), true)
		draw_rect(Rect2(rect.position.x,rect.position.y,5,rect.size.y), LEVELS[i].accent if unlocked else Color("54595a"), true)
		var preview_texture: Texture2D = load(MISSION_BACKDROPS[i]) as Texture2D
		if preview_texture != null: draw_texture_rect(preview_texture,Rect2(rect.position.x+10,rect.position.y+8,82,50),false)
		draw_rect(Rect2(rect.position.x+10,rect.position.y+8,82,50),Color("101719",0.20),true)
		draw_string(ui_font, Vector2(rect.position.x+103,rect.position.y+25), LEVELS[i].name, HORIZONTAL_ALIGNMENT_LEFT, 235, 12, Color("f0e6d0") if unlocked else Color("979b98"))
		draw_string(ui_font, Vector2(rect.position.x+103,rect.position.y+48), LEVELS[i].description, HORIZONTAL_ALIGNMENT_LEFT, 270, 10, Color("bdc8be"))
		draw_string(ui_font, Vector2(rect.end.x-54,rect.position.y+25), "READY" if unlocked else "LOCKED", HORIZONTAL_ALIGNMENT_RIGHT, 48, 9, Color("b7c489") if unlocked else Color("888c89"))
		if active: draw_rect(rect.grow(2), Color("e6b24f"), false, 2)
	_button(Rect2(365, 555, 255, 54), "DEPLOY MISSION %02d" % (selected_level+1), true)
	_button(Rect2(650, 555, 255, 54), "BACK", false)

func _button(rect: Rect2, label: String, primary: bool) -> void:
	draw_rect(rect, Color("a65d38") if primary else Color("303c3d"), true)
	draw_rect(rect, Color("e8b65b") if primary else Color("76847b"), false, 2)
	draw_string(ui_font, rect.position+Vector2(8,rect.size.y/2+6), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x-16, 17 if primary else 14, Color("fff1d2"))

func _draw_settings() -> void:
	_draw_title_background()
	draw_rect(Rect2(300,105,680,550), Color("182226"),true)
	draw_rect(Rect2(300,105,680,5), Color("e0a64f"))
	draw_string(ui_font, Vector2(0,165), "AUDIO & GAME SETTINGS", HORIZONTAL_ALIGNMENT_CENTER, W, 34, Color("f4dbab"))
	_draw_audio_slider(250,"BACKGROUND MUSIC","music")
	_draw_audio_slider(320,"WEAPON / SHOOTING SFX","shooting")
	_draw_audio_slider(390,"EXPLOSION SFX","explosions")
	_draw_audio_slider(460,"ENVIRONMENT / MOVEMENT","environment")
	_button(Rect2(365,510,255,48), "MUTE: %s" % ("ON" if audio_muted else "OFF"), audio_muted)
	_button(Rect2(660,510,255,48), "SCREEN SHAKE: %s" % ("ON" if screen_shake_enabled else "OFF"), false)
	_button(Rect2(365,565,550,42), "TOUCH CONTROLS PREVIEW: %s" % ("ON" if touch_controls_preview else "OFF"), touch_controls_preview)
	_button(Rect2(445,615,390,38), "BACK", false)

func _draw_audio_slider(row_y: float, label: String, category: String) -> void:
	draw_string(ui_font, Vector2(365,row_y+20), label, HORIZONTAL_ALIGNMENT_LEFT, 260, 16, Color("d8e1d6"))
	var value: float = float(audio_levels[category])
	draw_rect(Rect2(640,row_y,260,20),Color("202a2e"),true)
	draw_rect(Rect2(644,row_y+4,252*value,12),Color("d5a54e"),true)
	draw_circle(Vector2(644+252*value,row_y+10),10,Color("fff0ce"))
	draw_string(ui_font,Vector2(920,row_y+17),"%d%%" % int(value*100),HORIZONTAL_ALIGNMENT_RIGHT,48,14,Color("e9ddc1"))

func _draw_lobby() -> void:
	_draw_title_background()
	draw_rect(Rect2(260,95,760,565),Color("172226"),true)
	draw_rect(Rect2(260,95,760,5),Color("e0a64f"))
	draw_string(ui_font,Vector2(0,145),"MULTIPLAYER OPERATIONS",HORIZONTAL_ALIGNMENT_CENTER,W,32,Color("f4dbab"))
	draw_string(ui_font,Vector2(0,185),"PRIVATE ENet ROOM  •  UDP %d  •  UP TO 8 PLAYERS" % room_port,HORIZONTAL_ALIGNMENT_CENTER,W,16,Color("bdc8be"))
	draw_string(ui_font,Vector2(445,255),"CALLSIGN",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("bac6bc"))
	draw_string(ui_font,Vector2(445,344),"HOST ADDRESS TO JOIN",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("bac6bc"))
	draw_rect(Rect2(360,390,560,140),Color("222e32"),true)
	draw_string(ui_font,Vector2(390,418),"CONNECTED OPERATORS  (%d / 8)" % maxi(1,room_players.size()),HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("f0e0be"))
	var player_index: int = 0
	for peer_key in room_players.keys():
		var operator_name: String = str(room_players[peer_key])
		var host_marker: String = "  • HOST" if str(peer_key) == "1" else ""
		var player_column: int = player_index / 4
		var player_row: int = player_index % 4
		draw_string(ui_font,Vector2(390+player_column*260,446+player_row*20),"-  %s%s" % [operator_name,host_marker],HORIZONTAL_ALIGNMENT_LEFT,250,14,Color("c9d5cc"))
		player_index += 1
	_button(Rect2(355,205,280,38), "MODE: %s" % ("BATTLE ROYALE" if match_mode == "battle_royale" else "CAMPAIGN CO-OP"), match_mode == "battle_royale")
	var mission_picker_label: String = "ARENA: WARZONE" if match_mode == "battle_royale" else "LEVEL %02d / %02d  •  %s" % [selected_level+1,LEVELS.size(),LEVELS[selected_level].name]
	_button(Rect2(645,205,280,38),mission_picker_label,false)
	_button(Rect2(355,535,270,55), "ROOM OPEN" if net_host else "CREATE ROOM", true)
	_button(Rect2(655,535,270,55), "CONNECTED" if net_active and not net_host else "JOIN ROOM", false)
	_button(Rect2(355,595,270,48), "START MATCH" if net_host else "HOST STARTS MATCH", net_host)
	_button(Rect2(655,595,270,48), "BACK / DISCONNECT", false)
	draw_string(ui_font,Vector2(215,685),net_status,HORIZONTAL_ALIGNMENT_CENTER,850,14,Color("e4ca8f"))

func _draw_connecting() -> void:
	_draw_title_background()
	_panel("CONNECTING TO ROOM")
	draw_string(ui_font,Vector2(370,280),net_status,HORIZONTAL_ALIGNMENT_CENTER,540,18,Color("d3dbd1"))
	_button(Rect2(445,520,390,55),"CANCEL",false)

