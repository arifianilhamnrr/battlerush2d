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
var ui_scale := 1.0
var ui_offset := Vector2.ZERO
var ui_mouse := Vector2.ZERO
var menu_time := 0.0
var finish_time := 0.0
var profile_stars := 0
var fullscreen_enabled := true
var shots_fired := 0
var shots_hit := 0
var damage_dealt := 0.0
var damage_taken := 0.0
var player_deaths := 0
var player_died := false
var lobby_tab := "browse"
var ui_notice := ""
var ui_notice_timer := 0.0
var last_control_screen := ""
var room_directory: RoomDirectory
var relay_peer: RelayMultiplayerPeer = null
var directory_url := ""
var room_list: Array = []
var room_list_status := ""
var selected_room: Dictionary = {}
var host_room_id := ""
var host_room_token := ""
var host_room_name := "Ranger Operation"
var host_public_address := ""
var host_public_port := 24567
var host_private := false
var host_join_code := ""
var heartbeat_timer := 0.0
var heartbeat_in_flight := false
var net_role := "player"
var match_running := false
var room_roles: Dictionary = {}
var spectator_target_id := 0
var spectator_players: Dictionary = {}
var reconnect_enabled := false
var reconnect_timer := 0.0
var reconnect_attempts := 0
var connect_timeout := 0.0
var last_join_address := ""
var last_join_port := 24567
var last_join_role := "auto"
var port_input: LineEdit
var room_name_input: LineEdit
var public_address_input: LineEdit
var public_port_input: LineEdit
var code_input: LineEdit
var directory_input: LineEdit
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
var net_status := "Create a room or join by room code."
var net_host := false
var net_active := false
var dedicated_server := false
var dedicated_transport := "enet"
var room_leader_id := 1
var dedicated_reregister_timer := 0.0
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
var touch_move_left := false
var touch_move_right := false
var move_touch_id := -1
var fire_touch_id := -1
var touch_aim_vector := Vector2.ZERO
var touch_aim_dir := Vector2.RIGHT
var touch_aim_active := false
var touch_jump := false
var touch_jump_pressed := false
var touch_jet := false
var touch_fire := false
var mouse_firing := false
var mouse_touch_active := false
var show_touch_controls := false
var touch_controls_preview := false
var gamepad_active := false
var active_joypad_id := 0
var gamepad_move := 0.0
var gamepad_aim_dir := Vector2.RIGHT
var gamepad_aim_active := false
var gamepad_jump_pressed := false
var gamepad_jet := false
var gamepad_fire := false
var ui_focus_index := 0
var ui_nav_cooldown := 0.0
var last_focus_context := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_configure_display()
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	var connected_pads: PackedInt32Array = Input.get_connected_joypads()
	if not connected_pads.is_empty(): active_joypad_id = connected_pads[0]
	audio_output_available = DisplayServer.get_name() != "headless"
	show_touch_controls = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	var font_resource: Font = load("res://assets/fonts/Rajdhani-SemiBold.ttf") as Font
	if font_resource != null: ui_font = font_resource
	corner_logo = load("res://assets/branding/ranger_logo.png") as Texture2D
	var profile := ConfigFile.new()
	profile.load("user://player_profile.cfg")
	battle_royale_rating = int(profile.get_value("ranked", "rating", 1000))
	unlocked_level = clampi(int(profile.get_value("campaign", "unlocked_level", 0)),0,LEVELS.size()-1)
	profile_stars = clampi(int(profile.get_value("campaign", "stars", unlocked_level)),0,LEVELS.size())
	username_input = LineEdit.new()
	username_input.position = Vector2(445, 262)
	username_input.size = Vector2(390, 42)
	username_input.placeholder_text = "CALLSIGN  (2-16 CHARACTERS)"
	username_input.text = _sanitize_callsign(str(profile.get_value("profile", "callsign", "Ranger")))
	username_input.max_length = 16
	_style_text_input(username_input)
	username_input.text_changed.connect(_on_callsign_changed)
	username_input.text_submitted.connect(func(_text): _save_profile())
	username_input.focus_exited.connect(_save_profile)
	add_child(username_input)
	address_input = LineEdit.new()
	address_input.position = Vector2(445, 350)
	address_input.size = Vector2(390, 42)
	address_input.placeholder_text = "ROOM CODE OR LAN IP"
	address_input.text = ""
	_style_text_input(address_input)
	add_child(address_input)
	port_input = _make_text_input("PORT (LAN UDP)","24567",5)
	room_name_input = _make_text_input("ROOM NAME","Ranger Operation",40)
	public_address_input = _make_text_input("PUBLIC ADDRESS","",120)
	public_port_input = _make_text_input("PUBLIC PORT","24567",5)
	code_input = _make_text_input("ROOM CODE (E.G. K7M-4P2)","",12)
	directory_input = _make_text_input("https://battlerush2d.projectar.web.id","",200)
	room_directory = RoomDirectory.new()
	add_child(room_directory)
	_load_online_config()
	directory_input.text = directory_url
	directory_input.text_submitted.connect(func(_text): _save_online_config())
	directory_input.focus_exited.connect(_save_online_config)
	_sync_control_positions()
	_apply_display_settings()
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
	_parse_dedicated_args()
	if dedicated_server:
		call_deferred("_start_dedicated_server")

func _style_text_input(input: LineEdit) -> void:
	input.add_theme_font_override("font", ui_font)
	input.add_theme_font_size_override("font_size", 16)
	input.add_theme_color_override("font_color", Color("f4ecd8"))
	input.add_theme_color_override("font_placeholder_color", Color("7d9289"))
	input.add_theme_color_override("caret_color", Color("f0c369"))
	input.add_theme_color_override("selection_color", Color("e0a64f", 0.35))
	var normal_box := StyleBoxFlat.new()
	normal_box.bg_color = Color("162226")
	normal_box.border_color = Color("475a54")
	normal_box.set_border_width_all(1)
	normal_box.set_corner_radius_all(3)
	normal_box.content_margin_left = 12
	normal_box.content_margin_right = 12
	normal_box.content_margin_top = 6
	normal_box.content_margin_bottom = 6
	var focus_box := normal_box.duplicate() as StyleBoxFlat
	focus_box.bg_color = Color("1b2a2f")
	focus_box.border_color = Color("e5b252")
	focus_box.set_border_width_all(2)
	input.add_theme_stylebox_override("normal", normal_box)
	input.add_theme_stylebox_override("focus", focus_box)

func _make_text_input(placeholder: String, default_text: String, max_length: int) -> LineEdit:
	var input := LineEdit.new()
	input.placeholder_text = placeholder
	input.text = default_text
	input.max_length = max_length
	_style_text_input(input)
	add_child(input)
	return input

func _load_online_config() -> void:
	var config := ConfigFile.new()
	directory_url = ""
	if config.load("user://online_config.cfg") == OK:
		directory_url = str(config.get_value("directory","url","")).strip_edges()
	if directory_url.is_empty() or directory_url.contains("43.134.27.173"):
		var bundled := ConfigFile.new()
		if bundled.load("res://online/online_config.cfg") == OK:
			directory_url = str(bundled.get_value("directory","url","")).strip_edges()
	if room_directory != null: room_directory.configure(directory_url)

func _parse_dedicated_args() -> void:
	for raw_arg in OS.get_cmdline_user_args():
		var arg: String = str(raw_arg).strip_edges()
		if arg == "--dedicated":
			dedicated_server = true
		elif arg.begins_with("--transport="):
			dedicated_transport = arg.substr(12).strip_edges().to_lower()
		elif arg.begins_with("--port="):
			room_port = clampi(int(arg.substr(7)), 1, 65535)
			host_public_port = room_port
		elif arg.begins_with("--public-port="):
			host_public_port = clampi(int(arg.substr(14)), 1, 65535)
		elif arg.begins_with("--public-address="):
			host_public_address = arg.substr(17).strip_edges()
		elif arg.begins_with("--name="):
			host_room_name = arg.substr(7).strip_edges()
		elif arg.begins_with("--mode="):
			var mode_arg: String = arg.substr(7).strip_edges().to_lower()
			match_mode = "battle_royale" if mode_arg == "battle_royale" else "campaign"
		elif arg.begins_with("--mission="):
			selected_level = clampi(int(arg.substr(10)), 0, LEVELS.size() - 1)
		elif arg.begins_with("--directory="):
			directory_url = arg.substr(12).strip_edges().trim_suffix("/")
			if room_directory != null: room_directory.configure(directory_url)

func _start_dedicated_server() -> void:
	_leave_network(false)
	var peer: MultiplayerPeer
	var result: Error
	if dedicated_transport == "ws":
		var ws_peer := WebSocketMultiplayerPeer.new()
		result = ws_peer.create_server(room_port, "127.0.0.1")
		peer = ws_peer
	else:
		var enet_peer := ENetMultiplayerPeer.new()
		result = enet_peer.create_server(room_port, 8)
		peer = enet_peer
	if result != OK:
		push_error("Dedicated server failed to bind %s port %d (%s)" % [dedicated_transport, room_port, error_string(result)])
		get_tree().quit(1)
		return
	multiplayer.multiplayer_peer = peer
	net_host = true
	net_active = true
	net_role = "dedicated"
	match_running = false
	reconnect_enabled = false
	room_leader_id = 0
	network_player_name = "DEDICATED"
	player.health = 0.0
	room_players.clear()
	room_roles.clear()
	remote_players.clear()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	screen = "lobby"
	lobby_tab = "room"
	net_status = "Dedicated server ready. Join and press START MATCH."
	print("DEDICATED_READY transport=%s port=%d name=%s mode=%s public=%s:%d dir=%s" % [dedicated_transport, room_port, host_room_name, match_mode, host_public_address, host_public_port, directory_url])
	if not host_public_address.is_empty() and room_directory != null and room_directory.is_configured():
		_register_host_room()

func _is_room_leader() -> bool:
	if net_host and not dedicated_server: return true
	return net_active and not net_host and room_leader_id > 0 and room_leader_id == multiplayer.get_unique_id()

func _refresh_room_leader() -> void:
	if not dedicated_server:
		room_leader_id = 1
		return
	if room_leader_id > 0 and str(room_roles.get(str(room_leader_id), "")) == "player":
		return
	room_leader_id = 0
	for key in room_roles.keys():
		if str(room_roles[key]) == "player":
			room_leader_id = int(key)
			return

func _save_online_config() -> void:
	directory_url = directory_input.text.strip_edges().trim_suffix("/")
	if room_directory != null: room_directory.configure(directory_url)
	var config := ConfigFile.new()
	config.set_value("directory","url",directory_url)
	config.save("user://online_config.cfg")
	room_list_status = "Directory URL saved." if not directory_url.is_empty() else "Directory URL cleared."
	_refresh_room_list()

func _sanitize_room_code(value: String) -> String:
	var allowed: String = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
	var output: String = ""
	for i in value.length():
		var character: String = value.substr(i,1).to_upper()
		if allowed.contains(character): output += character
		if output.length() >= 12: break
	return output

func _is_probable_room_code(value: String) -> bool:
	var trimmed: String = value.strip_edges()
	if trimmed.is_empty(): return false
	if trimmed.contains(".") or trimmed.contains(":") or trimmed.contains("/"): return false
	var cleaned: String = _sanitize_room_code(trimmed)
	return cleaned.length() == 6

func _relay_ws_url() -> String:
	var base: String = directory_url.strip_edges().trim_suffix("/")
	if base.is_empty():
		base = "https://battlerush2d.projectar.web.id"
	if base.begins_with("https://"):
		return "wss://" + base.substr(8) + "/ws"
	if base.begins_with("http://"):
		return "ws://" + base.substr(7) + "/ws"
	if base.begins_with("wss://") or base.begins_with("ws://"):
		return base if base.ends_with("/ws") else base + "/ws"
	return "wss://" + base + "/ws"

func _sync_relay_room_meta() -> void:
	if relay_peer == null or not net_host: return
	relay_peer.update_room_meta({
		"name": host_room_name,
		"mode": match_mode,
		"mission": selected_level,
		"is_private": host_private,
		"players": _active_player_count(),
		"spectators": maxi(0, room_players.size() - _active_player_count()),
		"state": "PLAYING" if match_running else "WAITING"
	})

func _refresh_room_list() -> void:
	if room_directory == null: return
	if not room_directory.is_configured():
		room_list = []
		room_list_status = "Online relay server is not configured."
		queue_redraw()
		return
	room_list_status = "Refreshing public rooms..."
	queue_redraw()
	var result: Dictionary = await room_directory.fetch_rooms()
	if result.get("ok",false):
		room_list = result.get("rooms",[])
		if not (room_list is Array): room_list = []
		if not selected_room.is_empty():
			var sel_id: String = str(selected_room.get("id",""))
			var still_exists: bool = false
			for item in room_list:
				if str(item.get("id","")) == sel_id:
					selected_room = item
					still_exists = true
					break
			if not still_exists:
				selected_room = {}
		room_list_status = "%d public room%s online." % [room_list.size(),"" if room_list.size() == 1 else "s"]
	else:
		room_list = []
		selected_room = {}
		room_list_status = "Server unavailable: %s" % str(result.get("error","unknown error"))
	queue_redraw()

func _join_selected_room() -> void:
	if selected_room.is_empty():
		net_status = "Select a room first."
		_notify(net_status)
		return
	_join_room_entry(selected_room)

func _join_room_entry(room: Dictionary) -> void:
	var code: String = str(room.get("code", room.get("id", ""))).strip_edges()
	if not code.is_empty():
		_join_relay_code(code, "player")
		return
	var address: String = str(room.get("address","")).strip_edges()
	var port: int = int(room.get("port",room_port))
	if address.is_empty():
		net_status = "That room has no join code."
		_notify(net_status)
		return
	_client_join_room(address,port,"player")

func _join_by_code() -> void:
	var raw: String = code_input.text.strip_edges() if code_input != null else ""
	var code: String = _sanitize_room_code(raw)
	if code.length() < 4:
		net_status = "Enter a 6-character room code."
		_notify(net_status)
		return
	_join_relay_code(code, "player")

func _view_size() -> Vector2:
	return get_viewport().get_visible_rect().size

func _refresh_ui_metrics() -> void:
	var view: Vector2 = _view_size()
	ui_scale = clampf(minf(view.x/W, view.y/H),0.5,4.0)
	ui_offset = (view - Vector2(W,H)*ui_scale)*0.5
	ui_mouse = (get_viewport().get_mouse_position()-ui_offset)/ui_scale

func _view_origin() -> Vector2:
	# The design canvas stays centered while the world fills the extra space.
	return ui_offset

func _ui_point(point: Vector2) -> Vector2:
	return (point-ui_offset)/ui_scale

func _aim_point(point: Vector2) -> Vector2:
	return Vector2(point.x, (point.y-ui_offset.y)/ui_scale)

func _full_ui_rect() -> Rect2:
	return Rect2(-ui_offset / ui_scale, _view_size() / ui_scale)

func _place_control(control: LineEdit, design_position: Vector2, design_size: Vector2) -> void:
	if control == null: return
	control.position = ui_offset+design_position*ui_scale
	control.size = design_size*ui_scale
	control.add_theme_font_size_override("font_size",maxi(12,int(16*ui_scale)))

func _sync_control_positions() -> void:
	_refresh_ui_metrics()
	var host_tab: bool = screen == "lobby" and lobby_tab == "host"
	var browse_tab: bool = screen == "lobby" and lobby_tab == "browse"
	var direct_tab: bool = screen == "lobby" and lobby_tab == "direct"
	if screen == "settings":
		_place_control(username_input,Vector2(600,530),Vector2(360,38))
	elif host_tab:
		_place_control(username_input,Vector2(420,212),Vector2(740,40))
		_place_control(room_name_input,Vector2(420,270),Vector2(740,40))
	elif browse_tab:
		_place_control(code_input,Vector2(838,482),Vector2(330,38))
	elif direct_tab:
		_place_control(address_input,Vector2(390,276),Vector2(500,38))
		_place_control(port_input,Vector2(390,348),Vector2(220,38))

func _on_viewport_size_changed() -> void:
	_refresh_ui_metrics()
	_sync_control_positions()
	queue_redraw()

func _configure_display() -> void:
	if DisplayServer.get_name() == "headless": return
	if OS.has_feature("mobile"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE)
	else:
		DisplayServer.window_set_min_size(Vector2i(960,540))

func _apply_display_settings() -> void:
	if DisplayServer.get_name() == "headless": return
	if OS.has_feature("mobile"): return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen_enabled else DisplayServer.WINDOW_MODE_WINDOWED)
	if not fullscreen_enabled: DisplayServer.window_set_min_size(Vector2i(960,540))

func _toggle_fullscreen() -> void:
	if DisplayServer.get_name() == "headless": return
	fullscreen_enabled = not fullscreen_enabled
	_apply_display_settings()
	_save_audio_settings()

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
	menu_time += delta
	if screen in ["victory","gameover"]: finish_time += delta
	if ui_notice_timer > 0.0: ui_notice_timer = maxf(0.0,ui_notice_timer-delta)
	_poll_gamepad(delta)
	_update_overlay_visibility()
	if screen == "victory": victory_elapsed += delta
	if screen == "playing": level_transition_alpha = maxf(0.0,level_transition_alpha-delta*1.8)
	if reconnect_timer > 0.0:
		reconnect_timer = maxf(0.0,reconnect_timer-delta)
		if reconnect_timer == 0.0: _attempt_reconnect()
	if screen == "connecting" and net_active and connect_timeout > 0.0:
		connect_timeout = maxf(0.0,connect_timeout-delta)
		if connect_timeout == 0.0: _handle_connection_lost("Connection timed out.")
	if net_host and not host_room_id.is_empty():
		heartbeat_timer += delta
		if heartbeat_timer >= 20.0:
			heartbeat_timer = 0.0
			_send_host_heartbeat()
	elif dedicated_server and net_host and host_room_id.is_empty() and not host_public_address.is_empty() and room_directory != null and room_directory.is_configured():
		dedicated_reregister_timer += delta
		if dedicated_reregister_timer >= 10.0:
			dedicated_reregister_timer = 0.0
			_register_host_room()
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
				if multiplayer.has_multiplayer_peer(): _rpc_receive_snapshot.rpc(var_to_bytes(_make_network_snapshot()).compress(FileAccess.COMPRESSION_ZSTD))
		else:
			if screen == "playing":
				if net_role == "spectator":
					camera_x = lerpf(camera_x,_camera_target_for(_spectator_focus_x()),1.0-exp(-6.0*delta))
				else:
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

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_back_action()

func _handle_back_action() -> void:
	if screen == "playing":
		_clear_gameplay_inputs()
		local_paused = net_active and not net_host
		screen = "pause"
		if local_paused and multiplayer.has_multiplayer_peer():
			server_submit_input.rpc_id(1,{"move":0.0,"jet":false,"jump":false,"fire":false,"reload":false,"weapon":weapon,"aim":Vector2(player.facing,0)})
	elif screen == "pause" and (not net_active or net_host or local_paused):
		if net_active and not net_host and not local_paused:
			net_status = "The host controls shared pause."
		else:
			local_paused = false
			screen = "playing"
	elif screen == "settings":
		_save_profile()
		screen = settings_return_screen
	elif screen in ["lobby", "connecting"]:
		if net_active: _leave_network()
		else: screen = "menu"

