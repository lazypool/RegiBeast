class_name Boss extends Control

@export var attack_label: Label
@export var life_label: Label
@export var suit_sprite: Sprite2D
@export var diaglog_buddle: DialogBubble
@export var boom_sprite: Sprite2D
@export var broken_sprite: Sprite2D

func _ready() -> void:
	Events.new_boss_created.connect(_new_boss_created)
	modulate.a = 0.0

func say(text: String) -> void:
	diaglog_buddle.upddate_diaglog(text)
	var twn: Tween = diaglog_buddle.pop_in()
	await twn.finished
	diaglog_buddle.pop_out()

func update_atks(atks: int, animate: bool) -> void:
	if attack_label.text == "%d" % atks:
		return
	atks = max(0, atks)
	if animate:
		var cur_atks: int = int(attack_label.text)
		var duration: float = (cur_atks - atks) * 0.1
		broken_sprite.show()
		attack_label.modulate = Color.DARK_GRAY
		var twn: Tween = create_tween()
		twn.tween_interval(0.35)
		twn.tween_property(broken_sprite, "modulate:a", 0.0, 0.1)
		twn.tween_property(attack_label, "modulate", Color.WHITE, 0.01)
		twn.tween_method(
			func(_a: float): attack_label.text = "%d" % int(_a),
			cur_atks, atks, duration
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
		twn.tween_interval(0.15)
		await twn.finished
	attack_label.text = "%d" % atks
	broken_sprite.modulate = Color.WHITE
	broken_sprite.hide()

func update_life(life: int, animate: bool) -> void:
	if life_label.text == "%d" % life:
		return
	if animate:
		var cur_life: int = int(life_label.text)
		var duration: float = (cur_life - life) * 0.1
		boom_sprite.show()
		life_label.modulate = Color.RED
		var twn: Tween = create_tween()
		twn.tween_interval(0.35)
		twn.tween_property(boom_sprite, "modulate:a", 0.0, 0.1)
		twn.tween_property(life_label, "modulate", Color.WHITE, 0.01)
		twn.tween_method(
			func(_l: float): life_label.text = "%d" % int(_l),
			cur_life, life, duration
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
		twn.tween_interval(0.15)
		await twn.finished
	life_label.text = "%d" % life
	boom_sprite.modulate = Color.WHITE
	boom_sprite.hide()

func _new_boss_created(card: Card) -> void:
	suit_sprite.frame_coords = Vector2i(0, card.suit)
	var twn: Tween = create_tween()
	twn.tween_property(self, "modulate", Color.WHITE, 0.25)
	say("我妈妈一直以来都说我是一头喜欢话痨的大龙，你也觉得我的话很多吗？但是你不知道，如果有哪一天我真的不说话了，那才是真的可怕。")
