extends AutoworkTest

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")


func test_gif_texture_defaults_and_assignment() -> void:
	var tex := GIFTexture.new()
	assert_true(tex.play)
	assert_true(tex.loop)
	assert_almost_eq(tex.speed_scale, 1.0, 0.0001)
	assert_eq(tex.current_frame, 0)
	var anim := GifTestFixtures.make_animation(10, 8)
	tex.animation = anim
	assert_not_null(tex.animation)
	assert_eq(tex.get_width(), 10)
	assert_eq(tex.get_height(), 8)
	assert_true(tex.has_alpha())


func test_gif_texture_frame_and_speed_properties() -> void:
	var tex := GIFTexture.new()
	tex.animation = GifTestFixtures.make_animation()
	tex.current_frame = 1
	assert_eq(tex.current_frame, 1)
	tex.current_frame = 99
	assert_eq(tex.current_frame, tex.animation.wrap_frame(99))
	tex.speed_scale = -1.5
	assert_almost_eq(tex.speed_scale, -1.5, 0.0001)
	tex.play = false
	assert_false(tex.play)
	tex.loop = false
	assert_false(tex.loop)


func test_gif_texture_get_image() -> void:
	var tex := GIFTexture.new()
	tex.animation = GifTestFixtures.make_animation(4, 4)
	var img := tex.get_image()
	assert_not_null(img)
	assert_eq(img.get_size(), Vector2i(4, 4))
