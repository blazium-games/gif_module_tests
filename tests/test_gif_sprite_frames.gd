extends AutoworkTest

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")


func test_to_sprite_frames_custom_name_and_loop() -> void:
	var anim := GifTestFixtures.make_animation()
	anim.netscape_loop_count = 0
	var frames := anim.to_sprite_frames(&"walk")
	assert_not_null(frames)
	assert_true(frames.has_animation(&"walk"))
	assert_eq(frames.get_frame_count(&"walk"), 2)
	assert_true(frames.get_animation_loop(&"walk"))
	assert_gt(frames.get_frame_duration(&"walk", 0), 0.0)


func test_from_sprite_frames_roundtrip() -> void:
	var authored := GifTestFixtures.make_animation()
	authored.netscape_loop_count = 0
	var frames := authored.to_sprite_frames(&"idle")
	var back := GIFTexture.from_sprite_frames(frames, &"idle")
	assert_not_null(back)
	assert_eq(back.get_frame_count(), 2)
	assert_eq(back.netscape_loop_count, 0)
	assert_ge(back.get_frame_delay(0), 1)


func test_sprite_frames_finite_loop_maps_to_one() -> void:
	var frames := SpriteFrames.new()
	frames.add_animation(&"once")
	frames.set_animation_loop(&"once", false)
	frames.add_frame(&"once", ImageTexture.create_from_image(GifTestFixtures.make_rgba(2, 2)), 1.0)
	var anim := GIFTexture.from_sprite_frames(frames, &"once")
	assert_not_null(anim)
	assert_eq(anim.netscape_loop_count, 1)


func test_to_sprite_frames_does_not_keep_disposal() -> void:
	var anim := GIFTexture.new()
	anim.canvas_size = Vector2i(2, 2)
	anim.add_source_frame(GifTestFixtures.make_rgba(2, 2), 10, GIFTexture.DISPOSAL_RESTORE_BACKGROUND, Vector2i.ZERO)
	var frames := anim.to_sprite_frames(&"default")
	assert_eq(frames.get_frame_count(&"default"), 1)
	var back := GIFTexture.from_sprite_frames(frames, &"default")
	assert_eq(back.get_frame_disposal(0), GIFTexture.DISPOSAL_NONE)
