class_name PawnView
extends Node2D
## Pedina del giocatore. L'origine del nodo è il centro della casella.
## Se il PlayerDefinition ha una board_scene la mostra (con le sue animazioni),
## altrimenti disegna texture o cerchio di prova. Il valore di attacco sta sempre sopra.

const RADIUS_RATIO: float = 0.3

var _definition: PlayerDefinition
var _settings: BoardVisualSettings
var _tile_size: float = 0.0
var _attack: int = 0
var _visual: SceneVisual
## Livello sopra la scena animata: solo il pallino con il valore di attacco.
## La sua origine è il centro del pallino, così si ingrandisce restando al suo posto.
var _badge_layer: Node2D = Node2D.new()
var _badge_tween: Tween


func setup(definition: PlayerDefinition, settings: BoardVisualSettings, tile_size: float) -> void:
	_definition = definition
	_settings = settings
	_tile_size = tile_size
	_visual = SceneVisual.create(definition.board_scene, self, settings.scene_reference_size, tile_size)
	_badge_layer.position = settings.level_badge_offset * tile_size
	add_child(_badge_layer)
	_badge_layer.draw.connect(_draw_badge)
	queue_redraw()


## Valore di attacco disegnato sulla pedina (cambio immediato).
func set_attack(value: int) -> void:
	_attack = value
	_badge_layer.queue_redraw()


## Il pallino si ingrandisce, cambia numero (`on_changed` viene chiamata in quel momento)
## e torna alla dimensione normale.
func play_attack_change(value: int, on_changed: Callable) -> void:
	if _badge_tween != null and _badge_tween.is_valid():
		_badge_tween.kill()
	_badge_layer.scale = Vector2.ONE
	_badge_tween = create_tween()
	UiAnimation.tween_property(_badge_tween, _badge_layer, "scale", Vector2.ONE * _settings.level_up_scale, _settings.level_up_grow)
	_badge_tween.tween_callback(set_attack.bind(value))
	_badge_tween.tween_callback(on_changed)
	_badge_tween.tween_interval(_settings.level_up_hold)
	UiAnimation.tween_property(_badge_tween, _badge_layer, "scale", Vector2.ONE, _settings.level_up_shrink)
	await _badge_tween.finished


## Animazione "move" della scena (il movimento sulla board lo fa BoardView).
func play_move_animation() -> void:
	if _visual != null:
		_visual.play(SceneVisual.MOVE)


## Feedback di movimento impossibile: piccolo scatto verso la direzione e ritorno.
## `animation` vale sia per l'andata che per il ritorno; in parallelo parte "bump" della scena.
func play_bump(direction: Direction.Type, distance: float, animation: UiAnimation) -> void:
	var started: int = Time.get_ticks_msec()
	var scene_length: float = _visual.play_one_shot(SceneVisual.BUMP) if _visual != null else 0.0
	var origin: Vector2 = position
	var offset: Vector2 = Vector2(Direction.to_vector(direction)) * _tile_size * distance
	var tween: Tween = create_tween()
	UiAnimation.tween_property(tween, self, "position", origin + offset, animation)
	UiAnimation.tween_property(tween, self, "position", origin, animation)
	await tween.finished
	await SceneVisual.wait_remaining(get_tree(), started, scene_length)


func _draw() -> void:
	if _definition == null or _visual != null:
		return
	var radius: float = _tile_size * RADIUS_RATIO
	if _definition.board_texture != null:
		var rect: Rect2 = Rect2(-Vector2.ONE * radius, Vector2.ONE * radius * 2.0)
		draw_texture_rect(_definition.board_texture, rect, false)
	else:
		draw_circle(Vector2(0.0, radius * 0.15), radius, _definition.color.darkened(0.45), true, -1.0, true)
		draw_circle(Vector2.ZERO, radius, _definition.color, true, -1.0, true)


func _draw_badge() -> void:
	DrawUtils.draw_level_badge(_badge_layer, Vector2.ZERO, str(_attack), _tile_size * _settings.level_badge_size,
			_settings.level_badge_font_size, _settings.level_badge_texture, _settings.level_badge_color, _settings.level_badge_text_color)
