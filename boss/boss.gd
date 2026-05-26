class_name Boss extends Control

@export var attack_label: Label
@export var life_label: Label
@export var suit_sprite: Sprite2D
@export var diaglog_buddle: DialogBubble

func _ready() -> void:
	Events.update_boss_attacks.connect(_update_boss_attacks)
	Events.update_boss_life.connect(_update_boss_life)
	Events.new_boss_created.connect(_new_boss_created)
	modulate.a = 0.0

func say(text: String) -> void:
	diaglog_buddle.upddate_diaglog(text)
	var twn: Tween = diaglog_buddle.pop_in()
	await twn.finished
	diaglog_buddle.pop_out()

func _update_boss_attacks(atks: int) -> void:
	atks = max(0, atks)
	attack_label.text = "%d" % atks

func _update_boss_life(life: int) -> void:
	life_label.text = "%d" % life

func _new_boss_created(card: Card) -> void:
	suit_sprite.frame_coords = Vector2i(0, card.suit)
	var twn: Tween = create_tween()
	twn.tween_property(self, "modulate", Color.WHITE, 0.25)
	say("我妈妈一直以来都说我是一头喜欢话痨的大龙，你也觉得我的话很多吗？但是你不知道，如果有哪一天我真的不说话了，那才是真的可怕。")
