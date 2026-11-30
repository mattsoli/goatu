class_name CombatVisual
extends Node2D

func set_new_texture(texture: Texture2D) -> void:
	if texture:
		var sprite: Sprite2D = $Sprite
		sprite.texture = texture
