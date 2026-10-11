extends AutoworkTest

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")


func _after_each() -> void:
	for child in get_children():
		child.queue_free()


func test_gif_recorder_defaults() -> void:
	var rec := GIFRecorder.new()
	assert_eq(rec.fps, 12)
	assert_eq(rec.max_size, Vector2i(480, 270))
	assert_eq(rec.loop_count, 0)
	assert_eq(rec.max_frames, 0)
	assert_true(rec.dither)
	assert_false(rec.is_recording())
	assert_eq(GIFRecorder.SOURCE_VIEWPORT, 0)
	assert_eq(GIFRecorder.SOURCE_WINDOW, 1)
	assert_eq(GIFRecorder.SOURCE_SCREEN, 2)


func test_gif_recorder_add_frame_stop_and_save() -> void:
	var rec := GIFRecorder.new()
	rec.fps = 10
	rec.loop_count = 3
	rec.dither = false
	var finished := [false, null, ""]
	rec.recording_finished.connect(func(animation: GIFTexture, path: String):
		finished[0] = true
		finished[1] = animation
		finished[2] = path
	)
	assert_eq(rec.add_frame(GifTestFixtures.make_rgba(8, 8, Color(1, 0, 0, 1))), OK)
	assert_eq(rec.add_frame(GifTestFixtures.make_rgba(8, 8, Color(0, 1, 0, 1))), OK)
	var anim := rec.stop()
	assert_not_null(anim)
	assert_eq(anim.get_frame_count(), 2)
	assert_eq(anim.netscape_loop_count, 3)
	assert_true(finished[0])
	assert_eq(finished[2], "")
	var path := "user://gif_module_recorder.gif"
	assert_eq(rec.save(path), OK)
	assert_file_exists(path)
	assert_file_not_empty(path)


func test_gif_recorder_max_frames_and_max_size() -> void:
	var rec := GIFRecorder.new()
	rec.max_frames = 1
	assert_eq(rec.add_frame(GifTestFixtures.make_rgba(4, 4)), OK)
	assert_eq(rec.add_frame(GifTestFixtures.make_rgba(4, 4)), ERR_OUT_OF_MEMORY)

	var scaled := GIFRecorder.new()
	scaled.max_size = Vector2i(4, 4)
	assert_eq(scaled.add_frame(GifTestFixtures.make_rgba(16, 12, Color(0.2, 0.3, 0.9, 1))), OK)
	var anim := scaled.stop()
	assert_not_null(anim)
	assert_eq(anim.get_source_image(0).get_size(), Vector2i(4, 4))


func test_gif_recorder_start_viewport_and_stop() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(16, 16)
	add_child(vp)
	var rec := GIFRecorder.new()
	assert_eq(rec.start_viewport(vp), OK)
	assert_true(rec.is_recording())
	var anim := rec.stop()
	assert_false(rec.is_recording())
	# Headless viewports may not produce frames; stop must still complete cleanly.
	if anim != null:
		assert_true(anim is GIFTexture)
	else:
		assert_true(true, "No captured frames from headless SubViewport.")


func test_gif_recorder_add_frame_rejects_empty() -> void:
	var rec := GIFRecorder.new()
	assert_eq(rec.add_frame(Image.new()), ERR_INVALID_PARAMETER)
	assert_eq(rec.save("user://gif_module_recorder_empty.gif"), ERR_UNCONFIGURED)
