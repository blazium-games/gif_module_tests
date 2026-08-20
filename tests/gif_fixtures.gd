class_name GifTestFixtures
extends RefCounted

## 1x1 red GIF89a with Netscape loop 0, delay 10cs, and a transparent index.
## Ported from modules/gif/tests/test_gif.cpp.
static func solid_gif89a_1x1_red() -> PackedByteArray:
	return PackedByteArray([
		0x47, 0x49, 0x46, 0x38, 0x39, 0x61,
		0x01, 0x00, 0x01, 0x00,
		0x80, 0x00, 0x00,
		0xFF, 0x00, 0x00,
		0x00, 0x00, 0x00,
		0x21, 0xFF, 0x0B,
		0x4E, 0x45, 0x54, 0x53, 0x43, 0x41, 0x50, 0x45, 0x32, 0x2E, 0x30,
		0x03, 0x01, 0x00, 0x00, 0x00,
		0x21, 0xF9, 0x04, 0x01, 0x0A, 0x00, 0x01, 0x00,
		0x2C, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00,
		0x02, 0x02, 0x44, 0x01, 0x00,
		0x3B,
	])


static func truncated_header() -> PackedByteArray:
	return PackedByteArray([0x47, 0x49, 0x46, 0x38])


static func make_rgba(width: int, height: int, color: Color = Color(1, 0.5, 0.25, 1)) -> Image:
	var img := Image.create(width, height, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return img


static func make_still_gif(width: int = 4, height: int = 3, color: Color = Color(0.2, 0.4, 0.8, 1)) -> PackedByteArray:
	return make_rgba(width, height, color).save_gif_to_buffer()


static func make_animation(width: int = 8, height: int = 6) -> GIFAnimation:
	var anim := GIFAnimation.new()
	anim.canvas_size = Vector2i(width, height)
	anim.loop_count = 0
	anim.add_source_frame(make_rgba(width, height, Color(1, 0, 0, 1)), 12, GIFAnimation.DISPOSAL_NONE, Vector2i.ZERO)
	anim.add_source_frame(make_rgba(width, height, Color(0, 1, 0, 1)), 18, GIFAnimation.DISPOSAL_DO_NOT_DISPOSE, Vector2i.ZERO)
	return anim


static func make_patch_animation() -> GIFAnimation:
	var anim := GIFAnimation.new()
	anim.canvas_size = Vector2i(4, 4)
	anim.add_source_frame(make_rgba(4, 4, Color(0, 0, 1, 1)), 10, GIFAnimation.DISPOSAL_DO_NOT_DISPOSE, Vector2i.ZERO)
	anim.add_source_frame(make_rgba(2, 2, Color(1, 1, 0, 1)), 10, GIFAnimation.DISPOSAL_NONE, Vector2i(1, 1))
	return anim
