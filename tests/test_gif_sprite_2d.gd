extends AutoworkTest

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")


func test_gif_texture_playback_defaults() -> void:
	var tex := GIFTexture.new()
	assert_false(tex.play)
	assert_true(tex.loop)
	assert_eq(tex.current_frame, 0)
	assert_almost_eq(tex.speed_scale, 1.0, 0.0001)


func test_gif_texture_play_and_frame() -> void:
	var tex := GifTestFixtures.make_animation()
	tex.current_frame = 1
	assert_eq(tex.current_frame, 1)
	tex.play = false
	assert_false(tex.play)
	assert_eq(tex.current_frame, 1)
	tex.play = true
	assert_true(tex.play)
	tex.play = false
	tex.current_frame = 0
	assert_false(tex.play)
	assert_eq(tex.current_frame, 0)


func test_gif_texture_speed_scale() -> void:
	var tex := GifTestFixtures.make_animation(8, 6)
	tex.speed_scale = -2.0
	assert_almost_eq(tex.speed_scale, -2.0, 0.0001)