func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if dedicated_server: return
	if connected:
		active_joypad_id = device
		var joy_name: String = Input.get_joy_name(device).strip_edges()
		_notify("Controller connected: %s" % (joy_name if not joy_name.is_empty() else "Gamepad"))
	else:
		var remaining: PackedInt32Array = Input.get_connected_joypads()
		if remaining.is_empty():
			gamepad_active = false
			gamepad_move = 0.0
			gamepad_fire = false
			gamepad_jet = false
			_notify("Controller disconnected.")
		else:
			active_joypad_id = remaining[0]

func _should_draw_touch_controls() -> bool:
	return touch_controls_preview or (show_touch_controls and not gamepad_active)

func _focusable_rects_for_screen() -> Array[Rect2]:
	var items: Array[Rect2] = []
	if screen == "menu":
		for i in 4: items.append(_menu_button_rect(i))
	elif screen == "pause":
		for i in 4: items.append(_pause_button_rect(i))
	elif screen == "connecting":
		items.append(_connecting_cancel_rect())
	elif screen == "victory":
		var count: int = 2 if match_mode == "battle_royale" else 3
		for i in count: items.append(_finish_button_rect(i, count))
	elif screen == "gameover":
		for i in 2: items.append(_finish_button_rect(i, 2))
	elif screen == "settings":
		for i in 4: items.append(_settings_slider_hit_rect(i))
		items.append(_settings_toggle_rect(0, 0))
		items.append(_settings_toggle_rect(1, 0))
		items.append(_settings_toggle_rect(0, 1))
		items.append(_settings_toggle_rect(1, 1))
		items.append(_settings_back_rect())
	elif screen == "lobby":
		if lobby_tab == "browse":
			for i in mini(room_list.size(), 5): items.append(_room_card_rect(i))
			items.append(Rect2(838,430,330,40))
			items.append(Rect2(838,530,330,40))
			items.append(Rect2(838,580,330,40))
			items.append(_lobby_back_rect())
		elif lobby_tab == "host":
			items.append(_host_option_rect(0))
			items.append(_host_option_rect(1))
			items.append(_host_option_rect(2))
			if net_host:
				items.append(Rect2(270,492,350,48))
				items.append(Rect2(660,492,350,48))
			else:
				items.append(Rect2(390,492,500,48))
			items.append(_lobby_back_rect())
		elif lobby_tab == "direct":
			items.append(Rect2(390,442,242,44))
			items.append(Rect2(648,442,242,44))
			items.append(Rect2(390,502,500,44))
			items.append(_lobby_back_rect())
		else:
			if not net_active:
				items.append(Rect2(490,392,300,46))
			else:
				if not host_join_code.is_empty():
					items.append(_room_copy_code_rect())
				if _is_room_leader():
					items.append(_lobby_action_rect(0))
					items.append(_lobby_action_rect(1))
					items.append(_lobby_action_rect(2))
					items.append(Rect2(832,548,348,44))
				else:
					items.append(_lobby_action_rect(2))
			items.append(_lobby_back_rect())
	return items

func _sync_ui_focus_context() -> Array[Rect2]:
	var ctx: String = "%s|%s|%s|%d" % [screen, lobby_tab, str(net_active), room_list.size()]
	var items: Array[Rect2] = _focusable_rects_for_screen()
	if ctx != last_focus_context:
		last_focus_context = ctx
		ui_focus_index = clampi(ui_focus_index, 0, maxi(0, items.size() - 1))
	elif not items.is_empty():
		ui_focus_index = clampi(ui_focus_index, 0, items.size() - 1)
	return items

func _move_ui_focus(step: int) -> void:
	var items: Array[Rect2] = _sync_ui_focus_context()
	if items.is_empty(): return
	ui_focus_index = posmod(ui_focus_index + step, items.size())
	ui_mouse = items[ui_focus_index].get_center()

func _handle_ui_horizontal(dir: int) -> void:
	var items: Array[Rect2] = _sync_ui_focus_context()
	if items.is_empty(): return
	if screen == "settings" and ui_focus_index >= 0 and ui_focus_index < 4:
		var categories: Array[String] = ["music", "shooting", "explosions", "environment"]
		var cat: String = categories[ui_focus_index]
		_set_audio_level(cat, float(audio_levels[cat]) + float(dir) * 0.05)
		return
	_move_ui_focus(dir)

func _activate_ui_focus() -> void:
	var items: Array[Rect2] = _sync_ui_focus_context()
	if items.is_empty(): return
	var rect: Rect2 = items[clampi(ui_focus_index, 0, items.size() - 1)]
	if screen == "settings" and ui_focus_index >= 0 and ui_focus_index < 4:
		_handle_ui_horizontal(1)
		return
	_handle_click(rect.get_center())

func _cycle_lobby_tab(step: int) -> void:
	if screen != "lobby": return
	var tabs: Array[String] = ["browse", "host", "direct", "room"]
	var idx: int = tabs.find(lobby_tab)
	if idx < 0: idx = 0
	lobby_tab = tabs[posmod(idx + step, tabs.size())]
	ui_focus_index = 0
	if lobby_tab == "browse": _refresh_room_list()
	elif lobby_tab == "room" and not net_active: net_status = "Not connected. Create or join a room first."

func _poll_gamepad(delta: float) -> void:
	if dedicated_server: return
	if ui_nav_cooldown > 0.0:
		ui_nav_cooldown = maxf(0.0, ui_nav_cooldown - delta)
	var pads: PackedInt32Array = Input.get_connected_joypads()
	if pads.is_empty():
		gamepad_move = 0.0
		gamepad_fire = false
		gamepad_jet = false
		return
	var dev: int = active_joypad_id if pads.has(active_joypad_id) else pads[0]
	var lx: float = Input.get_joy_axis(dev, JOY_AXIS_LEFT_X)
	var ly: float = Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y)
	var rx: float = Input.get_joy_axis(dev, JOY_AXIS_RIGHT_X)
	var ry: float = Input.get_joy_axis(dev, JOY_AXIS_RIGHT_Y)
	var lt: float = Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_LEFT)
	var rt: float = Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_RIGHT)
	var dpad_x: float = float(int(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_RIGHT)) - int(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_LEFT)))
	var btn_fire: bool = Input.is_joy_button_pressed(dev, JOY_BUTTON_X)
	var btn_jet: bool = Input.is_joy_button_pressed(dev, JOY_BUTTON_B)
	if absf(lx) > 0.30 or absf(ly) > 0.30 or absf(rx) > 0.30 or absf(ry) > 0.30 or lt > 0.35 or rt > 0.35:
		gamepad_active = true
		active_joypad_id = dev
	if screen == "playing":
		if absf(dpad_x) > 0.1:
			gamepad_move = dpad_x
		elif absf(lx) > 0.24:
			gamepad_move = clampf(lx, -1.0, 1.0)
		else:
			gamepad_move = 0.0
		var rvec := Vector2(rx, ry)
		if rvec.length() > 0.24:
			gamepad_aim_dir = rvec.normalized()
			gamepad_aim_active = true
		elif absf(gamepad_move) > 0.1 and not gamepad_fire:
			gamepad_aim_active = false
		gamepad_fire = (rt > 0.35) or btn_fire
		gamepad_jet = (lt > 0.35) or btn_jet
	else:
		gamepad_move = 0.0
		gamepad_fire = false
		gamepad_jet = false
		if gamepad_active:
			var items: Array[Rect2] = _sync_ui_focus_context()
			if not items.is_empty():
				ui_mouse = items[ui_focus_index].get_center()
			if ui_nav_cooldown <= 0.0:
				if ly > 0.55:
					_move_ui_focus(1)
					ui_nav_cooldown = 0.18
				elif ly < -0.55:
					_move_ui_focus(-1)
					ui_nav_cooldown = 0.18
				elif lx > 0.55:
					_handle_ui_horizontal(1)
					ui_nav_cooldown = 0.16
				elif lx < -0.55:
					_handle_ui_horizontal(-1)
					ui_nav_cooldown = 0.16

func _clear_gameplay_inputs() -> void:
	pending_touch.clear()
	move_touch_id = -1
	fire_touch_id = -1
	touch_move = 0.0
	touch_move_left = false
	touch_move_right = false
	touch_aim_vector = Vector2.ZERO
	touch_jump = false
	touch_jump_pressed = false
	touch_jet = false
	touch_fire = false
	gamepad_move = 0.0
	gamepad_jump_pressed = false
	gamepad_jet = false
	gamepad_fire = false
	mouse_firing = false
	mouse_touch_active = false

func _handle_touch_press(touch_id: int, touch_ui: Vector2) -> bool:
	if _hud_pause_button_rect().has_point(touch_ui):
		_clear_gameplay_inputs()
		local_paused = net_active and not net_host
		screen = "pause"
		return true
	var control_name: String = _touch_button_at(touch_ui)
	if control_name == "weapon":
		weapon = posmod(weapon+1,WEAPON_NAMES.size())
		return true
	if control_name == "reload":
		if net_active and not net_host: _send_network_input_edge_reload()
		else: _reload()
		return true
	if control_name in ["left", "right"]:
		move_touch_id = touch_id
		pending_touch[touch_id] = touch_ui
		_update_touch_controls()
		return true
	if control_name == "fire":
		fire_touch_id = touch_id
		pending_touch[touch_id] = touch_ui
		_update_touch_controls()
		return true
	if control_name == "jump":
		touch_jump_pressed = true
		network_jump_pressed = true
		pending_touch[touch_id] = touch_ui
		_update_touch_controls()
		return true
	if control_name == "jet":
		pending_touch[touch_id] = touch_ui
		_update_touch_controls()
		return true
	return false

