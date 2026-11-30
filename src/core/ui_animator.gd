class_name UiAnimator
extends RefCounted
## Esegue le UiTransition sui Control e collega il feedback animato dei pulsanti.
## Le scene non creano Tween per comparse/scomparse: chiamano queste funzioni passando
## la UiTransition configurata dal Designer.
##
## Regola d'uso: play_in va chiamato con il controllo nella sua posizione normale
## (per i figli di un Container, dopo che il Container li ha disposti: attendere un frame);
## dopo play_out il controllo resta "fuori" finché non si chiama reset().

const REST_POSITION_META: StringName = &"ui_rest_position"
## Meta opzionale di un controllo: punto da cui scala, in frazione della sua dimensione
## (default (0.5, 0.5) = centro). Es. StageActor usa (0.5, 1) = sotto i piedi.
const PIVOT_META: StringName = &"ui_pivot"
## Comparsa/scomparsa in corso: il suo Tween, oppure true tra prepare_in e play_in.
## Letto da ButtonFeedbackController per non animare il pulsante mentre entra o esce di scena.
const TRANSITION_META: StringName = &"ui_transition"


## Nasconde subito il controllo se la transizione parte trasparente: evita che resti visibile
## per un frame mentre si aspetta che i Container lo dispongano.
static func prepare_in(control: Control, transition: UiTransition) -> void:
	if transition == null:
		return
	control.set_meta(TRANSITION_META, true)
	if transition.fade:
		control.modulate.a = 0.0


## Fa comparire il controllo: dallo stato descritto dalla transizione alla posizione normale.
static func play_in(control: Control, transition: UiTransition) -> void:
	var rest_position: Vector2 = control.position
	control.pivot_offset = control.size * _get_pivot(control)
	if transition == null:
		control.remove_meta(TRANSITION_META)
		control.modulate.a = 1.0
		return
	control.modulate.a = 0.0 if transition.fade else 1.0
	control.position = rest_position + transition.slide_offset
	control.scale = transition.start_scale

	var tween: Tween = control.create_tween().set_parallel(true)
	UiAnimation.tween_property(tween, control, "modulate:a", 1.0, transition)
	UiAnimation.tween_property(tween, control, "position", rest_position, transition)
	UiAnimation.tween_property(tween, control, "scale", Vector2.ONE, transition)
	await _track_transition(control, tween)


## Fa scomparire il controllo verso lo stato descritto dalla transizione.
static func play_out(control: Control, transition: UiTransition) -> void:
	control.set_meta(REST_POSITION_META, control.position)
	control.pivot_offset = control.size * _get_pivot(control)
	if transition == null:
		return
	var tween: Tween = control.create_tween().set_parallel(true)
	if transition.fade:
		UiAnimation.tween_property(tween, control, "modulate:a", 0.0, transition)
	UiAnimation.tween_property(tween, control, "position", control.position + transition.slide_offset, transition)
	UiAnimation.tween_property(tween, control, "scale", transition.start_scale, transition)
	await _track_transition(control, tween)


## True se il controllo sta per comparire (dopo prepare_in) o sta comparendo/scomparendo.
static func is_in_transition(control: Control) -> bool:
	if not control.has_meta(TRANSITION_META):
		return false
	var value: Variant = control.get_meta(TRANSITION_META)
	if value is Tween:
		var tween: Tween = value
		return tween.is_valid() and tween.is_running()
	return value == true


static func _track_transition(control: Control, tween: Tween) -> void:
	control.set_meta(TRANSITION_META, tween)
	await tween.finished
	if is_instance_valid(control) and control.has_meta(TRANSITION_META) and control.get_meta(TRANSITION_META) == tween:
		control.remove_meta(TRANSITION_META)


static func _get_pivot(control: Control) -> Vector2:
	var pivot: Variant = control.get_meta(PIVOT_META, Vector2(0.5, 0.5))
	return pivot if pivot is Vector2 else Vector2(0.5, 0.5)


## Riporta il controllo allo stato normale dopo un play_out (di solito dopo averlo nascosto).
static func reset(control: Control) -> void:
	if control.has_meta(REST_POSITION_META):
		var rest_position: Vector2 = control.get_meta(REST_POSITION_META)
		control.position = rest_position
		control.remove_meta(REST_POSITION_META)
	control.scale = Vector2.ONE
	control.modulate.a = 1.0


## Porta l'opacità del controllo a `alpha` con i tempi di `animation`.
static func fade_to(control: CanvasItem, alpha: float, animation: UiAnimation) -> void:
	var tween: Tween = control.create_tween()
	UiAnimation.tween_property(tween, control, "modulate:a", alpha, animation)
	await tween.finished


## Reazione animata del pulsante al mouse. Precedenza: Feedback Override del pulsante
## (se è un FeedbackButton) -> effetto dello stile del Theme -> effetto generale.
static func attach_button_feedback(button: BaseButton, ui: UiSettings) -> void:
	var feedback: ButtonFeedback = ui.get_button_feedback(button.theme_type_variation)
	if button is FeedbackButton and (button as FeedbackButton).feedback_override != null:
		feedback = (button as FeedbackButton).feedback_override
	ButtonFeedbackController.attach(button, feedback)
	_attach_button_sounds(button)


## Suoni di passaggio del mouse e clic (AudioSettings.button_hover / button_click).
static func _attach_button_sounds(button: BaseButton) -> void:
	button.mouse_entered.connect(func() -> void:
		if not button.disabled:
			AudioManager.play_sfx(AudioManager.get_settings().button_hover))
	button.pressed.connect(func() -> void: AudioManager.play_sfx(AudioManager.get_settings().button_click))
