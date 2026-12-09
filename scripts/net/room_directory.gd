class_name RoomDirectory
extends Node

var base_url := ""

func configure(url: String) -> void:
	base_url = url.strip_edges().trim_suffix("/")

func is_configured() -> bool:
	return not base_url.is_empty() and base_url.begins_with("http")

func _request(method: int, path: String, body: Variant = null, token: String = "") -> Dictionary:
	if not is_configured():
		return {"ok": false, "error": "Directory URL is not configured."}
	var http := HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	var headers: PackedStringArray = ["Content-Type: application/json", "Accept: application/json"]
	if not token.is_empty():
		headers.append("Authorization: Bearer %s" % token)
	var payload: String = ""
	if body != null:
		payload = JSON.stringify(body)
	var error: Error = http.request(base_url + path, headers, method, payload)
	if error != OK:
		http.queue_free()
		return {"ok": false, "error": "Request failed: %s" % error_string(error)}
	var response: Array = await http.request_completed
	http.queue_free()
	var result: int = int(response[0])
	var status: int = int(response[1])
	var raw_body: PackedByteArray = response[3]
	var parsed: Variant = JSON.parse_string(raw_body.get_string_from_utf8())
	if result != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "error": "Network error (%d)." % result}
	if status < 200 or status >= 300:
		var message: String = "Server returned HTTP %d." % status
		if parsed is Dictionary and parsed.has("error"):
			message = str(parsed["error"])
		return {"ok": false, "error": message, "status": status}
	if parsed is Dictionary:
		parsed["ok"] = true
		return parsed
	return {"ok": true, "data": parsed}

func fetch_rooms(code: String = "") -> Dictionary:
	var path := "/v1/rooms"
	if not code.is_empty():
		path += "?code=%s" % code.uri_encode()
	return await _request(HTTPClient.METHOD_GET, path)

func register_room(data: Dictionary) -> Dictionary:
	return await _request(HTTPClient.METHOD_POST, "/v1/rooms", data)

func heartbeat(room_id: String, token: String, data: Dictionary) -> Dictionary:
	return await _request(HTTPClient.METHOD_POST, "/v1/rooms/%s/heartbeat" % room_id.uri_encode(), data, token)

func remove_room(room_id: String, token: String) -> Dictionary:
	return await _request(HTTPClient.METHOD_DELETE, "/v1/rooms/%s" % room_id.uri_encode(), null, token)
