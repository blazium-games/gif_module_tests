extends Node2D

const GifTestFixtures = preload("res://tests/gif_fixtures.gd")

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _rect: TextureRect = $TextureRect


func _ready() -> void:
	var tex: GIFTexture = GifTestFixtures.make_animation()
	_sprite.texture = tex
	_rect.texture = tex