func _handle_touch_release(touch_id: int) -> void:
	pending_touch.erase(touch_id)
	if move_touch_id == touch_id: move_touch_id = -1
	if fire_touch_id == touch_id:
		fire_touch_id = -1
		touch_aim_vector = Vector2.ZERO
	_update_touch_controls()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		_toggle_fullscreen()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if screen == "playing":
			match event.keycode:
				KEY_ESCAPE:
					_handle_back_action()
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
		elif event.keycode == KEY_ESCAPE:
			_handle_back_action()
	if event is InputEventJoypadMotion:
		if absf(event.axis_value) > 0.35:
			gamepad_active = true
			active_joypad_id = event.device
	if event is InputEventJoypadButton and event.pressed:
		gamepad_active = true
		active_joypad_id = event.device
		if screen == "playing":
			match event.button_index:
				JOY_BUTTON_A:
					gamepad_jump_pressed = true
					network_jump_pressed = true
				JOY_BUTTON_Y:
					if net_active and not net_host: _send_network_input_edge_reload()
					else: _reload()
				JOY_BUTTON_LEFT_SHOULDER:
					weapon = posmod(weapon - 1, WEAPON_NAMES.size())
				JOY_BUTTON_RIGHT_SHOULDER:
					weapon = posmod(weapon + 1, WEAPON_NAMES.size())
				JOY_BUTTON_START, JOY_BUTTON_BACK:
					_handle_back_action()
		else:
			match event.button_index:
				JOY_BUTTON_DPAD_UP: _move_ui_focus(-1)
				JOY_BUTTON_DPAD_DOWN: _move_ui_focus(1)
				JOY_BUTTON_DPAD_LEFT: _handle_ui_horizontal(-1)
				JOY_BUTTON_DPAD_RIGHT: _handle_ui_horizontal(1)
				JOY_BUTTON_LEFT_SHOULDER: _cycle_lobby_tab(-1)
				JOY_BUTTON_RIGHT_SHOULDER: _cycle_lobby_tab(1)
				JOY_BUTTON_A: _activate_ui_focus()
				JOY_BUTTON_B, JOY_BUTTON_BACK: _handle_back_action()
				JOY_BUTTON_START:
					if screen == "pause": _handle_back_action()
					else: _activate_ui_focus()
	if event is InputEventMouseButton:
		# Ignore touch-emulated mouse events so touching movement/UI never misfires the weapon.
		if event.device == InputEvent.DEVICE_ID_EMULATION: return
		gamepad_active = false
		var mouse_ui: Vector2 = _ui_point(event.position)
		if not _should_draw_touch_controls():
			last_mouse = _aim_point(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if screen == "playing":
					if _hud_pause_button_rect().has_point(mouse_ui):
						_clear_gameplay_inputs()
						local_paused = net_active and not net_host
						screen = "pause"
					elif _should_draw_touch_controls():
						if _handle_touch_press(-99, mouse_ui):
							mouse_touch_active = true
						mouse_firing = false
					else:
						var clicked_slot: int = _weapon_slot_at(mouse_ui)
						if clicked_slot >= 0:
							weapon = clicked_slot
							mouse_firing = false
						else:
							mouse_firing = true
							if not net_active or net_host: _shoot(false)
				else:
					_handle_click(mouse_ui)
			else:
				mouse_firing = false
				if mouse_touch_active:
					mouse_touch_active = false
					_handle_touch_release(-99)
		elif event.pressed and screen == "playing" and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			weapon = posmod(weapon + 1, WEAPON_NAMES.size())
		elif event.pressed and screen == "playing" and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			weapon = posmod(weapon - 1, WEAPON_NAMES.size())
	if event is InputEventScreenTouch:
		gamepad_active = false
		var touch_ui: Vector2 = _ui_point(event.position)
		if screen == "playing":
			if event.pressed:
				_handle_touch_press(int(event.index), touch_ui)
			else:
				_handle_touch_release(int(event.index))
		elif event.pressed:
			_handle_click(touch_ui)
	if event is InputEventScreenDrag:
		var drag_ui: Vector2 = _ui_point(event.position)
		if screen == "playing":
			if pending_touch.has(int(event.index)):
				pending_touch[int(event.index)] = drag_ui
				_update_touch_controls()
		elif screen == "settings":
			_handle_click(drag_ui)
	if event is InputEventMouseMotion:
		if event.device == InputEvent.DEVICE_ID_EMULATION: return
		var motion_ui: Vector2 = _ui_point(event.position)
		if mouse_touch_active and screen == "playing":
			if pending_touch.has(-99):
				pending_touch[-99] = motion_ui
				_update_touch_controls()
		elif not _should_draw_touch_controls():
			last_mouse = _aim_point(event.position)
		if screen == "settings" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_handle_click(motion_ui)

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
	if config.load("user://battlerush_settings.cfg") == OK:
		for category in ["music", "shooting", "explosions", "environment"]:
			audio_levels[category] = clampf(float(config.get_value("audio",category,audio_levels[category])),0.0,1.0)
		audio_muted = bool(config.get_value("audio","muted",false))
		fullscreen_enabled = bool(config.get_value("display","fullscreen",true))
		screen_shake_enabled = bool(config.get_value("display","screen_shake",true))
		touch_controls_preview = bool(config.get_value("display","touch_preview",false))
	show_touch_controls = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or touch_controls_preview
	_apply_display_settings()

func _save_audio_settings() -> void:
	var config := ConfigFile.new()
	config.load("user://battlerush_settings.cfg")
	for category in ["music", "shooting", "explosions", "environment"]:
		config.set_value("audio",category,audio_levels[category])
	config.set_value("audio","muted",audio_muted)
	config.set_value("display","fullscreen",fullscreen_enabled)
	config.set_value("display","screen_shake",screen_shake_enabled)
	config.set_value("display","touch_preview",touch_controls_preview)
	config.save("user://battlerush_settings.cfg")
	if music_player != null: music_player.volume_db = _volume_db("music",0.0)
	if ambience_player != null: ambience_player.volume_db = _volume_db("environment",0.0)

func _update_overlay_visibility() -> void:
	var host_tab: bool = screen == "lobby" and lobby_tab == "host"
	var browse_tab: bool = screen == "lobby" and lobby_tab == "browse"
	var direct_tab: bool = screen == "lobby" and lobby_tab == "direct"
	if username_input != null:
		username_input.visible = screen == "settings" or host_tab
		address_input.visible = direct_tab
		port_input.visible = direct_tab
		room_name_input.visible = host_tab
		public_address_input.visible = false
		public_port_input.visible = false
		code_input.visible = browse_tab
		code_input.placeholder_text = "ROOM CODE (E.G. K7M-4P2)"
		directory_input.visible = false
	if last_control_screen != screen+"|"+lobby_tab:
		last_control_screen = screen+"|"+lobby_tab
		_sync_control_positions()

func _update_touch_controls() -> void:
	touch_move = 0.0
	touch_move_left = false
	touch_move_right = false
	touch_jump = false
	touch_jet = false
	touch_fire = false
	var layout: Dictionary = _touch_layout()
	var left_rect: Rect2 = layout["left"]
	var right_rect: Rect2 = layout["right"]
	var move_zone := Rect2(left_rect.position.x - 28.0, left_rect.position.y - 28.0, right_rect.end.x - left_rect.position.x + 56.0, left_rect.size.y + 56.0)
	var move_mid_x: float = (left_rect.end.x + right_rect.position.x) * 0.5
	for touch_id in pending_touch.keys():
		var tid: int = int(touch_id)
		var point: Vector2 = pending_touch[touch_id]
		if tid == move_touch_id:
			if move_zone.has_point(point):
				if point.x < move_mid_x:
					touch_move_left = true
					touch_move = -1.0
				else:
					touch_move_right = true
					touch_move = 1.0
		elif tid == fire_touch_id:
			touch_fire = true
			var fire_center: Vector2 = layout["fire"]
			var delta_vec: Vector2 = point - fire_center
			var clamped_vec: Vector2 = delta_vec.limit_length(44.0)
			touch_aim_vector = clamped_vec / 44.0
			if delta_vec.length() > 7.0:
				touch_aim_dir = delta_vec.normalized()
				touch_aim_active = true
		else:
			var btn: String = _touch_button_at(point)
			if btn == "jump": touch_jump = true
			elif btn == "jet": touch_jet = true
	if not touch_fire:
		touch_aim_vector = Vector2.ZERO
		if touch_move != 0.0:
			touch_aim_active = false

func _touch_layout() -> Dictionary:
	return {
		"left":Rect2(56.0,576.0,92.0,92.0),
		"right":Rect2(164.0,576.0,92.0,92.0),
		"weapon":Vector2(746.0,630.0),
		"reload":Vector2(842.0,630.0),
		"fire":Vector2(1056.0,600.0),
		"jump":Vector2(1194.0,624.0),
		"jet":Vector2(1194.0,512.0)
	}

func _touch_button_at(point: Vector2) -> String:
	var layout: Dictionary = _touch_layout()
	if (layout["left"] as Rect2).grow(6.0).has_point(point): return "left"
	if (layout["right"] as Rect2).grow(6.0).has_point(point): return "right"
	if point.distance_to(layout["fire"]) <= 74.0: return "fire"
	if point.distance_to(layout["jump"]) <= 50.0: return "jump"
	if point.distance_to(layout["jet"]) <= 50.0: return "jet"
	if point.distance_to(layout["weapon"]) <= 44.0: return "weapon"
	if point.distance_to(layout["reload"]) <= 44.0: return "reload"
	return ""

func _current_aim_direction(player_pos: Vector2, keyboard_aim: bool = false) -> Vector2:
	if keyboard_aim:
		var kb := Vector2(float(player["facing"]), 0.0)
		if Input.is_key_pressed(KEY_UP): kb.y = -0.65
		elif Input.is_key_pressed(KEY_DOWN): kb.y = 0.65
		return kb.normalized()
	if gamepad_active:
		if gamepad_aim_active and gamepad_aim_dir.length() > 0.1:
			return gamepad_aim_dir.normalized()
		return Vector2(float(player["facing"]), 0.0)
	if _should_draw_touch_controls():
		if touch_fire and touch_aim_vector.length() > 0.14:
			return touch_aim_vector.normalized()
		if touch_aim_active and touch_aim_dir.length() > 0.1:
			return touch_aim_dir.normalized()
		return Vector2(float(player["facing"]), 0.0)
	var aim: Vector2 = last_mouse + Vector2(camera_x, 0.0) - player_pos + Vector2(0.0, 13.0)
	if aim.length() < 5.0:
		return Vector2(float(player["facing"]), 0.0)
	return aim.normalized()

func _random_join_code() -> String:
	var alphabet := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var code := ""
	for i in 5: code += alphabet[randi() % alphabet.length()]
	return code

func _active_player_count() -> int:
	var count: int = 0
	for role in room_roles.values():
		if str(role) == "player": count += 1
	return count

func _player_keys() -> Array:
	var keys: Array = []
	for key in room_roles.keys():
		if str(room_roles[key]) == "player": keys.append(key)
	return keys

func _host_create_room() -> void:
	var room_name: String = room_name_input.text.strip_edges() if room_name_input != null else "Ranger Operation"
	if room_name.length() < 2: room_name = "Ranger Operation"
	host_room_name = room_name
	_leave_network(false)
	var peer := RelayMultiplayerPeer.new()
	var ws_url: String = _relay_ws_url()
	network_player_name = _callsign()
	var result: Error = peer.create_room(ws_url, {
		"name": host_room_name,
		"host_name": network_player_name,
		"mode": match_mode,
		"mission": selected_level,
		"is_private": host_private,
		"max_players": 8,
		"max_peers": 12
	})
	if result != OK:
		net_status = "Could not connect to online server (%s)." % error_string(result)
		_notify(net_status)
		screen = "lobby"
		return
	relay_peer = peer
	peer.relay_room_created.connect(_on_relay_room_created)
	peer.relay_error.connect(_on_relay_error)
	peer.relay_closed.connect(_on_relay_closed)
	multiplayer.multiplayer_peer = peer
	net_host = true
	net_active = true
	net_role = "host"
	match_running = false
	reconnect_enabled = false
	room_leader_id = 1
	host_join_code = ""
	host_room_id = ""
	host_room_token = ""
	room_players = {"1": network_player_name}
	room_roles = {"1": "player"}
	remote_players.clear()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	screen = "connecting"
	connect_timeout = 10.0
	net_status = "Creating online room..."

func _join_relay_code(raw_code: String, role: String = "player", is_reconnect: bool = false) -> void:
	var clean_code: String = _sanitize_room_code(raw_code)
	if clean_code.length() < 4:
		net_status = "Enter a valid 6-character room code."
		_notify(net_status)
		return
	var formatted: String = clean_code if clean_code.length() != 6 else "%s-%s" % [clean_code.substr(0, 3), clean_code.substr(3, 3)]
	var previous_attempts: int = reconnect_attempts
	_leave_network(false)
	var peer := RelayMultiplayerPeer.new()
	var ws_url: String = _relay_ws_url()
	var result: Error = peer.join_room(ws_url, clean_code)
	if result != OK:
		net_status = "Could not connect to online server (%s)." % error_string(result)
		_notify(net_status)
		screen = "lobby"
		return
	relay_peer = peer
	peer.relay_room_joined.connect(_on_relay_room_joined)
	peer.relay_error.connect(_on_relay_error)
	peer.relay_closed.connect(_on_relay_closed)
	multiplayer.multiplayer_peer = peer
	net_host = false
	net_active = true
	net_role = role
	match_running = false
	host_join_code = formatted
	host_room_id = formatted
	last_join_address = clean_code
	last_join_port = 443
	last_join_role = role
	reconnect_enabled = false
	reconnect_attempts = previous_attempts if is_reconnect else 0
	network_player_name = _callsign()
	net_status = "Joining room %s..." % formatted
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	screen = "connecting"
	reconnect_timer = 0.0
	connect_timeout = 10.0

func _on_relay_room_created(code: String) -> void:
	host_join_code = code
	host_room_id = code
	connect_timeout = 0.0
	screen = "lobby"
	lobby_tab = "room"
	net_status = "Room ready! Share code %s" % code
	_notify("Room created: %s" % code)
	_sync_relay_room_meta()

func _on_relay_room_joined(code: String, _peer_id: int) -> void:
	host_join_code = code
	host_room_id = code
	connect_timeout = 0.0
	net_status = "Connected to room %s." % code

func _on_relay_error(message: String) -> void:
	reconnect_enabled = false
	_leave_network(false)
	screen = "lobby"
	net_status = message
	room_list_status = message
	_notify(message)

func _on_relay_closed(reason: String) -> void:
	reconnect_enabled = false
	_leave_network(false)
	screen = "lobby"
	lobby_tab = "browse"
	net_status = reason
	_notify(reason)
	_refresh_room_list()

func _register_host_room() -> void:
	if not net_host or room_directory == null or not room_directory.is_configured(): return
	var result: Dictionary = await room_directory.register_room({
		"name":host_room_name,
		"host_name":network_player_name,
		"address":host_public_address,
		"port":host_public_port,
		"mode":match_mode,
		"mission":selected_level,
		"players":_active_player_count(),
		"max_players":8,
		"is_private":host_private,
		"join_code":host_join_code
	})
	if result.get("ok",false):
		host_room_id = str(result.get("id",""))
		host_room_token = str(result.get("token",""))
		net_status = "Room listed online as %s." % host_room_id
		_notify("Room published to the directory.")
		_send_host_heartbeat()
	else:
		net_status = "Room open, but directory listing failed: %s" % str(result.get("error","unknown error"))
		_notify(net_status)

func _send_host_heartbeat() -> void:
	if relay_peer != null:
		_sync_relay_room_meta()
		return
	if not net_host or host_room_id.is_empty() or host_room_token.is_empty() or heartbeat_in_flight or room_directory == null: return
	heartbeat_in_flight = true
	var result: Dictionary = await room_directory.heartbeat(host_room_id,host_room_token,{
		"players":_active_player_count(),
		"mode":match_mode,
		"mission":selected_level
	})
	heartbeat_in_flight = false
	if not result.get("ok",false):
		host_room_id = ""
		host_room_token = ""
		net_status = "Directory listing expired. Restart the room to relist."

func _remove_host_room() -> void:
	if host_room_id.is_empty() or host_room_token.is_empty() or room_directory == null: return
	var room_id: String = host_room_id
	var token: String = host_room_token
	host_room_id = ""
	host_room_token = ""
	await room_directory.remove_room(room_id,token)

func _client_join_room(address_override: String = "", port_override: int = -1, role: String = "auto") -> void:
	var address: String = address_override.strip_edges()
	if address.is_empty() and address_input != null: address = address_input.text.strip_edges()
	var port: int = port_override
	if port <= 0 and port_input != null and port_input.text.is_valid_int(): port = int(port_input.text)
	if port <= 0: port = room_port
	if address.is_empty():
		net_status = "Enter a 6-character room code or a LAN IP address."
		_notify(net_status)
		return
	if _is_probable_room_code(address):
		_join_relay_code(address, role)
		return
	_connect_to(address,port,role,false)

func _close_multiplayer_peer() -> void:
	if relay_peer != null:
		if relay_peer.relay_room_created.is_connected(_on_relay_room_created): relay_peer.relay_room_created.disconnect(_on_relay_room_created)
		if relay_peer.relay_room_joined.is_connected(_on_relay_room_joined): relay_peer.relay_room_joined.disconnect(_on_relay_room_joined)
		if relay_peer.relay_error.is_connected(_on_relay_error): relay_peer.relay_error.disconnect(_on_relay_error)
		if relay_peer.relay_closed.is_connected(_on_relay_closed): relay_peer.relay_closed.disconnect(_on_relay_closed)
	if multiplayer.has_multiplayer_peer():
		if multiplayer.multiplayer_peer is ENetMultiplayerPeer or multiplayer.multiplayer_peer is WebSocketMultiplayerPeer or multiplayer.multiplayer_peer is RelayMultiplayerPeer:
			multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	relay_peer = null

func _connect_to(address: String, port: int, role: String, is_reconnect: bool) -> void:
	var previous_attempts: int = reconnect_attempts
	_leave_network(false)
	var peer: MultiplayerPeer
	var result: Error
	var use_ws: bool = address.begins_with("ws://") or address.begins_with("wss://")
	if not use_ws and port == 443 and address.contains(".") and not address.is_valid_ip_address():
		address = "wss://" + address
		use_ws = true
	if use_ws:
		var ws_peer := WebSocketMultiplayerPeer.new()
		var tls: TLSOptions = TLSOptions.client() if address.begins_with("wss://") else null
		result = ws_peer.create_client(address, tls)
		peer = ws_peer
	else:
		var enet_peer := ENetMultiplayerPeer.new()
		result = enet_peer.create_client(address, port)
		peer = enet_peer
	if result != OK:
		net_status = "Could not start connection (%s)." % error_string(result)
		_notify(net_status)
		screen = "lobby"
		return
	multiplayer.multiplayer_peer = peer
	net_host = false
	net_active = true
	net_role = role
	match_running = false
	last_join_address = address
	last_join_port = port
	last_join_role = role
	host_public_address = address
	host_public_port = port
	reconnect_enabled = true
	reconnect_attempts = previous_attempts if is_reconnect else 0
	network_player_name = _callsign()
	net_status = "Connecting to %s..." % address if use_ws else "Connecting to %s:%d..." % [address, port]
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	screen = "connecting"
	reconnect_timer = 0.0
	connect_timeout = 8.0

func _handle_connection_lost(reason: String) -> void:
	if reconnect_enabled and reconnect_attempts < 5:
		reconnect_attempts += 1
		reconnect_timer = 2.0
		screen = "connecting"
		net_status = "%s Reconnecting (%d/5)..." % [reason,reconnect_attempts]
		connect_timeout = 0.0
		net_active = false
		net_host = false
		remote_players.clear()
		_close_multiplayer_peer()
	else:
		reconnect_enabled = false
		_leave_network(false)
		screen = "lobby"
		net_status = reason
		_notify(reason)

func _attempt_reconnect() -> void:
	if last_join_address.is_empty():
		_leave_network(false)
		screen = "lobby"
		return
	if _is_probable_room_code(last_join_address):
		_join_relay_code(last_join_address,last_join_role,true)
		return
	_connect_to(last_join_address,last_join_port,last_join_role,true)

func _sanitize_callsign(value: String) -> String:
	var cleaned := ""
	for character in value.strip_edges():
		if cleaned.length() >= 16: break
		var code: int = character.unicode_at(0)
		var allowed: bool = (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or character in [" ", "_", "-", "."]
		if allowed: cleaned += character
	cleaned = cleaned.strip_edges()
	if cleaned.length() < 2: cleaned = "Ranger"
	return cleaned

func _on_callsign_changed(_value: String) -> void:
	ui_notice = ""
	ui_notice_timer = 0.0

func _save_profile() -> void:
	var profile := ConfigFile.new()
	profile.load("user://player_profile.cfg")
	var safe_name: String = _sanitize_callsign(username_input.text if username_input != null else "Ranger")
	profile.set_value("profile", "callsign", safe_name)
	profile.set_value("campaign", "unlocked_level", unlocked_level)
	profile.set_value("campaign", "stars", profile_stars)
	profile.set_value("ranked", "rating", battle_royale_rating)
	profile.save("user://player_profile.cfg")

func _callsign() -> String:
	var value: String = _sanitize_callsign(username_input.text if username_input != null else "Ranger")
	return value

func _leave_network(show_menu: bool = true) -> void:
	if net_host and not host_room_id.is_empty(): _remove_host_room()
	if multiplayer.peer_connected.is_connected(_on_peer_connected): multiplayer.peer_connected.disconnect(_on_peer_connected)
	if multiplayer.peer_disconnected.is_connected(_on_peer_disconnected): multiplayer.peer_disconnected.disconnect(_on_peer_disconnected)
	if multiplayer.connected_to_server.is_connected(_on_connected_to_server): multiplayer.connected_to_server.disconnect(_on_connected_to_server)
	if multiplayer.connection_failed.is_connected(_on_connection_failed): multiplayer.connection_failed.disconnect(_on_connection_failed)
	if multiplayer.server_disconnected.is_connected(_on_server_disconnected): multiplayer.server_disconnected.disconnect(_on_server_disconnected)
	_close_multiplayer_peer()
	net_active = false
	net_host = false
	net_role = "player"
	room_leader_id = 1
	match_running = false
	reconnect_enabled = false
	reconnect_timer = 0.0
	reconnect_attempts = 0
	connect_timeout = 0.0
	host_room_id = ""
	host_room_token = ""
	host_join_code = ""
	heartbeat_in_flight = false
	remote_players.clear()
	room_players.clear()
	room_roles.clear()
	spectator_players.clear()
	if show_menu: screen = "menu"

func _on_peer_connected(id: int) -> void:
	if not net_host: return
	var key: String = str(id)
	room_players[key] = "Joining..."
	room_roles[key] = "pending"
	_broadcast_room_roster()

func _on_peer_disconnected(id: int) -> void:
	var key: String = str(id)
	remote_players.erase(key)
	room_players.erase(key)
	room_roles.erase(key)
	if net_host:
		_refresh_room_leader()
		if dedicated_server and remote_players.is_empty():
			match_running = false
			screen = "lobby"
			lobby_tab = "room"
			net_status = "Dedicated server ready. Join and press START MATCH."
		_broadcast_room_roster()
		_send_host_heartbeat()

func _on_connected_to_server() -> void:
	reconnect_attempts = 0
	connect_timeout = 0.0
	net_status = "Connected. Joining the room..."
	server_register_name.rpc_id(1, network_player_name, net_role)
	if screen == "connecting": screen = "lobby"
	if screen == "lobby": lobby_tab = "room"

func _on_connection_failed() -> void:
	var msg: String = "Could not join room. Check the room code." if relay_peer != null else "Connection failed. Check the address and UDP port."
	_handle_connection_lost(msg)

func _on_server_disconnected() -> void:
	var msg: String = "Host closed the room." if relay_peer != null else "The host disconnected."
	_handle_connection_lost(msg)

func _new_remote_player(id: int) -> Dictionary:
	return {"pos":Vector2(150.0 + (id % 5) * 38.0,535.0), "vel":Vector2.ZERO, "health":100.0, "fuel":100.0, "grounded":false, "facing":1.0, "invuln":0.0, "name":"Ranger", "ammo":[12,30,6,5,60], "reserve":[0,90,24,20,180], "weapon":0, "input":{}, "fire_timer":0.0, "reload_timer":0.0, "muzzle":0.0, "dead":false}

func _on_multiplayer_lobby_started() -> void:
	if not net_host: return
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

@rpc("any_peer", "call_remote", "reliable")
func server_register_name(callsign: String, requested_role: String = "auto") -> void:
	if not net_host: return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender <= 1 or sender > 2147483647: return
	var safe_name: String = _sanitize_callsign(callsign)
	var key: String = str(sender)
	safe_name = _make_callsign_unique(safe_name,key)
	var role: String = "spectator" if requested_role == "spectator" else "player"
	var already_player: bool = str(room_roles.get(key,"")) == "player"
	var max_slots: int = 8 if dedicated_server else 7
	if already_player and not match_running: role = "player"
	elif role == "player" and (match_running or _active_player_count() >= max_slots): role = "spectator"
	room_players[key] = safe_name
	room_roles[key] = role
	if role == "player":
		if not remote_players.has(key): remote_players[key] = _new_remote_player(sender)
		remote_players[key].name = safe_name
	else:
		remote_players.erase(key)
	_refresh_room_leader()
	_broadcast_room_roster()
	_rpc_join_result.rpc_id(sender,role,room_players.duplicate(true),room_roles.duplicate(true),net_status,match_mode,selected_level,match_running,host_room_name,room_leader_id)
	if match_running:
		_rpc_start_match.rpc_id(sender,selected_level,match_mode == "battle_royale")
		if multiplayer.has_multiplayer_peer():
			_rpc_receive_snapshot.rpc_id(sender,var_to_bytes(_make_network_snapshot()).compress(FileAccess.COMPRESSION_ZSTD))
	_send_host_heartbeat()

@rpc("any_peer", "call_remote", "reliable")
func server_request_config(new_mode: String, new_level: int) -> void:
	if not net_host or not dedicated_server: return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != room_leader_id: return
	match_mode = "battle_royale" if new_mode == "battle_royale" else "campaign"
	selected_level = clampi(new_level, 0, LEVELS.size() - 1)
	net_status = "Battle Royale selected." if match_mode == "battle_royale" else "Co-op mission set to %s." % LEVELS[selected_level].name
	_broadcast_room_roster()
	_send_host_heartbeat()

@rpc("any_peer", "call_remote", "reliable")
func server_request_start(requested_mode: String = "", requested_level: int = -1) -> void:
	if not net_host or not dedicated_server: return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != room_leader_id: return
	if requested_mode in ["campaign", "battle_royale"]:
		match_mode = requested_mode
	if requested_level >= 0:
		selected_level = clampi(requested_level, 0, LEVELS.size() - 1)
	_host_start_match()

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
	_sync_relay_room_meta()
	_rpc_room_roster.rpc(room_players.duplicate(true),room_roles.duplicate(true),net_status,match_mode,selected_level,host_room_name,room_leader_id)

@rpc("authority", "call_remote", "reliable")
func _rpc_room_roster(roster: Dictionary, roles: Dictionary, status_text: String, host_mode: String, host_level: int, room_name: String = "Ranger Operation", leader_id: int = 1) -> void:
	room_players = roster.duplicate(true)
	room_roles = roles.duplicate(true)
	room_leader_id = leader_id
	var local_peer_key: String = str(multiplayer.get_unique_id())
	if room_players.has(local_peer_key): network_player_name = str(room_players[local_peer_key])
	if room_roles.has(local_peer_key): net_role = str(room_roles[local_peer_key])
	net_status = status_text
	match_mode = host_mode
	selected_level = clampi(host_level,0,LEVELS.size()-1)
	host_room_name = room_name
	if screen == "connecting": screen = "lobby"
	if screen == "lobby": lobby_tab = "room"

@rpc("authority", "call_remote", "reliable")
func _rpc_join_result(role: String, roster: Dictionary, roles: Dictionary, status_text: String, host_mode: String, host_level: int, running: bool, room_name: String = "Ranger Operation", leader_id: int = 1) -> void:
	net_role = role
	room_players = roster.duplicate(true)
	room_roles = roles.duplicate(true)
	room_leader_id = leader_id
	var local_peer_key: String = str(multiplayer.get_unique_id())
	if room_players.has(local_peer_key): network_player_name = str(room_players[local_peer_key])
	net_status = status_text
	match_mode = host_mode
	selected_level = clampi(host_level,0,LEVELS.size()-1)
	match_running = running
	host_room_name = room_name
	if screen == "connecting": screen = "lobby"
	if screen == "lobby": lobby_tab = "room"
	_notify("Joined as %s." % ("SPECTATOR" if role == "spectator" else "PLAYER"))

func _host_start_match() -> void:
	if not net_host: return
	if dedicated_server and _active_player_count() < 1:
		net_status = "Waiting for at least 1 player to start."
		_broadcast_room_roster()
		return
	if match_mode == "battle_royale":
		if _active_player_count() < 2:
			net_status = "Battle Royale needs at least 2 connected players."
			_notify(net_status)
			_broadcast_room_roster()
			return
		_start_battle_royale_host()
		return
	_start_level(selected_level)
	match_running = true
	if dedicated_server:
		player.health = 0.0
	for key in remote_players.keys():
		remote_players[key] = _new_remote_player(int(key))
		remote_players[key].name = room_players.get(key, "Ranger")
	var host_spawn: Vector2 = Vector2(150.0,_ground_surface_y(150.0)-20.0)
	player.pos = host_spawn
	for spawn_index in remote_players.keys().size():
		var spawn_key: String = str(remote_players.keys()[spawn_index])
		var start_x: float = 150.0 if dedicated_server else 280.0
		var remote_spawn_x: float = start_x + float(spawn_index)*150.0
		remote_players[spawn_key].pos = Vector2(remote_spawn_x,_ground_surface_y(remote_spawn_x)-20.0)
	_rpc_start_match.rpc(selected_level, false)
	net_status = "Campaign co-op in progress"
	_broadcast_room_roster()
	_send_host_heartbeat()

func _start_battle_royale_host() -> void:
	_start_level(1)
	match_mode = "battle_royale"
	_configure_battle_royale_arena()
	if dedicated_server:
		player.health = 0.0
	var spawn_points: Array[Vector2] = [Vector2(230,605),Vector2(800,605),Vector2(1370,605),Vector2(1940,605),Vector2(2660,605),Vector2(3230,605),Vector2(3800,605),Vector2(4370,605)]
	player.pos = Vector2(spawn_points[0].x,_ground_surface_y(spawn_points[0].x)-20.0)
	var peer_keys: Array = remote_players.keys()
	peer_keys.sort()
	for i in peer_keys.size():
		var key: String = str(peer_keys[i])
		remote_players[key] = _new_remote_player(int(key))
		remote_players[key].name = room_players.get(key, "Ranger")
		var spawn_idx: int = mini(i if dedicated_server else (i + 1), spawn_points.size() - 1)
		var remote_spawn: Vector2 = spawn_points[spawn_idx]
		remote_players[key].pos = Vector2(remote_spawn.x,_ground_surface_y(remote_spawn.x)-20.0)
	match_running = true
	_rpc_start_match.rpc(1, true)
	net_status = "Battle Royale in progress | 8-player room"
	_broadcast_room_roster()
	_send_host_heartbeat()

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
	match_running = true
	local_paused = false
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
	move_x += touch_move + gamepad_move
	var aim: Vector2 = _current_aim_direction(player.pos, false)
	var input_packet := {"move":clampf(move_x,-1.0,1.0), "jet":Input.is_key_pressed(KEY_SHIFT) or touch_jet or gamepad_jet, "jump":network_jump_pressed, "fire":mouse_firing or Input.is_key_pressed(KEY_J) or Input.is_key_pressed(KEY_K) or touch_fire or gamepad_fire, "reload":network_reload_pressed, "weapon":weapon, "aim":aim}
	server_submit_input.rpc_id(1,input_packet)
	network_jump_pressed = false
	touch_jump_pressed = false
	gamepad_jump_pressed = false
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

func _snapshot_player(state: Dictionary) -> Dictionary:
	var compact: Dictionary = {}
	for field in ["pos","vel","health","fuel","grounded","facing","invuln","name","weapon","ammo","reserve","reload_timer","fire_timer","muzzle","dead"]:
		if state.has(field): compact[field] = state[field]
	var aim: Vector2 = state.get("input",{}).get("aim",Vector2(float(state.get("facing",1.0)),0.0))
	compact["input"] = {"aim":aim}
	return compact

func _make_network_snapshot() -> Dictionary:
	var players: Dictionary = {}
	if not dedicated_server:
		var host_state: Dictionary = player.duplicate(true)
		host_state.name = network_player_name
		host_state.weapon = weapon
		host_state.ammo = ammo.duplicate()
		host_state.reserve = reserve_ammo.duplicate()
		host_state.reload_timer = reload_timer
		players[str(multiplayer.get_unique_id())] = _snapshot_player(host_state)
	for key in remote_players.keys(): players[key] = _snapshot_player(remote_players[key])
	var compact_enemies: Array = []
	for enemy in enemies:
		var enemy_flags: int = (1 if enemy.advanced else 0) + (2 if bool(enemy.get("boss",false)) else 0)
		compact_enemies.append([enemy.pos.x,enemy.pos.y,enemy.dir,enemy.health,enemy.max_health,int(enemy.variant),enemy_flags])
	var compact_bullets: Array = []
	for bullet in bullets:
		compact_bullets.append([bullet.pos.x,bullet.pos.y,bullet.vel.x,bullet.vel.y,1 if bool(bullet.friendly) else 0])
	var compact_pickups: Array = []
	for item in pickups:
		compact_pickups.append([item.pos.x,item.pos.y])
	var published_screen: String = "pause" if screen == "settings" else screen
	return {"screen":published_screen,"level":level_index,"camera":camera_x,"players":players,"enemies":compact_enemies,"bullets":compact_bullets,"pickups":compact_pickups,"kills":kills,"score":score,"enemy_total":level_enemy_total,"extraction":extraction_open,"room_players":room_players.duplicate(true),"room_roles":room_roles.duplicate(true),"match_running":match_running,"match_mode":match_mode,"br_elapsed":battle_royale_elapsed,"br_zone_radius":battle_royale_zone_radius,"br_winner_id":battle_royale_winner_id,"level_elapsed":level_elapsed}

@rpc("authority", "call_remote", "unreliable_ordered")
func _rpc_receive_snapshot(payload: PackedByteArray) -> void:
	if net_host: return
	if payload.size() < 8: return
	var decompressed: PackedByteArray = payload.decompress(65536, FileAccess.COMPRESSION_ZSTD)
	if decompressed.size() < 4: return
	var snapshot: Variant = bytes_to_var(decompressed)
	if not (snapshot is Dictionary): return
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
	room_roles = snapshot.get("room_roles",room_roles)
	match_running = bool(snapshot.get("match_running",match_running))
	if net_role == "spectator":
		spectator_players = player_states.duplicate(true)
		var target_key: String = str(spectator_target_id)
		if not spectator_players.has(target_key) or float(spectator_players[target_key].get("health",0.0)) <= 0.0:
			target_key = ""
			for candidate_key in spectator_players.keys():
				if float(spectator_players[candidate_key].get("health",0.0)) > 0.0:
					target_key = str(candidate_key)
					break
			if target_key.is_empty() and not spectator_players.is_empty(): target_key = str(spectator_players.keys()[0])
		if not target_key.is_empty():
			spectator_target_id = int(target_key)
			player = spectator_players[target_key].duplicate(true)
			weapon = int(player.get("weapon",weapon))
			for key in spectator_players.keys():
				if str(key) != target_key: remote_players[str(key)] = spectator_players[key].duplicate(true)
	else:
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
	enemies.clear()
	for enemy_state in snapshot.get("enemies",[]):
		if enemy_state is Array and enemy_state.size() >= 7:
			var enemy_flags: int = int(enemy_state[6])
			enemies.append({"pos":Vector2(enemy_state[0],enemy_state[1]),"dir":float(enemy_state[2]),"health":float(enemy_state[3]),"max_health":float(enemy_state[4]),"variant":int(enemy_state[5]),"advanced":bool(enemy_flags & 1),"muzzle":0.0,"flash":0.0,"boss":bool(enemy_flags & 2)})
		elif enemy_state is Dictionary: enemies.append(enemy_state)
	bullets.clear()
	for bullet_state in snapshot.get("bullets",[]):
		if bullet_state is Array and bullet_state.size() >= 5:
			bullets.append({"pos":Vector2(bullet_state[0],bullet_state[1]),"vel":Vector2(bullet_state[2],bullet_state[3]),"friendly":bool(bullet_state[4])})
		elif bullet_state is Dictionary: bullets.append(bullet_state)
	network_bullet_count = bullets.size()
	pickups.clear()
	for pickup_state in snapshot.get("pickups",[]):
		if pickup_state is Array and pickup_state.size() >= 2:
			pickups.append({"pos":Vector2(pickup_state[0],pickup_state[1]),"kind":0})
		elif pickup_state is Dictionary: pickups.append(pickup_state)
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
			if net_role != "spectator": _apply_battle_royale_rating(battle_royale_winner_id == multiplayer.get_unique_id())
		else:
			screen = host_screen
	if bullets.size() > old_bullet_count and screen == "playing": _play_sfx("shoot")
	if net_role != "spectator" and player.health < old_local_health and player.health > 0.0: _play_sfx("explosion")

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
	finish_time = 0.0
	shots_fired = 0
	shots_hit = 0
	damage_dealt = 0.0
	damage_taken = 0.0
	player_deaths = 0
	player_died = false
	level_transition_alpha = 0.9
	_clear_gameplay_inputs()
	touch_aim_active = false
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
	if dedicated_server:
		player.health = 0.0
	else:
		var move: float = 0.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): move -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): move += 1.0
		move += touch_move + gamepad_move
		move = clampf(move, -1.0, 1.0)
		if move != 0: player.facing = signf(move)
		if _should_draw_touch_controls() and touch_fire and touch_aim_vector.length() > 0.16 and absf(touch_aim_vector.x) > 0.14:
			player.facing = signf(touch_aim_vector.x)
		elif gamepad_active and gamepad_aim_active and absf(gamepad_aim_dir.x) > 0.14:
			player.facing = signf(gamepad_aim_dir.x)
		player.vel.x = move * 260
		if (touch_jump_pressed or gamepad_jump_pressed) and player.grounded:
			player.vel.y = -450.0
			_play_sfx("jump")
		touch_jump_pressed = false
		gamepad_jump_pressed = false
		var jetting: bool = (Input.is_key_pressed(KEY_SHIFT) or touch_jet or gamepad_jet) and player.fuel > 0.0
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
		if player.health > 0.0 and (mouse_firing or touch_fire or gamepad_fire):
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
							damage_dealt += minf(float(b.damage),maxf(0.0,previous_health))
							shots_hit += 1
							_damage_remote_player(peer_key,float(b.damage))
							_spawn_hit_sparks(target_state.pos + Vector2(0,-12))
							b.life = 0
							if previous_health > 0.0 and float(remote_players[peer_key].health) <= 0.0: kills += 1
							break
			else:
				for e in enemies:
					if e.dead: continue
					var is_boss_target: bool = bool(e.get("boss", false))
					var hit_center: Vector2 = e.pos + Vector2(0, -24.0 if is_boss_target else -12.0)
					var hit_radius: float = 54.0 if is_boss_target else 34.0
					if b.pos.distance_to(hit_center) < hit_radius:
						damage_dealt += minf(float(b.damage),maxf(0.0,float(e.health)))
						shots_hit += 1
						e.health -= b.damage
						e.flash = 0.18
						_spawn_hit_sparks(hit_center)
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
			if not dedicated_server and target_id == multiplayer.get_unique_id() and b.pos.distance_to(player.pos + Vector2(0,-10)) < 21 and player.invuln <= 0:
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
		if not dedicated_server and player.pos.distance_to(item.pos) < 34:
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
		var team_alive: bool = (not dedicated_server) and player.health > 0.0
		var team_at_extraction: bool = (not dedicated_server) and extraction_rect.has_point(player.pos)
		if net_active and net_host:
			for peer_key in remote_players.keys():
				var teammate: Dictionary = remote_players[peer_key]
				if teammate.health > 0.0:
					team_alive = true
					if extraction_rect.has_point(teammate.pos): team_at_extraction = true
		if (net_active and net_host and not team_alive) or (not net_active and player.health <= 0.0):
			_clear_gameplay_inputs()
			screen = "gameover"
		elif _alive_count() == 0:
			extraction_open = true
			if (net_active and net_host and team_at_extraction) or (not net_active and extraction_rect.has_point(player.pos)):
				_clear_gameplay_inputs()
				screen = "victory"
				var previous_unlock: int = unlocked_level
				unlocked_level = maxi(unlocked_level, mini(LEVELS.size() - 1, level_index + 1))
				profile_stars = maxi(profile_stars,mini(LEVELS.size(),level_index+1))
				if unlocked_level > previous_unlock: _save_campaign_progress()
				else: _save_profile()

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
	damage_taken += minf(amount,maxf(0.0,float(player.health)))
	player.health = maxf(0, player.health - amount)
	if player.health <= 0.0 and not player_died:
		player_died = true
		player_deaths += 1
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
	shots_fired += 1
	fire_timer = FIRE_DELAYS[weapon]
	var player_position: Vector2 = player["pos"]
	var aim: Vector2 = _current_aim_direction(player_position, keyboard_aim)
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

