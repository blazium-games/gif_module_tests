extends AutoworkTest

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")

var _saved_max_frames: Variant
var _saved_max_pixels: Variant


func _before_each() -> void:
	_saved_max_frames = ProjectSettings.get_setting("blazium/gif/max_frames")
	_saved_max_pixels = ProjectSettings.get_setting("blazium/gif/max_canvas_pixels")


func _after_each() -> void:
	ProjectSettings.set_setting("blazium/gif/max_frames", _saved_max_frames)
	ProjectSettings.set_setting("blazium/gif/max_canvas_pixels", _saved_max_pixels)


func test_gif_animation_default_properties() -> void:
	var anim := GIFAnimation.new()
	assert_eq(anim.canvas_size, Vector2i.ZERO)
	assert_eq(anim.loop_count, 0)
	assert_eq(anim.display_mode, GIFAnimation.DISPLAY_SOURCE)
	assert_eq(anim.bake_storage, GIFAnimation.BAKE_GENERATE_ON_LOAD)
	assert_false(anim.bake_compress)
	assert_true(anim.dither)
	assert_eq(anim.get_frame_count(), 0)


func test_gif_animation_enums() -> void:
	assert_eq(GIFAnimation.DISPLAY_SOURCE, 0)
	assert_eq(GIFAnimation.DISPLAY_BAKED, 1)
	assert_eq(GIFAnimation.BAKE_STORE, 0)
	assert_eq(GIFAnimation.BAKE_GENERATE_ON_LOAD, 1)
	assert_eq(GIFAnimation.DISPOSAL_NONE, 0)
	assert_eq(GIFAnimation.DISPOSAL_DO_NOT_DISPOSE, 1)
	assert_eq(GIFAnimation.DISPOSAL_RESTORE_BACKGROUND, 2)
	assert_eq(GIFAnimation.DISPOSAL_RESTORE_PREVIOUS, 3)


func test_gif_animation_add_source_frame_and_getters() -> void:
	var anim := GIFAnimation.new()
	anim.canvas_size = Vector2i(4, 4)
	var changed := [false]
	anim.frames_changed.connect(func(): changed[0] = true)
	anim.add_source_frame(GifTestFixtures.make_rgba(2, 2, Color(1, 0, 0, 1)), 25, GIFAnimation.DISPOSAL_RESTORE_BACKGROUND, Vector2i(1, 2))
	assert_true(changed[0])
	assert_eq(anim.get_frame_count(), 1)
	assert_eq(anim.get_frame_delay(0), 25)
	assert_almost_eq(anim.get_frame_delay_sec(0), 0.25, 0.0001)
	assert_eq(anim.get_frame_disposal(0), GIFAnimation.DISPOSAL_RESTORE_BACKGROUND)
	assert_eq(anim.get_frame_position(0), Vector2i(1, 2))
	assert_not_null(anim.get_source_image(0))
	assert_eq(anim.get_source_image(0).get_size(), Vector2i(2, 2))


func test_gif_animation_wrap_frame() -> void:
	var anim := GifTestFixtures.make_animation()
	assert_eq(anim.wrap_frame(0), 0)
	assert_eq(anim.wrap_frame(1), 1)
	assert_eq(anim.wrap_frame(2), 0)
	assert_eq(anim.wrap_frame(-1), 1)


func test_gif_animation_bake_and_display_modes() -> void:
	var anim := GifTestFixtures.make_patch_animation()
	var rebaked := [false]
	anim.rebaked.connect(func(): rebaked[0] = true)
	assert_eq(anim.bake_frames(), OK)
	assert_true(rebaked[0])
	assert_not_null(anim.get_baked_image(0))
	assert_eq(anim.get_baked_image(0).get_size(), Vector2i(4, 4))
	anim.display_mode = GIFAnimation.DISPLAY_BAKED
	assert_not_null(anim.get_active_texture(0))
	anim.display_mode = GIFAnimation.DISPLAY_SOURCE
	assert_not_null(anim.get_active_texture(0))
	anim.bake_storage = GIFAnimation.BAKE_STORE
	assert_eq(anim.bake_storage, GIFAnimation.BAKE_STORE)
	anim.bake_storage = GIFAnimation.BAKE_GENERATE_ON_LOAD
	assert_eq(anim.bake_storage, GIFAnimation.BAKE_GENERATE_ON_LOAD)


func test_gif_animation_loads_handcrafted_still() -> void:
	var anim := GIFAnimation.new()
	assert_eq(anim.load_from_buffer(GifTestFixtures.solid_gif89a_1x1_red()), OK)
	assert_eq(anim.get_frame_count(), 1)
	assert_eq(anim.canvas_size, Vector2i(1, 1))
	assert_eq(anim.loop_count, 0)
	assert_eq(anim.get_frame_delay(0), 10)
	assert_true(anim.get_frame_has_transparency(0))
	var src := anim.get_source_image(0)
	assert_not_null(src)
	assert_gt(src.get_pixel(0, 0).r, 0.9)


func test_gif_animation_roundtrip_buffer_and_path() -> void:
	var authored := GifTestFixtures.make_animation()
	var buffer := authored.save_to_buffer()
	assert_gt(buffer.size(), 0)
	var loaded := GIFAnimation.new()
	assert_eq(loaded.load_from_buffer(buffer), OK)
	assert_eq(loaded.get_frame_count(), 2)
	assert_eq(loaded.loop_count, 0)
	assert_ge(loaded.get_frame_delay(0), 1)

	var path := "user://gif_module_roundtrip.gif"
	assert_eq(authored.save_to_path(path), OK)
	assert_file_exists(path)
	var from_path := GIFAnimation.new()
	assert_eq(from_path.load_from_path(path), OK)
	assert_eq(from_path.get_frame_count(), 2)


func test_gif_animation_loads_generated_still_size() -> void:
	var anim := GIFAnimation.new()
	assert_eq(anim.load_from_buffer(GifTestFixtures.make_still_gif(2, 4, Color(1, 0, 0, 1))), OK)
	assert_eq(anim.canvas_size.x, 2)
	assert_ge(anim.get_frame_count(), 1)


func test_gif_animation_corrupt_and_empty_buffers() -> void:
	var anim := GIFAnimation.new()
	assert_eq(anim.load_from_buffer(PackedByteArray()), ERR_INVALID_PARAMETER)
	assert_eq(anim.load_from_buffer(GifTestFixtures.truncated_header()), ERR_FILE_CORRUPT)
	assert_ne(anim.load_from_path("user://gif_module_missing.gif"), OK)


func test_gif_animation_decode_cap_max_frames() -> void:
	var authored := GifTestFixtures.make_animation()
	var buffer := authored.save_to_buffer()
	ProjectSettings.set_setting("blazium/gif/max_frames", 1)
	var capped := GIFAnimation.new()
	assert_eq(capped.load_from_buffer(buffer), ERR_OUT_OF_MEMORY)
