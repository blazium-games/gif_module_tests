extends AutoworkTest

const SETTING_KEYS := [
	"blazium/gif/max_canvas_pixels",
	"blazium/gif/max_frames",
	"blazium/gif/default_import_mode",
	"blazium/gif/capture_hotkey",
	"blazium/gif/capture_source",
	"blazium/gif/capture_output_dir",
]


func test_runtime_classes_exist() -> void:
	assert_true(ClassDB.class_exists("GIFAnimation"))
	assert_true(ClassDB.class_exists("GIFTexture"))
	assert_true(ClassDB.class_exists("GIFSprite2D"))
	assert_true(ClassDB.class_exists("GIFRecorder"))
	assert_true(ClassDB.class_exists("Autowork"))


func test_runtime_classes_are_instantiable() -> void:
	assert_not_null(GIFAnimation.new())
	assert_not_null(GIFTexture.new())
	assert_not_null(GIFSprite2D.new())
	assert_not_null(GIFRecorder.new())


func test_gif_project_settings_exist() -> void:
	for key in SETTING_KEYS:
		assert_true(ProjectSettings.has_setting(key), "Missing ProjectSettings key %s" % key)


func test_gif_project_setting_defaults() -> void:
	assert_eq(ProjectSettings.get_setting("blazium/gif/max_canvas_pixels"), 16777216)
	assert_eq(ProjectSettings.get_setting("blazium/gif/max_frames"), 4096)
	assert_eq(ProjectSettings.get_setting("blazium/gif/default_import_mode"), 0)
	assert_eq(ProjectSettings.get_setting("blazium/gif/capture_hotkey"), 0)
	assert_eq(ProjectSettings.get_setting("blazium/gif/capture_source"), 0)
	assert_eq(ProjectSettings.get_setting("blazium/gif/capture_output_dir"), "user://")


func test_editor_importer_class_when_available() -> void:
	if Engine.is_editor_hint() or ClassDB.class_exists("ResourceImporterGIF"):
		assert_true(ClassDB.class_exists("ResourceImporterGIF"))
	else:
		assert_true(true, "ResourceImporterGIF is editor-only; skipped in this build.")