func _start_campaign() -> void:
	selected_level = clampi(unlocked_level,0,LEVELS.size()-1)
	_start_level(selected_level)

func _notify(text: String) -> void:
	ui_notice = text
	ui_notice_timer = 4.0

func _settings_slider_row_y(index: int) -> float:
	return 192.0 + float(index) * 48.0

func _settings_slider_hit_rect(index: int) -> Rect2:
	return Rect2(592.0, _settings_slider_row_y(index) - 6.0, 306.0, 32.0)

func _settings_toggle_rect(col: int, row: int) -> Rect2:
	return Rect2(320.0 + float(col) * 332.0, 414.0 + float(row) * 54.0, 308.0, 42.0)

func _settings_back_rect() -> Rect2:
	return Rect2(445.0, 590.0, 390.0, 44.0)

func _pause_button_rect(index: int) -> Rect2:
	return Rect2(445.0, 260.0 + float(index) * 62.0, 390.0, 48.0)

func _finish_button_rect(index: int, total: int) -> Rect2:
	var start_y: float = 432.0 if total >= 3 else 456.0
	return Rect2(445.0, start_y + float(index) * 58.0, 390.0, 46.0)

func _connecting_cancel_rect() -> Rect2:
	return Rect2(445.0, 424.0, 390.0, 46.0)

func _lobby_back_rect() -> Rect2:
	return Rect2(1070.0, 44.0, 140.0, 38.0)

func _lobby_action_rect(col: int) -> Rect2:
	return Rect2(100.0 + float(col) * 366.0, 492.0, 348.0, 44.0)

func _host_option_rect(col: int) -> Rect2:
	return Rect2(100.0 + float(col) * 366.0, 342.0, 348.0, 44.0)

func _room_copy_code_rect() -> Rect2:
	return Rect2(832.0, 290.0, 348.0, 36.0)

