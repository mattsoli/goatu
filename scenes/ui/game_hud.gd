class_name GameHud
extends MarginContainer
## Barra superiore: informazioni sul livello e sul giocatore, pulsanti Riprova e Menu.

signal restart_requested
signal menu_requested

@export var level_format: String = "Level %d"

@onready var _level_label: Label = %LevelLabel
@onready var _restart_button: Button = %RestartButton
@onready var _menu_button: Button = %MenuButton


func _ready() -> void:
	_restart_button.pressed.connect(restart_requested.emit)
	_menu_button.pressed.connect(menu_requested.emit)


## Feedback animato dei pulsanti configurato in UiSettings.
func apply_ui(ui: UiSettings) -> void:
	UiAnimator.attach_button_feedback(_restart_button, ui)
	UiAnimator.attach_button_feedback(_menu_button, ui)


func refresh(level_number: int, _level_name: String, _player: PlayerState, _has_key: bool) -> void:
	_level_label.text = level_format % [level_number]
