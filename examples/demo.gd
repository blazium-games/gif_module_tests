extends Node2D

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")

@onready var _sprite: GIFSprite2D = $GIFSprite2D
@onready var _rect: TextureRect = $TextureRect


func _ready() -> void:
	var anim: GIFAnimation = GifTestFixtures.make_animation()
	_sprite.animation = anim
	var tex := GIFTexture.new()
	tex.animation = anim
	_rect.texture = tex
