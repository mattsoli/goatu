@tool
class_name DrawUtils
extends RefCounted
## Funzioni di disegno condivise tra il gioco (TileView) e il Level Editor,
## così una freccia o un tratteggio hanno lo stesso aspetto ovunque.
## Vanno chiamate dentro il _draw() del CanvasItem passato.

const LEVEL_BADGE_OUTLINE_COLOR: Color = Color(0.05, 0.05, 0.07)

## Font delle scritte disegnate sulla board (impostato da RunManager con il font del Theme).
## Vuoto = font predefinito di Godot (es. nel Level Editor).
static var board_font: Font


static func get_font() -> Font:
	return board_font if board_font != null else ThemeDB.fallback_font

## Freccia che punta a destra, con lunghezza 1 e centrata nell'origine.
const ARROW_SHAPE: PackedVector2Array = [
	Vector2(-0.32, -0.08), Vector2(0.04, -0.08), Vector2(0.04, -0.2), Vector2(0.32, 0.0),
	Vector2(0.04, 0.2), Vector2(0.04, 0.08), Vector2(-0.32, 0.08),
]


## Freccia ruotata nella direzione indicata. `length` è il lato del quadrato che la contiene.
static func draw_arrow(canvas: CanvasItem, center: Vector2, direction: Direction.Type, length: float, arrow_settings: ArrowSettings) -> void:
	var texture: Texture2D
	match direction:
		Direction.Type.UP:
			texture = arrow_settings.texture_up
		Direction.Type.DOWN:
			texture = arrow_settings.texture_down
		Direction.Type.LEFT:
			texture = arrow_settings.texture_left
		Direction.Type.RIGHT:
			texture = arrow_settings.texture_right
	if texture:
		var tex_size: Vector2 = texture.get_size()
		var draw_size: Vector2 = tex_size * (length / maxf(tex_size.x, tex_size.y)) * 0.7
		canvas.draw_texture_rect(texture, Rect2(center - draw_size * 0.5, draw_size), false)
	else:
		canvas.draw_set_transform(center, Direction.to_angle(direction), Vector2.ONE * length)
		canvas.draw_colored_polygon(ARROW_SHAPE, arrow_settings.color)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Righe diagonali ritagliate dentro il rettangolo.
static func draw_hatch(canvas: CanvasItem, rect: Rect2, spacing: float, color: Color, width: float = 2.0) -> void:
	if spacing <= 0.0:
		return
	var start: float = rect.position.x + rect.position.y
	var end: float = rect.end.x + rect.end.y
	var offset: float = start + spacing
	while offset < end:
		var x_from: float = maxf(rect.position.x, offset - rect.end.y)
		var x_to: float = minf(rect.end.x, offset - rect.position.y)
		canvas.draw_line(Vector2(x_from, offset - x_from), Vector2(x_to, offset - x_to), color, width, true)
		offset += spacing


## Cerchi concentrici del simbolo "obiettivo".
static func draw_goal_rings(canvas: CanvasItem, center: Vector2, radius: float, color: Color, width: float) -> void:
	canvas.draw_arc(center, radius, 0.0, TAU, 48, color, width, true)
	canvas.draw_arc(center, radius * 0.6, 0.0, TAU, 48, color, width, true)
	canvas.draw_circle(center, radius * 0.22, color)


## Testo centrato orizzontalmente e verticalmente su `center`, dentro una larghezza `width`.
static func draw_centered_text(canvas: CanvasItem, text: String, center: Vector2, width: float, font_size: int, color: Color) -> void:
	if text.is_empty():
		return
	var font: Font = get_font()
	var baseline: float = center.y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	canvas.draw_string(font, Vector2(center.x - width * 0.5, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, color)


## Valore di attacco su un pallino (pedina, nemici, armi): texture colorata con `color`,
## oppure, senza texture, un cerchio pieno con il bordo scuro. `side` è il lato del pallino.
static func draw_level_badge(canvas: CanvasItem, center: Vector2, text: String, side: float, font_size: int, texture: Texture2D, color: Color, text_color: Color) -> void:
	var rect: Rect2 = Rect2(center - Vector2.ONE * side * 0.5, Vector2.ONE * side)
	if texture != null:
		canvas.draw_texture_rect(texture, rect, false, color)
	else:
		canvas.draw_circle(center, side * 0.5, color, true, -1.0, true)
		canvas.draw_circle(center, side * 0.5, LEVEL_BADGE_OUTLINE_COLOR, false, maxf(side * 0.06, 1.0), true)
	draw_centered_text(canvas, text, center, side * 2.0, font_size, text_color)
