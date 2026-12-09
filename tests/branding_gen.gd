extends Node

const OUT_DIR := "res://assets/branding"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var font: Font = load("res://assets/fonts/Rajdhani-SemiBold.ttf") as Font
	await _render("ranger_logo.png",512,false,font)
	await _render("icon.png",1024,true,font)
	get_tree().quit()

func _render(file_name: String, size: int, square: bool, font: Font) -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(size,size)
	viewport.transparent_bg = not square
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var mark = load("res://tests/branding_mark.gd").new()
	mark.square = square
	mark.logo_font = font
	viewport.add_child(mark)
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	var path := ProjectSettings.globalize_path(OUT_DIR+"/"+file_name)
	var result := image.save_png(path)
	print("BRANDING ", file_name, " ", image.get_size(), " result ", result)
	viewport.queue_free()
	await get_tree().process_frame
