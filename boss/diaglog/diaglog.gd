class_name DialogBubble extends Control

@export var diaglog_text: Label
@export var arrow_control: Control

var twn: Tween

func _ready() -> void:
	_update_pivot_offset()
	scale = Vector2.ZERO
	modulate = Color.WHITE
	hide()

func pop_in() -> Tween:
	if twn and twn.is_running():
		twn.kill()
	_update_pivot_offset()
	show()
	twn = create_tween()
	twn.tween_interval(0.5)
	twn.tween_property(self, "scale", Vector2.ONE, 0.7)\
	   .set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	twn.tween_interval(3.0)
	return twn

func pop_out() -> void:
	if twn and twn.is_running():
		twn.kill()
	scale = Vector2.ONE
	twn = create_tween()
	twn.tween_property(self, "modulate:a", 0.0, 0.2)\
	   .set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	twn.tween_callback(_ready)

func upddate_diaglog(text: String) -> void:
	diaglog_text.text = text

func _update_pivot_offset() -> void:
	var arrow_size: Vector2 = arrow_control.size
	pivot_offset = Vector2(arrow_size.x * 0.8, arrow_size.y * 0.2)
