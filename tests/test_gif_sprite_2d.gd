extends AutoworkTest

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")


func _after_each() -> void:
	for child in get_children():
		child.queue_free()


func test_gif_sprite_2d_defaults() -> void:
	var sprite := GIFSprite2D.new()
	add_child(sprite)
	assert_true(sprite.playing)
	assert_true(sprite.loop)
	assert_true(sprite.centered)
	assert_eq(sprite.offset, Vector2.ZERO)
	assert_eq(sprite.frame, 0)
	assert_almost_eq(sprite.speed_scale, 1.0, 0.0001)


func test_gif_sprite_2d_play_pause_stop() -> void:
	var sprite := GIFSprite2D.new()
	add_child(sprite)
	sprite.animation = GifTestFixtures.make_animation()
	sprite.frame = 1
	assert_eq(sprite.frame, 1)
	sprite.pause()
	assert_false(sprite.playing)
	assert_eq(sprite.frame, 1)
	sprite.play()
	assert_true(sprite.playing)
	sprite.stop()
	assert_false(sprite.playing)
	assert_eq(sprite.frame, 0)


func test_gif_sprite_2d_offset_and_centered() -> void:
	var sprite := GIFSprite2D.new()
	add_child(sprite)
	sprite.animation = GifTestFixtures.make_animation(8, 6)
	sprite.centered = false
	assert_false(sprite.centered)
	sprite.offset = Vector2(4, -3)
	assert_eq(sprite.offset, Vector2(4, -3))
	sprite.speed_scale = -2.0
	assert_almost_eq(sprite.speed_scale, -2.0, 0.0001)