func _handle_click(point: Vector2) -> void:
	if screen == "settings":
		var slider_categories: Array[String] = ["music", "shooting", "explosions", "environment"]
		for i in slider_categories.size():
			if _settings_slider_hit_rect(i).has_point(point):
				_set_audio_level(slider_categories[i], (point.x - 604.0) / 282.0)
				return
		if _settings_toggle_rect(0, 0).has_point(point):
			audio_muted = not audio_muted
			_save_audio_settings()
		elif _settings_toggle_rect(1, 0).has_point(point):
			screen_shake_enabled = not screen_shake_enabled
			_save_audio_settings()
		elif _settings_toggle_rect(0, 1).has_point(point):
			_toggle_fullscreen()
		elif _settings_toggle_rect(1, 1).has_point(point):
			touch_controls_preview = not touch_controls_preview
			show_touch_controls = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or touch_controls_preview
			_save_audio_settings()
		elif _settings_back_rect().has_point(point):
			_save_profile()
			screen = settings_return_screen
	elif screen == "menu":
		if _menu_button_rect(0).has_point(point): _start_campaign()
		elif _menu_button_rect(1).has_point(point):
			screen = "lobby"
			lobby_tab = "browse"
			net_status = "Browse open rooms or create your own."
			_refresh_room_list()
		elif _menu_button_rect(2).has_point(point):
			settings_return_screen = "menu"
			screen = "settings"
		elif _menu_button_rect(3).has_point(point): get_tree().quit()
	elif screen == "lobby":
		if _lobby_back_rect().has_point(point):
			if net_active: _leave_network()
			else: screen = "menu"
			return
		for tab_index in 4:
			if _lobby_tab_rect(tab_index).has_point(point):
				lobby_tab = ["browse","host","direct","room"][tab_index]
				if lobby_tab == "browse": _refresh_room_list()
				elif lobby_tab == "room" and not net_active: net_status = "Not connected. Create or join a room first."
				return
		if lobby_tab == "browse":
			if Rect2(838,580,330,40).has_point(point):
				_refresh_room_list()
			elif Rect2(838,530,330,40).has_point(point):
				_join_by_code()
			elif Rect2(838,430,330,40).has_point(point):
				_join_selected_room()
			else:
				for room_index in mini(room_list.size(),5):
					if _room_card_rect(room_index).has_point(point):
						selected_room = room_list[room_index]
						room_list_status = "Selected %s." % str(selected_room.get("name","room"))
						return
		elif lobby_tab == "host":
			if _host_option_rect(0).has_point(point):
				if not net_active or net_host:
					host_private = not host_private
					net_status = "Private room: join by code only." if host_private else "Public room: listed in BROWSE ROOMS."
					_sync_relay_room_meta()
			elif _host_option_rect(1).has_point(point):
				if not net_active or net_host:
					match_mode = "battle_royale" if match_mode == "campaign" else "campaign"
					net_status = "Battle Royale selected." if match_mode == "battle_royale" else "Campaign co-op selected."
					_broadcast_room_roster()
					_send_host_heartbeat()
			elif _host_option_rect(2).has_point(point):
				if (not net_active or net_host) and match_mode == "campaign":
					selected_level = posmod(selected_level + 1, LEVELS.size())
					net_status = "Co-op mission set to %s." % LEVELS[selected_level].name
					_broadcast_room_roster()
					_send_host_heartbeat()
			elif not net_host and Rect2(390,492,500,48).has_point(point):
				_host_create_room()
			elif net_host and Rect2(270,492,350,48).has_point(point):
				lobby_tab = "room"
			elif net_host and Rect2(660,492,350,48).has_point(point):
				_leave_network()
		elif lobby_tab == "direct":
			if Rect2(390,442,242,44).has_point(point):
				_client_join_room("",-1,"player")
			elif Rect2(648,442,242,44).has_point(point):
				_client_join_room("",-1,"spectator")
			elif Rect2(390,502,500,44).has_point(point):
				_leave_network()
		else:
			if not net_active:
				if Rect2(490,392,300,46).has_point(point):
					lobby_tab = "browse"
					_refresh_room_list()
			elif not host_join_code.is_empty() and _room_copy_code_rect().has_point(point):
				DisplayServer.clipboard_set(host_join_code)
				_notify("Room code copied: %s" % host_join_code)
			elif _is_room_leader():
				if _lobby_action_rect(0).has_point(point):
					var next_mode: String = "battle_royale" if match_mode == "campaign" else "campaign"
					if net_host:
						match_mode = next_mode
						net_status = "Battle Royale selected." if match_mode == "battle_royale" else "Campaign co-op selected."
						_broadcast_room_roster()
						_send_host_heartbeat()
					else:
						server_request_config.rpc_id(1, next_mode, selected_level)
				elif _lobby_action_rect(1).has_point(point):
					if match_mode == "campaign":
						var next_level: int = posmod(selected_level + 1, LEVELS.size())
						if net_host:
							selected_level = next_level
							net_status = "Co-op mission set to %s." % LEVELS[selected_level].name
							_broadcast_room_roster()
							_send_host_heartbeat()
						else:
							server_request_config.rpc_id(1, match_mode, next_level)
				elif _lobby_action_rect(2).has_point(point):
					if net_host: _host_start_match()
					else: server_request_start.rpc_id(1, match_mode, selected_level)
				elif Rect2(832,548,348,44).has_point(point):
					_leave_network()
			elif _lobby_action_rect(2).has_point(point):
				_leave_network()
	elif screen == "connecting":
		if _connecting_cancel_rect().has_point(point): _leave_network()
	elif screen == "pause":
		if _pause_button_rect(0).has_point(point):
			if net_active and not net_host and not local_paused:
				net_status = "The host controls shared pause."
			else:
				local_paused = false
				screen = "playing"
		elif _pause_button_rect(1).has_point(point):
			settings_return_screen = "pause"
			screen = "settings"
		elif _pause_button_rect(2).has_point(point):
			if net_active: _leave_network()
			else: screen = "menu"
		elif _pause_button_rect(3).has_point(point): get_tree().quit()
	elif screen == "victory":
		if match_mode == "battle_royale":
			if _finish_button_rect(0, 2).has_point(point):
				if net_active and net_host: _host_start_match()
				elif net_active and _is_room_leader(): server_request_start.rpc_id(1, "battle_royale", selected_level)
				elif net_active: _notify("Waiting for the room leader to start the rematch.")
				else: screen = "menu"
			elif _finish_button_rect(1, 2).has_point(point):
				if net_active: _leave_network()
				else: screen = "menu"
		else:
			if _finish_button_rect(0, 3).has_point(point):
				if net_active and net_host:
					if level_index < LEVELS.size()-1:
						selected_level = level_index + 1
						_host_start_match()
					else: _leave_network()
				elif net_active and _is_room_leader():
					if level_index < LEVELS.size()-1: server_request_start.rpc_id(1, "campaign", level_index + 1)
					else: _leave_network()
				elif net_active: _notify("Waiting for the room leader to advance the co-op campaign.")
				elif level_index < LEVELS.size()-1: _start_level(level_index + 1)
				else: screen = "menu"
			elif _finish_button_rect(1, 3).has_point(point):
				if net_active and net_host:
					selected_level = level_index
					_host_start_match()
				elif net_active and _is_room_leader():
					server_request_start.rpc_id(1, "campaign", level_index)
				elif net_active: _notify("Waiting for the room leader to replay this mission.")
				else: _start_level(level_index)
			elif _finish_button_rect(2, 3).has_point(point):
				if net_active: _leave_network()
				else: screen = "menu"
	elif screen == "gameover":
		if _finish_button_rect(0, 2).has_point(point):
			if net_active and net_host:
				selected_level = level_index
				_host_start_match()
			elif net_active and _is_room_leader():
				server_request_start.rpc_id(1, match_mode, level_index)
			elif net_active: _notify("Waiting for the room leader to retry the mission.")
			else: _start_level(level_index)
		elif _finish_button_rect(1, 2).has_point(point):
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
	_refresh_ui_metrics()
	var view: Vector2 = _view_size()
	draw_rect(Rect2(Vector2.ZERO, view), Color("080e10"))
	if screen in ["playing", "pause", "victory", "gameover"]:
		draw_rect(Rect2(Vector2.ZERO, view), backdrop_sky)
		_draw_world()
		draw_set_transform(ui_offset, 0.0, Vector2(ui_scale,ui_scale))
		_draw_hud()
		if screen == "playing" and level_transition_alpha > 0.0:
			draw_rect(_full_ui_rect(),Color(0.025,0.035,0.045,level_transition_alpha))
		if screen == "pause": _draw_pause_menu()
		elif screen == "victory": _draw_finish_screen(true)
		elif screen == "gameover": _draw_finish_screen(false)
		if screen != "playing": _draw_gamepad_focus()
		if screen == "playing" and (net_role == "spectator" or (match_mode == "battle_royale" and player.health <= 0.0)):
			_draw_spectator_banner()
		if ui_notice_timer > 0.0 and not ui_notice.is_empty(): _draw_notice()
	else:
		_draw_app_backdrop()
		draw_set_transform(ui_offset, 0.0, Vector2(ui_scale,ui_scale))
		if screen == "menu": _draw_menu()
		elif screen == "lobby": _draw_lobby()
		elif screen == "connecting": _draw_connecting()
		elif screen == "settings": _draw_settings()
		_draw_gamepad_focus()
		if ui_notice_timer > 0.0 and not ui_notice.is_empty(): _draw_notice()
	_draw_corner_logo()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_gamepad_focus() -> void:
	if not gamepad_active or screen == "playing": return
	var items: Array[Rect2] = _sync_ui_focus_context()
	if items.is_empty(): return
	var rect: Rect2 = items[clampi(ui_focus_index, 0, items.size() - 1)].grow(4.0)
	var pulse: float = 0.72 + 0.28 * sin(menu_time * 6.0)
	var col := Color(0.98, 0.82, 0.42, pulse)
	draw_rect(rect, col, false, 2.5)
	var c: float = 10.0
	draw_line(rect.position, rect.position + Vector2(c, 0), Color("fff6db"), 3.0)
	draw_line(rect.position, rect.position + Vector2(0, c), Color("fff6db"), 3.0)
	draw_line(rect.end, rect.end - Vector2(c, 0), Color("fff6db"), 3.0)
	draw_line(rect.end, rect.end - Vector2(0, c), Color("fff6db"), 3.0)

func _draw_app_backdrop() -> void:
	var view: Vector2 = _view_size()
	draw_rect(Rect2(Vector2.ZERO,view),Color("0a1214"))
	draw_circle(view*Vector2(0.78,0.18),maxf(view.x,view.y)*0.55,Color(0.18,0.29,0.26,0.22))
	draw_circle(view*Vector2(0.16,0.82),maxf(view.x,view.y)*0.42,Color(0.10,0.18,0.20,0.32))
	for i in 9:
		var stripe_x: float = fposmod(float(i)*190.0+menu_time*8.0,view.x+220.0)-110.0
		draw_line(Vector2(stripe_x,-20),Vector2(stripe_x+180.0,view.y+20),Color(1,1,1,0.018),2.0)

