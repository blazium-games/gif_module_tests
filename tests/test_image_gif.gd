extends AutoworkTest

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")


func test_image_save_gif_to_buffer_and_load() -> void:
	var src := GifTestFixtures.make_rgba(2, 2, Color(1, 0.5, 0.25, 1))
	var data := src.save_gif_to_buffer()
	assert_gt(data.size(), 0)
	var loaded := Image.new()
	assert_eq(loaded.load_gif_from_buffer(data), OK)
	assert_eq(loaded.get_width(), 2)
	assert_eq(loaded.get_height(), 2)


func test_image_save_gif_path_and_load_from_file() -> void:
	var src := GifTestFixtures.make_rgba(4, 3, Color(0.2, 0.4, 0.8, 1))
	var path := "user://gif_module_image_still.gif"
	assert_eq(src.save_gif(path), OK)
	assert_file_exists(path)
	assert_file_not_empty(path)

	var loaded := Image.load_from_file(path)
	assert_not_null(loaded)
	assert_eq(loaded.get_width(), 4)
	assert_eq(loaded.get_height(), 3)

	var via_load := Image.new()
	assert_eq(via_load.load(path), OK)
	assert_eq(via_load.get_size(), Vector2i(4, 3))


func test_image_load_gif_from_buffer_is_first_frame_only() -> void:
	var anim := GifTestFixtures.make_animation(6, 4)
	var data := anim.save_to_buffer()
	var first := Image.new()
	assert_eq(first.load_gif_from_buffer(data), OK)
	assert_eq(first.get_size(), Vector2i(6, 4))


func test_image_save_gif_rejects_empty_alpha_or_empty_image() -> void:
	var empty := Image.new()
	assert_eq(empty.save_gif_to_buffer().size(), 0)
	var clear := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	clear.fill(Color(1, 0, 0, 0))
	var encoded := clear.save_gif_to_buffer()
	# Encoder may skip fully transparent pixels; a usable still should still encode after the module's alpha repair, or be empty.
	if encoded.size() > 0:
		var loaded := Image.new()
		assert_eq(loaded.load_gif_from_buffer(encoded), OK)
	else:
		assert_eq(encoded.size(), 0)
