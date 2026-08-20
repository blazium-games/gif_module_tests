extends AutoworkTest

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")


func test_resource_loader_recognizes_gif_animation() -> void:
	var exts: PackedStringArray = ResourceLoader.get_recognized_extensions_for_type("GIFAnimation")
	var found := false
	for ext in exts:
		if String(ext).to_lower() == "gif":
			found = true
			break
	assert_true(found, "ResourceLoader should recognize .gif for GIFAnimation")


func test_resource_saver_and_loader_gif_animation() -> void:
	var authored := GifTestFixtures.make_animation()
	var path := "user://gif_module_resource_anim.gif"
	assert_eq(ResourceSaver.save(authored, path), OK)
	assert_file_exists(path)
	var loaded = ResourceLoader.load(path, "GIFAnimation")
	assert_not_null(loaded)
	assert_true(loaded is GIFAnimation)
	assert_eq((loaded as GIFAnimation).get_frame_count(), 2)


func test_resource_saver_saves_image_as_still_gif() -> void:
	var img := GifTestFixtures.make_rgba(3, 2, Color(0.1, 0.8, 0.3, 1))
	var path := "user://gif_module_resource_still.gif"
	assert_eq(ResourceSaver.save(img, path), OK)
	var loaded = ResourceLoader.load(path)
	assert_not_null(loaded)
	assert_true(loaded is GIFAnimation)
	assert_eq((loaded as GIFAnimation).get_frame_count(), 1)
	assert_eq((loaded as GIFAnimation).canvas_size, Vector2i(3, 2))


func test_resource_save_load_gif_animation_res() -> void:
	var authored := GifTestFixtures.make_animation()
	authored.bake_frames()
	var path := "user://gif_module_authored.res"
	assert_eq(ResourceSaver.save(authored, path), OK)
	var loaded = ResourceLoader.load(path, "GIFAnimation")
	assert_not_null(loaded)
	assert_true(loaded is GIFAnimation)
	assert_eq((loaded as GIFAnimation).get_frame_count(), 2)
	assert_eq((loaded as GIFAnimation).canvas_size, Vector2i(8, 6))