func _draw_notice() -> void:
	var width: float = clampf(ui_font.get_string_size(ui_notice,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+48.0,260.0,720.0)
	var rect := Rect2((W-width)*0.5,H-64.0,width,38.0)
	draw_rect(Rect2(rect.position+Vector2(0,3),rect.size),Color(0,0,0,0.34),true)
	draw_rect(rect,Color(0.07,0.11,0.12,0.96),true)
	draw_rect(rect,Color("d9a44c"),false,1.5)
	draw_string(ui_font,rect.position+Vector2(0,25),ui_notice,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,15,Color("f2e5c9"))

func _draw_corner_logo() -> void:
	if corner_logo == null or screen == "menu": return
	var logo_rect := Rect2(18.0,17.0,50.0,50.0)
	draw_circle(logo_rect.get_center(),27.0,Color(0.015,0.035,0.035,0.34))
	draw_texture_rect(corner_logo,logo_rect,false,Color(1.0,1.0,1.0,0.92))

func _draw_pause_menu() -> void:
	var host_has_paused: bool = net_active and not net_host and not local_paused
	var title: String = "PAUSED ON THIS DEVICE" if local_paused else ("HOST PAUSED" if host_has_paused else "PAUSED")
	_panel(title, Rect2(390,174,500,372))
	_button(_pause_button_rect(0), "WAITING FOR HOST" if host_has_paused else "RESUME", not host_has_paused)
	_button(_pause_button_rect(1), "SETTINGS", false)
	_button(_pause_button_rect(2), "LEAVE ROOM" if net_active else "MAIN MENU", false)
	_button(_pause_button_rect(3), "QUIT GAME", false)

func _draw_finish_screen(victory: bool) -> void:
	var battle_royale: bool = match_mode == "battle_royale"
	var title: String = "MISSION COMPLETE" if victory and not battle_royale else ("BATTLE ROYALE CHAMPION" if victory else ("ELIMINATED" if battle_royale else "MISSION FAILED"))
	var accent: Color = Color("e9b24f") if victory else Color("e2675a")
	var full: Rect2 = _full_ui_rect()
	draw_rect(full,Color(0.02,0.035,0.042,0.82),true)
	if victory:
		for i in 34:
			var confetti_x: float = full.position.x + fposmod(float(i)*139.0+sin(finish_time*1.5+float(i))*22.0,full.size.x)
			var confetti_y: float = full.position.y + fposmod(float(i)*79.0+finish_time*(26.0+float(i%5)*6.0),full.size.y+20.0)-10.0
			var confetti_color: Color = [Color("f0b94f"),Color("78d4bd"),Color("e97e5e"),Color("d9e6d4")][i%4]
			draw_set_transform(ui_offset+Vector2(confetti_x,confetti_y)*ui_scale,sin(finish_time*2.0+float(i))*0.3,Vector2(ui_scale,ui_scale))
			draw_rect(Rect2(-3,-7,6,14),Color(confetti_color.r,confetti_color.g,confetti_color.b,0.52),true)
		draw_set_transform(ui_offset,0.0,Vector2(ui_scale,ui_scale))
	else:
		draw_circle(Vector2(W*0.5,H*0.45),430.0,Color(0.38,0.10,0.08,0.12))
	var card := Rect2(330,36,620,648)
	draw_rect(card.grow(14),Color(0,0,0,0.34),true)
	draw_rect(card,Color("111c20"),true)
	draw_rect(card,Color("52665f"),false,1.0)
	draw_rect(Rect2(card.position,Vector2(card.size.x,6)),accent,true)
	draw_rect(Rect2(card.position+Vector2(18,18),card.size-Vector2(36,36)),Color(0.07,0.11,0.12,0.72),false,1.0)
	draw_string(ui_font,Vector2(370,82),("BATTLE ROYALE REPORT" if battle_royale else "MISSION REPORT  |  %02d OF %02d" % [level_index+1,LEVELS.size()]),HORIZONTAL_ALIGNMENT_CENTER,540,13,Color("9eafa5"))
	draw_string(ui_font,Vector2(350,124),title,HORIZONTAL_ALIGNMENT_CENTER,580,34,Color("f7e6c2"))
	draw_string(ui_font,Vector2(370,152),("WARZONE ARENA" if battle_royale else LEVELS[level_index].name),HORIZONTAL_ALIGNMENT_CENTER,540,16,accent)
	var stars: int = 0
	if not battle_royale:
		stars = 1 + int(score >= 650) + int(score >= 1400)
		if not victory: stars = 0
	var medal_word: String = "ELITE PERFORMANCE" if stars == 3 else ("MISSION DISTINCTION" if stars == 2 else ("MISSION CLEARED" if victory else "SQUAD LOST"))
	draw_string(ui_font,Vector2(440,182),medal_word,HORIZONTAL_ALIGNMENT_CENTER,400,13,Color("b8c9bd"))
	if not battle_royale:
		for i in 3:
			var medal_color: Color = Color("ffc64e") if i < stars else Color("46524f")
			if i < stars: draw_circle(Vector2(580.0+float(i)*60.0,216.0),22.0,Color(1.0,0.73,0.25,0.09))
			_draw_star(Vector2(580.0+float(i)*60.0,216.0),18.0,8.0,medal_color)
	else:
		draw_string(ui_font,Vector2(440,222),"LOCAL RATING  %d" % battle_royale_rating,HORIZONTAL_ALIGNMENT_CENTER,400,18,Color("f0d291"))
	var accuracy: float = (float(shots_hit)/float(maxi(1,shots_fired)))*100.0
	var stat_labels: Array[String] = ["SCORE","ELIMINATIONS","MISSION TIME","ACCURACY","DAMAGE DEALT","DEATHS"]
	var stat_values: Array[String] = ["%05d" % score,"%02d" % kills,_format_elapsed(level_elapsed),"%d%%" % int(accuracy),"%d" % int(damage_dealt),"%d" % player_deaths]
	if battle_royale:
		stat_labels = ["PLACEMENT","ELIMINATIONS","SURVIVAL TIME","ACCURACY","DAMAGE DEALT","RATING"]
		stat_values = [("#1" if victory else "OUT"),"%02d" % kills,_format_elapsed(level_elapsed),"%d%%" % int(accuracy),"%d" % int(damage_dealt),"%d" % battle_royale_rating]
	var stat_x := [370.0,555.0,740.0]
	for i in 6:
		var column: int = i%3
		var row: int = floori(float(i)/3.0)
		var tile := Rect2(stat_x[column],252.0+float(row)*82.0,170.0,70.0)
		draw_rect(tile,Color("202d30"),true)
		draw_rect(tile,Color("53625e"),false,1.0)
		draw_string(ui_font,Vector2(tile.position.x+6,tile.position.y+22),stat_labels[i],HORIZONTAL_ALIGNMENT_CENTER,158,12,Color("9faf9f"))
		draw_string(ui_font,Vector2(tile.position.x+6,tile.position.y+54),stat_values[i],HORIZONTAL_ALIGNMENT_CENTER,158,22,Color("f1e4c6"))
	var can_control: bool = (not net_active) or _is_room_leader()
	if battle_royale:
		_button(_finish_button_rect(0, 2),"REMATCH" if can_control else "WAITING FOR LEADER",can_control)
		_button(_finish_button_rect(1, 2),"LEAVE MATCH",false)
	else:
		var next_action: String = "WAIT FOR LEADER" if not can_control else ("NEXT MISSION" if level_index < LEVELS.size()-1 else "RETURN TO MENU")
		var replay_action: String = "WAIT FOR LEADER" if not can_control else "REPLAY MISSION"
		if victory:
			_button(_finish_button_rect(0, 3),next_action,true)
			_button(_finish_button_rect(1, 3),replay_action,false)
			_button(_finish_button_rect(2, 3),"MAIN MENU" if not net_active else "LEAVE ROOM",false)
		else:
			_button(_finish_button_rect(0, 2),"RETRY MISSION" if can_control else "WAIT FOR LEADER",true)
			_button(_finish_button_rect(1, 2),"MAIN MENU" if not net_active else "LEAVE ROOM",false)
	draw_string(ui_font,Vector2(370,656),"SHOTS %d  |  HITS %d  |  DAMAGE TAKEN %d" % [shots_fired,shots_hit,int(damage_taken)],HORIZONTAL_ALIGNMENT_CENTER,540,12,Color("8fa198"))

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
		draw_circle(item.pos, 14, Color("f1ca57"))
		draw_rect(Rect2(item.pos.x-9,item.pos.y-6,18,12), Color("3c4534"), true)
		draw_rect(Rect2(item.pos.x-5,item.pos.y-1.5,10,3), Color("fff6dc"), true)
		draw_rect(Rect2(item.pos.x-1.5,item.pos.y-5,3,10), Color("fff6dc"), true)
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
			var muzzle_at: Vector2 = e.pos + Vector2(e.dir * (52.0 if is_boss else 30.0), -26.0 if is_boss else -18.0)
			draw_circle(muzzle_at, 11.0 if is_boss else 8.0, Color(1.0,0.42,0.12,0.25))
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
	if (Input.is_key_pressed(KEY_SHIFT) or touch_jet or gamepad_jet) and player.fuel > 0:
		var jet_x: float = -13.0 * player.facing
		var flame_len: float = 18.0 + sin(jet_fx) * 6.0
		draw_circle(player.pos + Vector2(jet_x, 16), 12.0 + sin(jet_fx) * 2.0, Color(1.0,0.36,0.08,0.22))
		draw_colored_polygon(PackedVector2Array([player.pos+Vector2(jet_x-7,9),player.pos+Vector2(jet_x,flame_len+14),player.pos+Vector2(jet_x+7,9)]), Color("ff8a2f"))
		draw_colored_polygon(PackedVector2Array([player.pos+Vector2(jet_x-4,9),player.pos+Vector2(jet_x,flame_len+2),player.pos+Vector2(jet_x+4,9)]), Color("fff0a2"))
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
	var airborne: bool = (not player.grounded) if weapon_override < 0 else (absf(velocity.y) > 8.0)
	var stride: float = sin(Time.get_ticks_msec() * 0.012) * 3.5 if absf(velocity.x) > 5.0 and not airborne else 0.0
	var tuck: float = -4.0 if airborne else 0.0
	draw_circle(pos + Vector2(0, 19), 14, Color(0.1,0.1,0.1,0.25))
	draw_line(pos+Vector2(-5*flip,3),pos+Vector2(-11*flip+stride,15+tuck),Color("292d31"),7)
	draw_line(pos+Vector2(-11*flip+stride,15+tuck),pos+Vector2(-9*flip+stride,20+tuck),Color("31343a"),6)
	draw_line(pos+Vector2(6*flip,3),pos+Vector2(11*flip-stride,15+tuck),Color("292d31"),7)
	draw_line(pos+Vector2(11*flip-stride,15+tuck),pos+Vector2(13*flip-stride,20+tuck),Color("31343a"),6)
	var pack_x: float = pos.x - 15.0 if flip > 0.0 else pos.x + 11.0
	draw_rect(Rect2(pack_x,pos.y-3,4,13), Color("403f39"), true)
	draw_rect(Rect2(pos.x-12,pos.y-3,24,19), Color("786c4b"), true)
	draw_rect(Rect2(pos.x-10,pos.y+1,20,9), Color("5f583f"), true)
	draw_rect(Rect2(pos.x-12,pos.y-3,24,3), Color("b2a071"), true)
	draw_rect(Rect2(pos.x-8,pos.y+1,7,7), Color("d0b565"))
	draw_line(pos+Vector2(-8,-2),pos+Vector2(5,13),Color("d7c69c"),2)
	draw_line(pos+Vector2(8,-2),pos+Vector2(-5,13),Color("d7c69c"),2)
	draw_circle(pos+Vector2(0,-18), 14, Color("e5b28a"))
	draw_circle(pos+Vector2(-6*flip,-20), 2.0, Color("ca9473"))
	draw_arc(pos+Vector2(0,-19), 15, PI, TAU, 12, Color("332f2a"), 6)
	draw_rect(Rect2(pos.x-14,pos.y-32,28,7), Color("485444"), true)
	draw_rect(Rect2(pos.x-7,pos.y-37,14,7), Color("667253"), true)
	draw_circle(pos+Vector2(5*flip,-17), 2.0, Color("232b2d"))
	draw_line(pos+Vector2(3*flip,-11),pos+Vector2(7*flip,-10),Color("965f51"),1.5)
	var gun_direction: Vector2 = aim_override.normalized() if aim_override.length() > 0.01 else _current_aim_direction(pos, false)
	var gun_side: Vector2 = Vector2(-gun_direction.y,gun_direction.x)
	var gun_start: Vector2 = pos + Vector2(6.0*flip,-8.0)
	var gun_lengths: Array[float] = [24.0,32.0,27.0,42.0,34.0]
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
	# Normalized class proportions keep all enemies cohesive and grounded on terrain.
	var kinds: Array[float] = [0.92, 1.12, 0.96, 1.00, 1.06]
	var kind: int = posmod(variant, kinds.size())
	var size: float = 1.65 if boss else (kinds[kind] * (1.08 if advanced else 1.0))
	var flip: float = -1.0 if facing < 0.0 else 1.0
	var uniform: Color = ENEMY_UNIFORMS[kind]
	if advanced: uniform = Color("713d49")
	if boss: uniform = Color("492d39")
	var skin: Color = ENEMY_SKINS[kind]
	var helmet: Color = Color("b83e44") if boss else uniform.darkened(0.34)
	# Anchor boots (center.y + 20 * size) directly to terrain height (pos.y + 18).
	var center: Vector2 = pos + Vector2(0.0, 18.0 - 20.0 * size)
	var bob: float = sin(Time.get_ticks_msec()*0.009 + float(kind)) * 1.0
	var stride: float = sin(Time.get_ticks_msec()*0.014 + float(kind)) * 3.0 * size
	draw_circle(Vector2(pos.x, pos.y + 18.0), 14.0 * size, Color(0.08,0.09,0.08,0.30))
	# Different leg spacing and body widths make the classes readable at a glance.
	var leg_spread: float = (8.5 if kind == 1 else 6.0) * size
	draw_line(center+Vector2(-4*flip*size,5*size),center+Vector2(-leg_spread*flip+stride,16*size),Color("252a2e"),6.0*size)
	draw_line(center+Vector2(-leg_spread*flip+stride,16*size),center+Vector2((-leg_spread-2)*flip+stride,20*size),Color("171c20"),6.0*size)
	draw_line(center+Vector2(4*flip*size,5*size),center+Vector2(leg_spread*flip-stride,16*size),Color("252a2e"),6.0*size)
	draw_line(center+Vector2(leg_spread*flip-stride,16*size),center+Vector2((leg_spread+2)*flip-stride,20*size),Color("171c20"),6.0*size)
	# Backpacks and armor shapes vary by soldier class.
	var body_width: float = [20.0,28.0,20.0,23.0,25.0][kind] * size
	var body_height: float = [19.0,22.0,22.0,22.0,20.0][kind] * size
	var pack_x: float = (center.x - body_width * 0.5 - 5.0 * size) if flip > 0.0 else (center.x + body_width * 0.5 - 2.0 * size)
	draw_rect(Rect2(pack_x,center.y-1*size,7*size,14*size),helmet,true)
	if kind == 1:
		draw_rect(Rect2(center.x-body_width*0.5,center.y-5*size,body_width,body_height),uniform,true)
		draw_circle(center+Vector2(-body_width*0.46,0),6*size,uniform.lightened(0.12))
		draw_circle(center+Vector2(body_width*0.46,0),6*size,uniform.lightened(0.12))
	elif kind == 2:
		draw_colored_polygon(PackedVector2Array([center+Vector2(-body_width*0.4,-5*size),center+Vector2(body_width*0.4,-5*size),center+Vector2(body_width*0.5,body_height*0.45),center+Vector2(0,body_height),center+Vector2(-body_width*0.5,body_height*0.45)]),uniform)
	else:
		draw_rect(Rect2(center.x-body_width*0.5,center.y-5*size,body_width,body_height),uniform,true)
	# Class-specific chest equipment.
	match kind:
		0: # Scout: bright scarf and a small shoulder radio.
			draw_rect(Rect2(center.x-8*size,center.y-2*size,16*size,5*size),Color("52c1bd"),true)
			draw_rect(Rect2(center.x+body_width*0.22,center.y-2*size,5*size,7*size),Color("30373a"),true)
		1: # Heavy: layered chest plate and shoulder guards.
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
	var head_radius: float = (13.0 if kind == 1 else (11.0 if kind == 2 else 12.0)) * size
	var head: Vector2 = center+Vector2(0,-18*size+bob)
	if kind == 2:
		draw_colored_polygon(PackedVector2Array([head+Vector2(-head_radius*1.25,-head_radius*0.1),head+Vector2(0,-head_radius*1.6),head+Vector2(head_radius*1.25,-head_radius*0.1),head+Vector2(head_radius,head_radius*1.4),head+Vector2(-head_radius,head_radius*1.4)]),helmet)
	else:
		draw_circle(head,head_radius,skin)
	if kind == 0:
		draw_arc(head+Vector2(0,-2*size),head_radius*1.15,PI,TAU,12,helmet,5*size)
		draw_circle(head+Vector2(0,-head_radius),3.0*size,Color("79c8bd"))
	elif kind == 1:
		draw_rect(Rect2(head.x-head_radius*1.35,head.y-head_radius*0.65,head_radius*2.7,head_radius*0.75),helmet,true)
		draw_rect(Rect2(head.x-head_radius*1.5,head.y,head_radius*3.0,4*size),Color("252b30"),true)
	elif kind == 2:
		draw_arc(head,head_radius*1.3,PI,TAU,12,helmet,6*size)
	elif kind == 3:
		draw_rect(Rect2(head.x-head_radius,head.y-head_radius*0.85,head_radius*2,head_radius*0.55),Color("e7e2ca"),true)
		draw_rect(Rect2(head.x-2*size,head.y-head_radius*0.8,4*size,10*size),Color("c94e4c"),true)
	else:
		draw_colored_polygon(PackedVector2Array([head+Vector2(-head_radius*1.2,0),head+Vector2(-head_radius*0.6,-head_radius*1.45),head+Vector2(head_radius*1.2,-head_radius*0.85),head+Vector2(head_radius*1.1,0)]),helmet)
	# Eye, face wrap, or illuminated elite visor.
	if advanced:
		draw_rect(Rect2(head.x-head_radius*0.8,head.y-2*size,head_radius*1.6,4*size),Color("ffd363"),true)
	else:
		draw_circle(head+Vector2(4*flip*size,-2*size),1.8*size,Color("202528"))
	if kind == 4 and not advanced:
		draw_rect(Rect2(head.x-head_radius,head.y+2*size,head_radius*2,5*size),Color("333638"),true)
	# Individual weapon silhouettes: heavy carbine, long sniper rifle, medical sidearm.
	var aim_direction: Vector2 = Vector2(flip,0.0)
	var weapon_length: float = [22.0,27.0,38.0,21.0,28.0][kind] * size
	var gun_start: Vector2 = center+Vector2(7*flip*size,-7*size)
	var gun_end: Vector2 = gun_start+aim_direction*weapon_length
	draw_line(gun_start,gun_end,Color("20262a"),6.5*size if kind == 1 else 4.5*size)
	draw_line(gun_start+Vector2(4*flip*size,-2*size),gun_end-Vector2(3*flip*size,-2*size),Color("9ba29b"),1.5*size)
	if advanced:
		draw_circle(gun_end,4.5*size,Color(1.0,0.35,0.2,0.35))
	if damaged:
		draw_circle(center+Vector2(0,-8*size),body_width*0.65,Color(1.0,0.28,0.16,0.42))
	# Persistent health bars sit consistently above the head; hp < 0 hides bar (title backdrop).
	if hp < 0.0: return
	var bar_top: float = head.y - head_radius * 1.5 - 10.0
	if boss:
		draw_rect(Rect2(center.x-66,bar_top-12,132,12),Color("17191d"),true)
		draw_rect(Rect2(center.x-64,bar_top-10,128*clampf(hp,0.0,1.0),8),Color("ff594e") if hp > 0.3 else Color("ffb249"),true)
		draw_string(ui_font,Vector2(center.x-66,bar_top-18),"COMMANDER",HORIZONTAL_ALIGNMENT_CENTER,132,12,Color("ffe0b4"))
	else:
		var bar_w: float = 34.0 * size
		draw_rect(Rect2(center.x-bar_w*0.5,bar_top,bar_w,5.0),Color("302d2c"),true)
		draw_rect(Rect2(center.x-bar_w*0.5+1.0,bar_top+1.0,(bar_w-2.0)*clampf(hp,0.0,1.0),3.0),Color("72e28b") if hp > 0.35 else Color("f06b58"),true)

func _hud_pause_button_rect() -> Rect2:
	return Rect2(1206.0,12.0,58.0,60.0)

func _weapon_slot_rect(index: int) -> Rect2:
	return Rect2(762.0+float(index)*102.0,662.0,94.0,44.0)

func _weapon_slot_at(point: Vector2) -> int:
	for i in WEAPON_NAMES.size():
		if _weapon_slot_rect(i).has_point(point): return i
	return -1

func _draw_hud() -> void:
	var full: Rect2 = _full_ui_rect()
	draw_rect(Rect2(full.position.x,0.0,full.size.x,86.0),Color(0.045,0.075,0.082,0.92),true)
	draw_rect(Rect2(full.position.x,84.0,full.size.x,2.0),Color(0.22,0.31,0.28,0.68),true)
	var mission_name: String = "WARZONE ARENA" if match_mode == "battle_royale" else LEVELS[level_index].name
	draw_string(ui_font,Vector2(84,28),"BATTLE RUSH  |  %s" % mission_name,HORIZONTAL_ALIGNMENT_LEFT,324,15,Color("f5e4bd"))
	var objective_text: String
	if net_role == "spectator":
		objective_text = "SPECTATING  |  %s" % str(player.get("name","RANGER")).to_upper()
	elif match_mode == "battle_royale":
		objective_text = "LAST SOLDIER STANDING  |  %02d ALIVE" % _battle_royale_alive_count()
	elif extraction_open:
		objective_text = "REACH THE EXTRACTION BEACON"
	else:
		objective_text = "ELIMINATE HOSTILES  %02d / %02d" % [kills, level_enemy_total]
	draw_string(ui_font,Vector2(84,50),objective_text,HORIZONTAL_ALIGNMENT_LEFT,324,12,Color("b4c5bd"))
	draw_string(ui_font,Vector2(84,70),("ONLINE  |  %s" % ("HOST" if net_host else "CLIENT")) if net_active else "SOLO OPERATION",HORIZONTAL_ALIGNMENT_LEFT,324,12,Color("7f968b"))
	_draw_bar(Vector2(424,26),200,14,player.health/100.0,Color("da574e"),"HEALTH","%d" % int(round(player.health)))
	_draw_bar(Vector2(424,62),200,14,player.fuel/100.0,Color("e7b849"),"JETPACK","%d%%" % int(round(player.fuel)))
	var hud_stats := [
		["KILLS", "%02d / %02d" % [kills, level_enemy_total]],
		["SCORE", "%05d" % score],
		["TIME", _format_elapsed(level_elapsed)]
	]
	for i in hud_stats.size():
		var stat_rect := Rect2(656.0 + float(i) * 108.0, 12.0, 96.0, 60.0)
		draw_rect(stat_rect,Color("131d21",0.92),true)
		draw_rect(stat_rect,Color("354742"),false,1.0)
		draw_string(ui_font,Vector2(stat_rect.position.x,stat_rect.position.y+20),hud_stats[i][0],HORIZONTAL_ALIGNMENT_CENTER,stat_rect.size.x,11,Color("92a89d"))
		draw_string(ui_font,Vector2(stat_rect.position.x,stat_rect.position.y+48),hud_stats[i][1],HORIZONTAL_ALIGNMENT_CENTER,stat_rect.size.x,17,Color("f2e4c7"))
	var weapon_card := Rect2(990.0,12.0,204.0,60.0)
	draw_rect(weapon_card,Color("182226",0.96),true)
	draw_rect(weapon_card,Color("d5a54e"),false,2.0)
	var badge_rect := Rect2(1002.0,26.0,32.0,32.0)
	draw_rect(badge_rect,Color("323d3a"),true)
	draw_rect(badge_rect,Color("687972"),false,1.0)
	draw_string(ui_font,Vector2(badge_rect.position.x,badge_rect.position.y+22),"%d" % (weapon+1),HORIZONTAL_ALIGNMENT_CENTER,badge_rect.size.x,18,Color("f4dbab"))
	draw_string(ui_font,Vector2(1044,34),WEAPON_NAMES[weapon],HORIZONTAL_ALIGNMENT_LEFT,140,14,Color("f6d070"))
	draw_string(ui_font,Vector2(1044,56),("RELOADING..." if reload_timer > 0 else ("AMMO  INF" if weapon == 0 else "AMMO  %s / %s" % [ammo[weapon], reserve_ammo[weapon]])),HORIZONTAL_ALIGNMENT_LEFT,140,13,Color("ecdfc4"))
	var pause_rect: Rect2 = _hud_pause_button_rect()
	var pause_hover: bool = pause_rect.has_point(ui_mouse)
	draw_rect(pause_rect,Color("314246") if pause_hover else Color("233034"),true)
	draw_rect(pause_rect,Color("c8d8ce") if pause_hover else Color("85988e"),false,2.0)
	draw_rect(Rect2(pause_rect.position.x+19.0,pause_rect.position.y+17.0,7.0,26.0),Color("fff1d2"),true)
	draw_rect(Rect2(pause_rect.position.x+32.0,pause_rect.position.y+17.0,7.0,26.0),Color("fff1d2"),true)
	if match_mode == "battle_royale":
		var zone_color: Color = Color("64e5dc") if battle_royale_elapsed < 22.0 else Color("ff795e")
		var zone_status: String = "ZONE SHRINKS IN %02ds" % maxi(0,int(22.0-battle_royale_elapsed)) if battle_royale_elapsed < 22.0 else "SAFE ZONE CLOSING"
		var zone_pill := Rect2(480.0,96.0,320.0,30.0)
		draw_rect(zone_pill,Color(0.05,0.08,0.09,0.88),true)
		draw_rect(zone_pill,Color(zone_color.r,zone_color.g,zone_color.b,0.65),false,1.5)
		draw_string(ui_font,Vector2(zone_pill.position.x,zone_pill.position.y+21),zone_status,HORIZONTAL_ALIGNMENT_CENTER,zone_pill.size.x,14,zone_color)
	if match_mode == "campaign" and net_active and room_players.size() > 1:
		var squad_rows: int = mini(room_players.size(),5)
		var squad_rect := Rect2(990.0,94.0,274.0,26.0+float(squad_rows)*20.0)
		draw_rect(squad_rect,Color(0.04,0.07,0.08,0.86),true)
		draw_rect(squad_rect,Color("3a4b46"),false,1.0)
		draw_string(ui_font,squad_rect.position+Vector2(12,18),"SQUAD",HORIZONTAL_ALIGNMENT_LEFT,80,12,Color("d7b86b"))
		var row: int = 0
		for key in room_players.keys():
			if row >= 5: break
			var marker: String = " | HOST" if str(key) == "1" else ""
			draw_string(ui_font,squad_rect.position+Vector2(70,18+float(row)*20),"%s%s" % [str(room_players[key]),marker],HORIZONTAL_ALIGNMENT_LEFT,192,12,Color("c6d2ca"))
			row += 1
	if _should_draw_touch_controls():
		_draw_touch_controls()
	else:
		_draw_weapon_slots()
		var controls_hint: String = "LS/DPAD MOVE   RS AIM   A JUMP   L2/B JET   R2/X FIRE   Y RELOAD   LB/RB WPN   START PAUSE" if gamepad_active else "A/D MOVE   SPACE JUMP   SHIFT JET   LMB FIRE   R RELOAD   ESC PAUSE"
		draw_string(ui_font,Vector2(20,690),controls_hint,HORIZONTAL_ALIGNMENT_LEFT,720,12,Color(0.80,0.86,0.82,0.78))
	if player.health <= 30.0:
		var pulse: float = 0.5+0.5*sin(menu_time*7.0)
		draw_rect(full,Color(0.55,0.04,0.03,0.06+0.05*pulse),true)

func _draw_spectator_banner() -> void:
	var banner := Rect2(380.0,96.0,520.0,38.0)
	draw_rect(banner,Color(0.06,0.09,0.11,0.92),true)
	draw_rect(banner,Color("d99e63"),false,1.5)
	var label: String = "SPECTATING  |  %s  |  ESC FOR MENU" % str(player.get("name","RANGER")).to_upper() if net_role == "spectator" else "ELIMINATED  |  SPECTATING  |  ESC FOR MENU"
	draw_string(ui_font,Vector2(banner.position.x+12,banner.position.y+25),label,HORIZONTAL_ALIGNMENT_CENTER,banner.size.x-24,14,Color("ffcf9c"))

func _draw_weapon_slots() -> void:
	var short_names: Array[String] = ["PISTOL","RIFLE","SHOTGUN","SNIPER","MACHINE"]
	for i in WEAPON_NAMES.size():
		var slot: Rect2 = _weapon_slot_rect(i)
		var active: bool = i == weapon
		draw_rect(slot,Color("1c282c",0.95) if active else Color("141d20",0.90),true)
		draw_rect(slot,Color("e5b252") if active else Color("54635e"),false,2.0 if active else 1.5)
		draw_string(ui_font,Vector2(slot.position.x+8,slot.position.y+17),"%d" % (i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("e9bf6b") if active else Color("9eb0a6"))
		draw_string(ui_font,Vector2(slot.position.x+8,slot.position.y+35),short_names[i],HORIZONTAL_ALIGNMENT_LEFT,slot.size.x-16,13,Color("fff2d4") if active else Color("cfd9d2"))

func _draw_touch_controls() -> void:
	var layout: Dictionary = _touch_layout()
	# Left-hand movement cluster: crisp LEFT / RIGHT arrow buttons (never triggers fire).
	_draw_touch_arrow_button(layout["left"], -1.0, touch_move_left)
	_draw_touch_arrow_button(layout["right"], 1.0, touch_move_right)
	# Bottom utility cluster: weapon switcher & reload, grouped tightly away from thumbs.
	_draw_touch_icon_button(layout["weapon"], 38.0, "weapon", "WPN %d" % (weapon+1), false, Color("d5a54e"))
	_draw_touch_icon_button(layout["reload"], 38.0, "reload", "RELOAD", reload_timer > 0.0, Color("7eb3bf"))
	# Right-hand primary action: 360-degree Fire Analog stick with vector reticle icon.
	_draw_touch_fire_analog(layout["fire"], 68.0)
	# Right-edge vertical mobility column: JUMP and JET aligned cleanly on the outer arc.
	_draw_touch_icon_button(layout["jump"], 44.0, "jump", "JUMP", touch_jump or touch_jump_pressed, Color("e6e4d5"))
	_draw_touch_icon_button(layout["jet"], 44.0, "jet", "JET", touch_jet, Color("f0b94b"))

func _draw_touch_arrow_button(rect: Rect2, dir: float, pressed: bool) -> void:
	var center: Vector2 = rect.get_center()
	var bg: Color = Color(0.18,0.26,0.28,0.82) if pressed else Color(0.05,0.09,0.10,0.62)
	var border: Color = Color("f0c369") if pressed else Color(0.76,0.83,0.79,0.72)
	var arrow_color: Color = Color("fff3d8") if pressed else Color("dce6df")
	draw_rect(Rect2(rect.position + Vector2(0, 3), rect.size), Color(0,0,0,0.28), true)
	draw_rect(rect, bg, true)
	draw_rect(rect, border, false, 2.5 if pressed else 2.0)
	var tip := center + Vector2(18.0 * dir, 0.0)
	var top_pt := center + Vector2(-12.0 * dir, -17.0)
	var bot_pt := center + Vector2(-12.0 * dir, 17.0)
	var inner_notch := center + Vector2(-5.0 * dir, 0.0)
	draw_colored_polygon(PackedVector2Array([tip, top_pt, inner_notch, bot_pt]), arrow_color)

func _draw_touch_fire_analog(center: Vector2, outer_radius: float) -> void:
	var accent: Color = Color("e8644c")
	var active: bool = touch_fire
	var knob_pos: Vector2 = center + touch_aim_vector * 44.0
	# Soft drop shadow + dark translucent base dial.
	draw_circle(center + Vector2(0, 3), outer_radius + 1.0, Color(0,0,0,0.26))
	draw_circle(center, outer_radius, Color(0.05,0.08,0.09,0.58))
	draw_circle(center, outer_radius - 6.0, Color(accent.r, accent.g, accent.b, 0.16 if active else 0.08))
	draw_arc(center, outer_radius - 2.0, 0.0, TAU, 56, Color("ff9f80") if active else Color(0.92,0.76,0.70,0.78), 3.0)
	# Subtle 4-way dial ticks on the outer ring.
	for i in 4:
		var a: float = float(i) * PI * 0.5
		var d := Vector2(cos(a), sin(a))
		draw_line(center + d * (outer_radius - 11.0), center + d * (outer_radius - 4.0), Color(1,0.92,0.85,0.45), 2.0)
	# Directional arc along the outer rim when dragging to aim.
	if active and touch_aim_vector.length() > 0.15:
		var aim_angle: float = touch_aim_vector.angle()
		draw_arc(center, outer_radius - 2.0, aim_angle - 0.55, aim_angle + 0.55, 20, Color("ffd17a"), 4.5)
	# Movable inner thumb knob with crisp vector crosshair/fire reticle icon.
	var knob_r: float = 28.0
	draw_circle(knob_pos + Vector2(0, 2), knob_r, Color(0,0,0,0.32))
	draw_circle(knob_pos, knob_r, Color("c44734") if active else Color("8c382c"))
	draw_arc(knob_pos, knob_r - 1.5, 0.0, TAU, 36, Color("ffe8c2") if active else Color("f0b79e"), 2.5)
	var icon_col: Color = Color("fff6e0")
	draw_arc(knob_pos, 10.5, 0.0, TAU, 28, icon_col, 2.2)
	draw_line(knob_pos + Vector2(-16.0, 0.0), knob_pos + Vector2(-6.5, 0.0), icon_col, 2.2)
	draw_line(knob_pos + Vector2(6.5, 0.0), knob_pos + Vector2(16.0, 0.0), icon_col, 2.2)
	draw_line(knob_pos + Vector2(0.0, -16.0), knob_pos + Vector2(0.0, -6.5), icon_col, 2.2)
	draw_line(knob_pos + Vector2(0.0, 6.5), knob_pos + Vector2(0.0, 16.0), icon_col, 2.2)
	draw_circle(knob_pos, 2.6, Color("ffd36a") if active else icon_col)

func _draw_touch_icon_button(center: Vector2, radius: float, icon: String, label: String, pressed: bool, accent: Color) -> void:
	draw_circle(center + Vector2(0, 3), radius, Color(0,0,0,0.26))
	draw_circle(center, radius, Color(0.05,0.08,0.09,0.62))
	draw_circle(center, radius - 4.0, Color(accent.r, accent.g, accent.b, 0.38 if pressed else 0.16))
	draw_arc(center, radius - 1.5, 0.0, TAU, 40, accent.lightened(0.25) if pressed else Color(0.88,0.91,0.87,0.82), 2.5)
	var ic := Color("fff5dc")
	var ic_pos := center + Vector2(0.0, -7.0)
	match icon:
		"jump":
			draw_polyline(PackedVector2Array([ic_pos + Vector2(-9, 3), ic_pos + Vector2(0, -7), ic_pos + Vector2(9, 3)]), ic, 2.8, true)
			draw_line(ic_pos + Vector2(0, -6), ic_pos + Vector2(0, 8), ic, 2.6)
		"jet":
			draw_polyline(PackedVector2Array([ic_pos + Vector2(-9, -1), ic_pos + Vector2(0, -9), ic_pos + Vector2(9, -1)]), ic, 2.6, true)
			draw_polyline(PackedVector2Array([ic_pos + Vector2(-9, 6), ic_pos + Vector2(0, -2), ic_pos + Vector2(9, 6)]), Color("ffd36a"), 2.6, true)
		"reload":
			draw_arc(ic_pos, 8.0, -0.5, TAU - 1.4, 24, ic, 2.4)
			var tip := ic_pos + Vector2(cos(-0.5), sin(-0.5)) * 8.0
			draw_colored_polygon(PackedVector2Array([tip + Vector2(3, 1), tip + Vector2(-3, -5), tip + Vector2(-4, 3)]), ic)
		"weapon":
			draw_rect(Rect2(ic_pos.x - 10.0, ic_pos.y - 3.5, 18.0, 5.5), ic, true)
			draw_rect(Rect2(ic_pos.x - 5.0, ic_pos.y + 1.5, 5.0, 6.5), ic, true)
			draw_rect(Rect2(ic_pos.x + 8.0, ic_pos.y - 2.5, 4.0, 3.0), Color("f0c369"), true)
	draw_string(ui_font, center + Vector2(-radius, 18.0), label, HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, 11, Color("f6ebd0"))

func _draw_bar(pos: Vector2, width: float, height: float, value: float, color: Color, label: String, readout: String = "") -> void:
	draw_string(ui_font, pos+Vector2(0,-4), label, HORIZONTAL_ALIGNMENT_LEFT, width*0.65, 12, Color("c5d0c9"))
	if not readout.is_empty():
		draw_string(ui_font, pos+Vector2(width*0.5,-4), readout, HORIZONTAL_ALIGNMENT_RIGHT, width*0.5, 12, Color("ece1c8"))
	draw_rect(Rect2(pos.x-2,pos.y-2,width+4,height+4), Color("101719",0.92), true)
	draw_rect(Rect2(pos.x,pos.y,width,height), Color("263035"), true)
	var fill_width: float = (width-4)*clampf(value,0,1)
	if fill_width > 0.0:
		draw_rect(Rect2(pos.x+2,pos.y+2,fill_width,height-4), color, true)
		draw_rect(Rect2(pos.x+2,pos.y+2,fill_width,2), color.lightened(0.28), true)

func _panel(title: String, panel_rect: Rect2 = Rect2(340,120,600,490)) -> void:
	draw_rect(_full_ui_rect(),Color(0.02,0.04,0.05,0.74),true)
	_draw_panel_rect(panel_rect)
	draw_string(ui_font,Vector2(panel_rect.position.x+20,panel_rect.position.y+58),title,HORIZONTAL_ALIGNMENT_CENTER,panel_rect.size.x-40,30,Color("f4dbab"))

func _draw_overlay(title: String, options: Array) -> void:
	_panel(title)
	for i in options.size():
		var y := 280 + i*72
		if title in ["MISSION COMPLETE", "BATTLE ROYALE CHAMPION"] and i < (2 if title == "MISSION COMPLETE" else 1):
			var font_size: int = 20 if i == 0 else 16
			var text_color: Color = Color("d2dbc9") if i == 0 else Color("aebfb7")
			draw_string(ui_font, Vector2(380,y), options[i], HORIZONTAL_ALIGNMENT_CENTER, 520, font_size, text_color)
		else:
			_button(Rect2(445,y-35,390,48), options[i], i == (2 if title == "MISSION COMPLETE" else 1))

func _format_elapsed(seconds: float) -> String:
	var total_seconds: int = maxi(0,int(seconds))
	return "%02d:%02d" % [floori(float(total_seconds)/60.0),total_seconds%60]

func _menu_button_rect(index: int) -> Rect2:
	return Rect2(686.0,282.0+float(index)*60.0,494.0,48.0)

func _draw_menu() -> void:
	_draw_title_background()
	if corner_logo != null:
		var emblem_rect := Rect2(72.0,48.0,86.0,86.0)
		draw_circle(emblem_rect.get_center(),46.0,Color(0.015,0.035,0.035,0.42))
		draw_texture_rect(corner_logo,emblem_rect,false,Color(1.0,1.0,1.0,0.96))
	draw_string(ui_font,Vector2(174,92),"BATTLE",HORIZONTAL_ALIGNMENT_LEFT,-1,50,Color("f7e7c6"))
	draw_string(ui_font,Vector2(174,134),"RUSH",HORIZONTAL_ALIGNMENT_LEFT,-1,46,Color("e7ab4c"))
	draw_string(ui_font,Vector2(72,166),"RANGER OPERATIONS  |  TACTICAL 2D COMBAT",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("b9c9bf"))
	var hero := Rect2(72,192,550,444)
	var hero_texture: Texture2D = load(MISSION_BACKDROPS[clampi(unlocked_level,0,LEVELS.size()-1)]) as Texture2D
	draw_rect(hero.grow(7),Color(0,0,0,0.32),true)
	draw_rect(hero,Color("101a1d"),true)
	if hero_texture != null:
		draw_texture_rect(hero_texture,hero,false)
		draw_rect(hero,Color(0.03,0.06,0.07,0.58),true)
	draw_rect(hero,Color("52665f"),false,1.5)
	draw_rect(Rect2(hero.position,Vector2(hero.size.x,4)),Color("e0a64f"),true)
	draw_string(ui_font,hero.position+Vector2(26,48),LEVELS[unlocked_level].name,HORIZONTAL_ALIGNMENT_LEFT,500,26,Color("f6e4bf"))
	draw_string(ui_font,hero.position+Vector2(26,76),"MISSION %02d OF %02d  |  %s" % [unlocked_level+1,LEVELS.size(),LEVELS[unlocked_level].objective],HORIZONTAL_ALIGNMENT_LEFT,500,13,Color("d8b56d"))
	draw_string(ui_font,hero.position+Vector2(26,104),LEVELS[unlocked_level].description,HORIZONTAL_ALIGNMENT_LEFT,500,14,Color("c8d6cc"))
	var cleared_stars: int = mini(profile_stars,LEVELS.size())
	var footer_band := Rect2(hero.position.x+20,hero.end.y-76,hero.size.x-40,56)
	draw_rect(footer_band,Color(0.05,0.09,0.10,0.84),true)
	draw_rect(footer_band,Color("3c4f49"),false,1.0)
	draw_string(ui_font,footer_band.position+Vector2(16,22),"CAMPAIGN PROGRESS  %02d / %02d MISSIONS" % [mini(unlocked_level+1,LEVELS.size()),LEVELS.size()],HORIZONTAL_ALIGNMENT_LEFT,420,12,Color("d4dfd5"))
	draw_rect(Rect2(footer_band.position.x+16,footer_band.position.y+34,footer_band.size.x-32,8),Color("26312f"),true)
	draw_rect(Rect2(footer_band.position.x+16,footer_band.position.y+34,(footer_band.size.x-32)*clampf(float(unlocked_level+1)/float(LEVELS.size()),0.0,1.0),8),Color("d6a64d"),true)
	var panel := Rect2(658,192,550,444)
	_draw_panel_rect(panel,Color("e0a64f"))
	draw_string(ui_font,Vector2(panel.position.x+28,panel.position.y+44),"OPERATIONS",HORIZONTAL_ALIGNMENT_LEFT,300,22,Color("f4dfb6"))
	draw_string(ui_font,Vector2(panel.position.x+28,panel.position.y+68),"SELECT A DEPLOYMENT CHANNEL",HORIZONTAL_ALIGNMENT_LEFT,420,12,Color("91a59a"))
	_button(_menu_button_rect(0),"CAMPAIGN  |  MISSION %02d" % (unlocked_level+1),true)
	_button(_menu_button_rect(1),"ONLINE OPERATIONS",false)
	_button(_menu_button_rect(2),"SETTINGS & PROFILE",false)
	_button(_menu_button_rect(3),"QUIT GAME",false)
	draw_line(Vector2(panel.position.x+28,536),Vector2(panel.end.x-28,536),Color("33443f"),1.0)
	draw_string(ui_font,Vector2(686,568),"CALLSIGN  |  %s" % _callsign(),HORIZONTAL_ALIGNMENT_LEFT,494,14,Color("d7e2d8"))
	draw_string(ui_font,Vector2(686,596),"RANK  |  %s     STARS  |  %02d" % [("VETERAN" if unlocked_level >= 6 else "FIELD RANGER"),cleared_stars],HORIZONTAL_ALIGNMENT_LEFT,494,13,Color("a8bbb0"))
	draw_string(ui_font,Vector2(72,686),"BUILD 2.0.6  |  SOLO CAMPAIGN  |  ONLINE CO-OP  |  BATTLE ROYALE",HORIZONTAL_ALIGNMENT_LEFT,700,12,Color("9bada2"))
	draw_string(ui_font,Vector2(908,686),"F11  FULLSCREEN",HORIZONTAL_ALIGNMENT_RIGHT,300,12,Color("7f9389"))

func _draw_title_background() -> void:
	var full: Rect2 = _full_ui_rect()
	var left_x: float = full.position.x - 40.0
	var right_x: float = full.end.x + 40.0
	var full_w: float = right_x - left_x
	var sky_top: float = minf(0.0, full.position.y)
	var band_h: float = (600.0 - sky_top) / 12.0
	for band in 12:
		var t: float = float(band)/11.0
		var color: Color = Color("243f3e").lerp(Color("6f8b80"),t)
		draw_rect(Rect2(left_x,sky_top+float(band)*band_h,full_w,band_h+1.0),color,true)
	var sun_center := Vector2(1010,132)
	draw_circle(sun_center,92.0,Color(0.96,0.74,0.38,0.08))
	draw_circle(sun_center,58.0,Color(0.98,0.80,0.45,0.16))
	draw_circle(sun_center,34.0,Color("f2c66b"))
	for cloud_index in 5:
		var cloud_x: float = left_x + fposmod(float(cloud_index)*310.0+menu_time*(4.0+float(cloud_index)),full_w+240.0)-120.0
		var cloud_y: float = 92.0+float(cloud_index%3)*38.0
		draw_circle(Vector2(cloud_x,cloud_y),28.0,Color(0.88,0.93,0.88,0.10))
		draw_circle(Vector2(cloud_x+34,cloud_y+4),22.0,Color(0.88,0.93,0.88,0.09))
		draw_circle(Vector2(cloud_x-30,cloud_y+6),18.0,Color(0.88,0.93,0.88,0.08))
	var far_ridge := PackedVector2Array([Vector2(left_x,470),Vector2(90,390),Vector2(170,430),Vector2(290,330),Vector2(390,408),Vector2(500,350),Vector2(610,420),Vector2(730,320),Vector2(850,402),Vector2(960,345),Vector2(1090,420),Vector2(1200,360),Vector2(right_x,440),Vector2(right_x,620),Vector2(left_x,620)])
	draw_colored_polygon(far_ridge,Color("38534e"))
	var near_ridge := PackedVector2Array([Vector2(left_x,560),Vector2(80,500),Vector2(190,530),Vector2(310,470),Vector2(440,530),Vector2(570,486),Vector2(700,548),Vector2(830,500),Vector2(970,552),Vector2(1110,505),Vector2(1230,550),Vector2(right_x,520),Vector2(right_x,660),Vector2(left_x,660)])
	draw_colored_polygon(near_ridge,Color("2c443f"))
	draw_rect(Rect2(left_x,596,full_w,maxf(124.0, full.end.y - 596.0 + 40.0)),Color("263a35"),true)
	for i in 24:
		var shrub_x: float = float(i)*58.0-16.0
		var shrub_y: float = 590.0+sin(float(i)*2.1)*18.0
		draw_circle(Vector2(shrub_x,shrub_y),8.0+fposmod(float(i*3),6.0),Color("405c4c"))
	for i in 4: _draw_soldier(Vector2(440+i*138,578),1,i%2==1,false,-1.0,i%3)
	draw_rect(full,Color(0.02,0.04,0.045,0.12),true)

func _draw_panel_rect(rect: Rect2, accent: Color = Color("e0a64f")) -> void:
	draw_rect(rect.grow(9),Color(0,0,0,0.34),true)
	draw_rect(rect,Color("101b1e"),true)
	draw_rect(rect,Color("42534e"),false,1.0)
	draw_rect(Rect2(rect.position,Vector2(rect.size.x,4)),accent,true)
	var bracket: float = 18.0
	var bracket_color: Color = Color(accent.r,accent.g,accent.b,0.55)
	draw_line(rect.position+Vector2(10,10),rect.position+Vector2(10+bracket,10),bracket_color,2)
	draw_line(rect.position+Vector2(10,10),rect.position+Vector2(10,10+bracket),bracket_color,2)
	draw_line(Vector2(rect.end.x-10,rect.position.y+10),Vector2(rect.end.x-10-bracket,rect.position.y+10),bracket_color,2)
	draw_line(Vector2(rect.end.x-10,rect.position.y+10),Vector2(rect.end.x-10,rect.position.y+10+bracket),bracket_color,2)

func _button(rect: Rect2, label: String, primary: bool) -> void:
	var hover: bool = rect.has_point(ui_mouse)
	var fill: Color = Color("a65d38") if primary else Color("202e32")
	if hover: fill = fill.lightened(0.10)
	if primary and hover: fill = fill.lightened(0.06)
	draw_rect(Rect2(rect.position+Vector2(0,3),rect.size),Color(0,0,0,0.28),true)
	draw_rect(rect,fill,true)
	draw_rect(rect,Color("f0c369") if primary else (Color("9fb5a8") if hover else Color("4b5d57")),false,2.0 if primary else 1.5)
	var font_size: int = 16 if rect.size.y >= 44.0 else 14
	draw_string(ui_font,rect.position+Vector2(14,rect.size.y*0.5+float(font_size)*0.36),label,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x-28,font_size,Color("fff3d8"))

func _draw_settings() -> void:
	_draw_title_background()
	_draw_panel_rect(Rect2(270,68,740,584))
	draw_string(ui_font,Vector2(0,118),"SETTINGS & PROFILE",HORIZONTAL_ALIGNMENT_CENTER,W,30,Color("f4dbab"))
	draw_string(ui_font,Vector2(320,162),"AUDIO MIX",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("d8b56d"))
	draw_line(Vector2(320,170),Vector2(960,170),Color("3c4d48"),1)
	_draw_audio_slider(_settings_slider_row_y(0),"BACKGROUND MUSIC","music")
	_draw_audio_slider(_settings_slider_row_y(1),"WEAPON / SHOOTING SFX","shooting")
	_draw_audio_slider(_settings_slider_row_y(2),"EXPLOSION SFX","explosions")
	_draw_audio_slider(_settings_slider_row_y(3),"ENVIRONMENT / MOVEMENT","environment")
	draw_string(ui_font,Vector2(320,392),"GAME & DISPLAY",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("d8b56d"))
	draw_line(Vector2(320,400),Vector2(960,400),Color("3c4d48"),1)
	_button(_settings_toggle_rect(0, 0),"MUTE: %s" % ("ON" if audio_muted else "OFF"),audio_muted)
	_button(_settings_toggle_rect(1, 0),"SCREEN SHAKE: %s" % ("ON" if screen_shake_enabled else "OFF"),screen_shake_enabled)
	_button(_settings_toggle_rect(0, 1),"FULLSCREEN: %s" % ("ON" if fullscreen_enabled else "OFF"),fullscreen_enabled)
	_button(_settings_toggle_rect(1, 1),"TOUCH PREVIEW: %s" % ("ON" if touch_controls_preview else "OFF"),touch_controls_preview)
	draw_string(ui_font,Vector2(320,548),"CALLSIGN",HORIZONTAL_ALIGNMENT_LEFT,260,15,Color("d8e1d6"))
	draw_string(ui_font,Vector2(320,568),"2-16 LETTERS, NUMBERS, SPACES, _ - .",HORIZONTAL_ALIGNMENT_LEFT,270,12,Color("8fa198"))
	_button(_settings_back_rect(),"BACK",false)

func _draw_audio_slider(row_y: float, label: String, category: String) -> void:
	draw_string(ui_font, Vector2(320,row_y+15), label, HORIZONTAL_ALIGNMENT_LEFT, 270, 15, Color("d8e1d6"))
	var value: float = float(audio_levels[category])
	draw_rect(Rect2(600,row_y+2,290,16),Color("202a2e"),true)
	draw_rect(Rect2(600,row_y+2,290,16),Color("3a4a47"),false,1.0)
	draw_rect(Rect2(604,row_y+5,282*value,10),Color("d5a54e"),true)
	draw_circle(Vector2(604+282*value,row_y+10),9,Color("fff0ce"))
	draw_string(ui_font,Vector2(900,row_y+15),"%d%%" % int(round(value*100)),HORIZONTAL_ALIGNMENT_RIGHT,60,14,Color("e9ddc1"))

func _lobby_tab_rect(index: int) -> Rect2:
	return Rect2(70.0 + float(index)*288.0,120.0,276.0,42.0)

func _room_card_rect(index: int) -> Rect2:
	return Rect2(110.0,248.0 + float(index)*66.0,674.0,58.0)

func _draw_lobby() -> void:
	_draw_title_background()
	draw_string(ui_font,Vector2(0,66),"ONLINE OPERATIONS",HORIZONTAL_ALIGNMENT_CENTER,W,30,Color("f4dbab"))
	draw_string(ui_font,Vector2(0,94),"ONLINE RELAY  |  JOIN BY ROOM CODE OR PUBLIC LIST  |  UP TO 8 PLAYERS",HORIZONTAL_ALIGNMENT_CENTER,W,13,Color("bdc8be"))
	_button(_lobby_back_rect(),"MAIN MENU",false)
	var tab_names: Array = ["BROWSE ROOMS","HOST ROOM","DIRECT JOIN","ROOM"]
	for i in 4:
		_button(_lobby_tab_rect(i),tab_names[i],lobby_tab == ["browse","host","direct","room"][i])
	if lobby_tab == "browse": _draw_browse_tab()
	elif lobby_tab == "host": _draw_host_tab()
	elif lobby_tab == "direct": _draw_direct_tab()
	else: _draw_room_tab()
	if lobby_tab != "room":
		draw_string(ui_font,Vector2(0,684),net_status,HORIZONTAL_ALIGNMENT_CENTER,W,13,Color("e4ca8f"))

func _draw_browse_tab() -> void:
	_draw_panel_rect(Rect2(70,176,1140,476))
	draw_rect(Rect2(94,198,706,432),Color("111a1d"),true)
	draw_rect(Rect2(94,198,706,432),Color("344540"),false,1.0)
	draw_rect(Rect2(820,198,366,432),Color("182428"),true)
	draw_rect(Rect2(820,198,366,432),Color("344540"),false,1.0)
	draw_string(ui_font,Vector2(112,226),"PUBLIC ROOMS",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("f0e0be"))
	draw_line(Vector2(110,236),Vector2(784,236),Color("2f3f3b"),1.0)
	draw_string(ui_font,Vector2(838,226),"ROOM DETAILS",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("f0e0be"))
	draw_line(Vector2(838,236),Vector2(1168,236),Color("2f3f3b"),1.0)
	if room_list.is_empty():
		draw_string(ui_font,Vector2(112,296),"No public rooms online right now.",HORIZONTAL_ALIGNMENT_LEFT,660,16,Color("aebbb1"))
		draw_string(ui_font,Vector2(112,324),"Go to HOST ROOM to create a room and get a 6-character code,",HORIZONTAL_ALIGNMENT_LEFT,660,13,Color("87968c"))
		draw_string(ui_font,Vector2(112,346),"or enter a friend's room code on the right to join.",HORIZONTAL_ALIGNMENT_LEFT,660,13,Color("87968c"))
	for i in mini(room_list.size(),5):
		_draw_room_card(i,room_list[i])
	if selected_room.is_empty():
		draw_string(ui_font,Vector2(838,272),"Select a room to inspect it.",HORIZONTAL_ALIGNMENT_LEFT,330,14,Color("aebbb1"))
		draw_string(ui_font,Vector2(838,300),"Public rooms appear here automatically",HORIZONTAL_ALIGNMENT_LEFT,330,13,Color("87968c"))
		draw_string(ui_font,Vector2(838,320),"when players host a match online.",HORIZONTAL_ALIGNMENT_LEFT,330,13,Color("87968c"))
		draw_string(ui_font,Vector2(838,354),"Have a private code? Type it below",HORIZONTAL_ALIGNMENT_LEFT,330,13,Color("a4b6ab"))
		draw_string(ui_font,Vector2(838,374),"and press JOIN BY CODE.",HORIZONTAL_ALIGNMENT_LEFT,330,13,Color("a4b6ab"))
	else:
		draw_string(ui_font,Vector2(838,266),str(selected_room.get("name","Ranger Operation")).to_upper(),HORIZONTAL_ALIGNMENT_LEFT,330,16,Color("f5dfb0"))
		draw_string(ui_font,Vector2(838,294),"HOST  %s" % str(selected_room.get("host_name","Ranger")),HORIZONTAL_ALIGNMENT_LEFT,330,13,Color("c8d5ca"))
		var mode_text: String = "BATTLE ROYALE" if str(selected_room.get("mode","campaign")) == "battle_royale" else "CAMPAIGN CO-OP"
		draw_string(ui_font,Vector2(838,318),"MODE  %s" % mode_text,HORIZONTAL_ALIGNMENT_LEFT,330,13,Color("c8d5ca"))
		var mission_index: int = clampi(int(selected_room.get("mission",0)),0,LEVELS.size()-1)
		draw_string(ui_font,Vector2(838,342),"MISSION  %s" % LEVELS[mission_index].name.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,330,13,Color("c8d5ca"))
		draw_string(ui_font,Vector2(838,366),"PLAYERS  %d / %d" % [int(selected_room.get("players",1)),int(selected_room.get("max_players",8))],HORIZONTAL_ALIGNMENT_LEFT,330,13,Color("c8d5ca"))
		var room_code: String = str(selected_room.get("code", selected_room.get("id", "")))
		draw_string(ui_font,Vector2(838,390),"CODE  %s" % room_code,HORIZONTAL_ALIGNMENT_LEFT,330,14,Color("f0c369"))
		var room_state: String = str(selected_room.get("state", "WAITING")).to_upper()
		draw_string(ui_font,Vector2(838,414),"STATUS  %s" % ("IN PROGRESS" if room_state == "PLAYING" else "WAITING IN LOBBY"),HORIZONTAL_ALIGNMENT_LEFT,330,12,Color("ffcf9c" if room_state == "PLAYING" else "91b58e"))
	_button(Rect2(838,430,330,40),"JOIN SELECTED ROOM",not selected_room.is_empty())
	_button(Rect2(838,530,330,40),"JOIN BY CODE",true)
	_button(Rect2(838,580,330,40),"REFRESH ROOMS",false)
	draw_string(ui_font,Vector2(112,612),room_list_status,HORIZONTAL_ALIGNMENT_LEFT,670,12,Color("9fae9f"))

func _draw_room_card(index: int, room: Dictionary) -> void:
	var rect: Rect2 = _room_card_rect(index)
	var selected: bool = not selected_room.is_empty() and str(selected_room.get("id","")) == str(room.get("id",""))
	draw_rect(rect,Color("26353a") if selected else Color("1d292d"),true)
	draw_rect(rect,Color("e0a64f") if selected else Color("344540"),false,1.0)
	if selected: draw_rect(Rect2(rect.position,Vector2(5,rect.size.y)),Color("e0a64f"),true)
	draw_string(ui_font,Vector2(rect.position.x+16,rect.position.y+24),str(room.get("name","Ranger Operation")).to_upper(),HORIZONTAL_ALIGNMENT_LEFT,450,15,Color("f3e3c1"))
	var mode_text: String = "BATTLE ROYALE" if str(room.get("mode","campaign")) == "battle_royale" else "CAMPAIGN"
	var mission_index: int = clampi(int(room.get("mission",0)),0,LEVELS.size()-1)
	draw_string(ui_font,Vector2(rect.position.x+16,rect.position.y+45),"%s  |  %s  |  %s" % [mode_text,LEVELS[mission_index].name.to_upper(),str(room.get("host_name","Ranger"))],HORIZONTAL_ALIGNMENT_LEFT,470,12,Color("aebbb1"))
	draw_string(ui_font,Vector2(rect.position.x+498,rect.position.y+24),"%d / %d" % [int(room.get("players",1)),int(room.get("max_players",8))],HORIZONTAL_ALIGNMENT_RIGHT,160,15,Color("e0a64f"))
	var room_code: String = str(room.get("code", ""))
	var state_text: String = "PLAYING" if str(room.get("state", "WAITING")).to_upper() == "PLAYING" else "WAITING"
	draw_string(ui_font,Vector2(rect.position.x+498,rect.position.y+45),"%s  |  %s" % [room_code, state_text],HORIZONTAL_ALIGNMENT_RIGHT,160,12,Color("ffcf9c" if state_text == "PLAYING" else "91b58e"))

func _draw_host_tab() -> void:
	_draw_panel_rect(Rect2(70,176,1140,476))
	draw_string(ui_font,Vector2(100,238),"CALLSIGN",HORIZONTAL_ALIGNMENT_LEFT,300,15,Color("d8e1d6"))
	draw_string(ui_font,Vector2(100,296),"ROOM NAME",HORIZONTAL_ALIGNMENT_LEFT,300,15,Color("d8e1d6"))
	_button(_host_option_rect(0),"VISIBILITY: %s" % ("PRIVATE" if host_private else "PUBLIC"),host_private)
	_button(_host_option_rect(1),"MODE: %s" % ("BATTLE ROYALE" if match_mode == "battle_royale" else "CAMPAIGN CO-OP"),match_mode == "battle_royale")
	var mission_label: String = "ARENA: WARZONE" if match_mode == "battle_royale" else "LEVEL %02d  |  %s" % [selected_level+1,LEVELS[selected_level].name]
	_button(_host_option_rect(2),mission_label,false)
	var info_box := Rect2(100,406,1080,64)
	draw_rect(info_box,Color("142024"),true)
	draw_rect(info_box,Color("344540"),false,1.0)
	draw_string(ui_font,Vector2(120,432),"CREATE ONLINE ROOM generates a 6-character room code automatically (e.g. K7M-4P2).",HORIZONTAL_ALIGNMENT_LEFT,1040,13,Color("d8e1d6"))
	draw_string(ui_font,Vector2(120,454),"No IP address or port forwarding needed. Public rooms also appear in BROWSE ROOMS.",HORIZONTAL_ALIGNMENT_LEFT,1040,12,Color("92a69c"))
	if net_host:
		_button(Rect2(270,492,350,48),"OPEN ROOM  (%s)" % (host_join_code if not host_join_code.is_empty() else "LIVE"),true)
		_button(Rect2(660,492,350,48),"CLOSE ROOM",false)
	else:
		_button(Rect2(390,492,500,48),"CREATE ONLINE ROOM",true)
	draw_string(ui_font,Vector2(0,584),"Share your room code with friends so they can join from BROWSE ROOMS or DIRECT JOIN.",HORIZONTAL_ALIGNMENT_CENTER,W,13,Color("aebbb1"))
	draw_string(ui_font,Vector2(0,612),"Relay Server: %s" % _relay_ws_url(),HORIZONTAL_ALIGNMENT_CENTER,W,12,Color("8ea896"))

func _draw_direct_tab() -> void:
	_draw_panel_rect(Rect2(70,176,1140,476))
	draw_string(ui_font,Vector2(0,228),"JOIN BY CODE OR LAN",HORIZONTAL_ALIGNMENT_CENTER,W,22,Color("f4dbab"))
	draw_string(ui_font,Vector2(390,266),"ROOM CODE OR LAN IP",HORIZONTAL_ALIGNMENT_LEFT,500,13,Color("c8d4ca"))
	draw_string(ui_font,Vector2(390,338),"LAN UDP PORT (IGNORE FOR ROOM CODE)",HORIZONTAL_ALIGNMENT_LEFT,420,13,Color("c8d4ca"))
	draw_string(ui_font,Vector2(0,416),"Enter a 6-character online room code (e.g. K7M-4P2), or a LAN host IP for local Wi-Fi.",HORIZONTAL_ALIGNMENT_CENTER,W,13,Color("aebbb1"))
	_button(Rect2(390,442,242,44),"JOIN AS PLAYER",true)
	_button(Rect2(648,442,242,44),"JOIN AS SPECTATOR",false)
	_button(Rect2(390,502,500,44),"BACK TO MENU",false)
	draw_string(ui_font,Vector2(0,588),"Callsign: %s" % _callsign(),HORIZONTAL_ALIGNMENT_CENTER,W,14,Color("d7c69f"))

func _draw_room_tab() -> void:
	_draw_panel_rect(Rect2(70,176,1140,476))
	if not net_active:
		draw_string(ui_font,Vector2(0,310),"NOT CONNECTED",HORIZONTAL_ALIGNMENT_CENTER,W,26,Color("f4dbab"))
		draw_string(ui_font,Vector2(0,346),"Create a room from HOST ROOM or join one from BROWSE ROOMS.",HORIZONTAL_ALIGNMENT_CENTER,W,15,Color("aebbb1"))
		_button(Rect2(490,392,300,46),"BROWSE ROOMS",true)
		return
	draw_string(ui_font,Vector2(100,224),host_room_name.to_upper() if not host_room_name.is_empty() else "RANGER OPERATION",HORIZONTAL_ALIGNMENT_LEFT,700,24,Color("f4dbab"))
	draw_string(ui_font,Vector2(100,254),"%s  |  %s" % ["BATTLE ROYALE" if match_mode == "battle_royale" else "CAMPAIGN CO-OP",net_status],HORIZONTAL_ALIGNMENT_LEFT,710,13,Color("aebbb1"))
	if relay_peer != null:
		var vis_label: String = "PRIVATE ROOM" if host_private else "PUBLIC ROOM"
		draw_string(ui_font,Vector2(100,282),"ONLINE RELAY  |  %s" % vis_label,HORIZONTAL_ALIGNMENT_LEFT,700,12,Color("91b58e"))
	elif not host_public_address.is_empty():
		var pub_display: String = host_public_address if (host_public_address.begins_with("ws://") or host_public_address.begins_with("wss://")) else "%s:%d" % [host_public_address,host_public_port]
		draw_string(ui_font,Vector2(100,282),"SERVER  %s" % pub_display,HORIZONTAL_ALIGNMENT_LEFT,700,12,Color("91b58e"))
	else:
		draw_string(ui_font,Vector2(100,282),"LAN / DIRECT  |  UDP %d" % room_port,HORIZONTAL_ALIGNMENT_LEFT,700,12,Color("91b58e"))
	if not host_join_code.is_empty():
		var code_box := Rect2(832,198,348,84)
		draw_rect(code_box,Color("142024"),true)
		draw_rect(code_box,Color("e0a64f"),false,2.0)
		draw_string(ui_font,Vector2(code_box.position.x,code_box.position.y+22),"ROOM CODE  (SHARE WITH FRIENDS)",HORIZONTAL_ALIGNMENT_CENTER,code_box.size.x,11,Color("aebbb1"))
		draw_string(ui_font,Vector2(code_box.position.x,code_box.position.y+66),host_join_code,HORIZONTAL_ALIGNMENT_CENTER,code_box.size.x,34,Color("f7d47c"))
		_button(_room_copy_code_rect(),"COPY ROOM CODE",false)
	draw_string(ui_font,Vector2(100,338),"CONNECTED OPERATORS",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("f0e0be"))
	draw_line(Vector2(100,348),Vector2(1180,348),Color("2f3f3b"),1.0)
	var player_index: int = 0
	for peer_key in room_players.keys():
		var operator_name: String = str(room_players[peer_key])
		var role: String = str(room_roles.get(peer_key,"player"))
		var host_marker: String = "  |  HOST" if str(peer_key) == "1" else ("  |  LEADER" if int(peer_key) == room_leader_id else "")
		var role_marker: String = "  |  SPECTATOR" if role == "spectator" else ("  |  JOINING" if role == "pending" else "")
		var column: int = player_index / 4
		var row: int = player_index % 4
		draw_string(ui_font,Vector2(100+column*540,374+row*26),"-  %s%s%s" % [operator_name,host_marker,role_marker],HORIZONTAL_ALIGNMENT_LEFT,510,14,Color("c9d5cc"))
		player_index += 1
	draw_string(ui_font,Vector2(100,478),"%d player%s  |  %d spectator%s" % [_active_player_count(),"" if _active_player_count() == 1 else "s",room_players.size()-_active_player_count(),"" if room_players.size()-_active_player_count() == 1 else "s"],HORIZONTAL_ALIGNMENT_LEFT,700,12,Color("8ea095"))
	if _is_room_leader():
		_button(_lobby_action_rect(0),"MODE: %s" % ("BATTLE ROYALE" if match_mode == "battle_royale" else "CAMPAIGN CO-OP"),match_mode == "battle_royale")
		var mission_label: String = "ARENA: WARZONE" if match_mode == "battle_royale" else "LEVEL %02d  |  %s" % [selected_level+1,LEVELS[selected_level].name]
		_button(_lobby_action_rect(1),mission_label,false)
		_button(_lobby_action_rect(2),"START / RESTART MATCH",true)
		_button(Rect2(832,548,348,44),"LEAVE ROOM",false)
	else:
		draw_string(ui_font,Vector2(100,520),"WAITING FOR THE HOST TO START THE MATCH",HORIZONTAL_ALIGNMENT_LEFT,680,15,Color("ffcf9c"))
		_button(_lobby_action_rect(2),"LEAVE ROOM",false)

func _draw_connecting() -> void:
	_draw_title_background()
	_panel("CONNECTING TO ROOM", Rect2(390,210,500,300))
	draw_string(ui_font,Vector2(416,334),net_status,HORIZONTAL_ALIGNMENT_CENTER,448,16,Color("d3dbd1"))
	_button(_connecting_cancel_rect(),"CANCEL",false)

