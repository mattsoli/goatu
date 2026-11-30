@tool
class_name BoardVisualSettings
extends Resource
## Aspetto e animazioni della board. Lo sfondo della schermata di gioco è in UiSettings.

@export_group("Dimensioni")
## Lato di una casella in pixel (viene ridotto se la board non entra in max_board_size).
@export_range(16.0, 256.0, 1.0) var tile_size: float = 120.0
@export_range(0.0, 64.0, 1.0) var tile_gap: float = 10.0
@export_range(0, 64) var tile_corner_radius: int = 10
## Area massima occupata dalla board sullo schermo (1920x1080).
@export var max_board_size: Vector2 = Vector2(1700.0, 900.0)
@export_range(8, 64) var label_font_size: int = 22
## Lato della casella (in pixel) per cui sono disegnate le scene animate (board_scene):
## in gioco vengono scalate alla dimensione reale della casella.
@export_range(16.0, 1024.0, 1.0) var scene_reference_size: float = 128.0

@export_group("Colori")
@export var board_color: Color = Color(0.1, 0.11, 0.14)
@export var arrow: ArrowSettings
## Bordo tratteggiato delle caselle raggiungibili dalla pedina.
@export var reachable_preview_color: Color = Color(1.0, 0.55, 0.2)
## Riempimento della riga/colonna influenzata dalla freccia sotto il mouse.
@export var shift_preview_color: Color = Color(1.0, 0.55, 0.2, 0.18)
@export var label_color: Color = Color(0.05, 0.05, 0.07)

@export_group("Animazioni")
## Spostamento della pedina da una casella all'altra.
@export var move_animation: UiAnimation = UiAnimation.create(0.14)
## Scorrimento della riga/colonna attivato da una freccia.
@export var shift_animation: UiAnimation = UiAnimation.create(0.3, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
## "Urto" contro una casella non calpestabile: vale per l'andata e, uguale, per il ritorno.
@export var bump_animation: UiAnimation = UiAnimation.create(0.08)
## Di quanto la pedina "rimbalza" verso una casella non calpestabile (frazione della casella).
@export_range(0.0, 1.0, 0.01) var bump_distance: float = 0.18

@export_group("Pallino del livello")
## Sfondo del numero di attacco (pedina, nemici, armi). Vuoto = cerchio disegnato.
@export var level_badge_texture: Texture2D = preload("res://assets/ui/icona_livello.png")
## Lato del pallino in frazione della casella.
@export_range(0.05, 1.0, 0.01) var level_badge_size: float = 0.34
## Posizione del centro del pallino rispetto al centro della casella (frazione della casella).
@export var level_badge_offset: Vector2 = Vector2(0.0, 0.34)
@export_range(8, 64) var level_badge_font_size: int = 22
## Colore del pallino (moltiplica la texture: bianco = colori originali) e del numero.
@export var level_badge_color: Color = Color.WHITE
@export var level_badge_text_color: Color = Color(0.05, 0.05, 0.07)
## Nemico più forte del giocatore (attacco nemico > attacco giocatore).
@export var stronger_enemy_badge_color: Color = Color(0.9, 0.12, 0.1)
@export var stronger_enemy_text_color: Color = Color.WHITE

@export_subgroup("Raccolta arma")
## Dopo la scomparsa dell'arma il pallino della pedina si ingrandisce, cambia numero e torna normale.
@export_range(1.0, 4.0, 0.05) var level_up_scale: float = 1.6
## Ingrandimento (il "delay" fa da pausa dopo la scomparsa dell'arma).
@export var level_up_grow: UiAnimation = UiAnimation.create(0.18, Tween.TRANS_BACK, Tween.EASE_OUT)
## Pausa con il pallino ingrandito dopo il cambio del numero.
@export_range(0.0, 2.0, 0.01, "suffix:s") var level_up_hold: float = 0.15
## Ritorno alla dimensione normale.
@export var level_up_shrink: UiAnimation = UiAnimation.create(0.2, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
