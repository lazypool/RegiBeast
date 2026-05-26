class_name Card extends Control

enum SUIT {HEART, DIAMOND, CLUB, SPADE}
enum RANK {ACE, TWO, THREE, FOUR, FIVE, SIX, SEVEN, EIGHT, NIGH, TEN, JACK, QUEEN, KING}
enum ZONE {CASTLE, BAR, PARTY, GRAVE, BATTLE}

@export_range(0, 10) var caps: int = 0
@export_range(1, 20) var atks: int = 0

@export var suit: SUIT = SUIT.SPADE
@export var rank: RANK = RANK.JACK
@export var zone: ZONE = ZONE.PARTY
@export var portrait: String = "res://icon.svg"
@export var bcolor: Array[String] = ["red", "black"]

@export var card_face: SubViewportContainer
@export var card_back: SubViewportContainer
@export var suit_icons: Array[Sprite2D]
@export var rank_icons: Array[Sprite2D]
@export var banned_icons: Array[Sprite2D]
@export var character_portrait: TextureRect

var is_initialized: bool = false
var is_flipping: bool = false
var is_banned: bool = false
var is_faced_up: bool = false
var is_suppressed: bool = false
var is_shining: bool = false

func _ready() -> void:
	Events.update_boss_suit.connect(_update_suit_banned)
	pivot_offset = Vector2(size.x * 0.5, size.y * 0.8)
	hide()

func setup(p_suit: SUIT, p_rank: RANK, p_zone: ZONE, p_portrait: String) -> void:
	suit = p_suit
	rank = p_rank
	portrait = p_portrait
	_update_layout()
	moveto(p_zone)
	_update_caps_atks()
	is_initialized = true
	show()

func moveto(p_zone: ZONE) -> void:
	zone = p_zone
	var nxt_is_faced_up: bool
	match zone:
		ZONE.PARTY, ZONE.BATTLE:
			nxt_is_faced_up = true
		ZONE.CASTLE, ZONE.GRAVE, ZONE.BAR:
			nxt_is_faced_up = false
	if not is_initialized:
		is_faced_up = nxt_is_faced_up
		_update_faced_up()
		return
	if is_faced_up != nxt_is_faced_up:
		flip()
	
func flip() -> void:
	if is_flipping:
		return
	is_flipping = true
	is_faced_up = not is_faced_up
	var ori_scale: Vector2 = scale
	var twn: Tween = create_tween()
	twn.tween_property(self, "scale", Vector2(0.0, ori_scale.y), 0.15)
	twn.tween_callback(_update_faced_up)
	twn.tween_property(self, "scale", ori_scale, 0.15)
	twn.tween_callback(func(): is_flipping = false)

func suppress(yes: bool) -> void:
	is_suppressed = yes
	if is_suppressed:
		modulate = Color(0.5, 0.5, 0.5, 1)
	else:
		modulate = Color(1, 1, 1, 1)

func work() -> Tween:
	if is_banned:
		return
	var twn: Tween = create_tween()
	var container: VBoxContainer = %SkillAnimationContainer
	var ori_scale: Vector2 = container.scale
	twn.tween_property(container, "scale", ori_scale * 1.6, 0.25)
	twn.tween_property(container, "scale", ori_scale, 0.15)
	return twn

func _update_layout() -> void:
	var fid: int = 15 if rank == 0 else (rank - 1 if rank < 10 else rank + 2)
	var cid: int = 0 if suit <= SUIT.DIAMOND else 1
	for i in range(2):
		suit_icons[i].frame_coords = Vector2i(0, suit)
		rank_icons[i].frame_coords = Vector2i((fid >> 2) + 1, fid % 4)
		suit_icons[i].self_modulate = bcolor[cid]
		rank_icons[i].self_modulate = bcolor[cid]
		if not is_banned:
			banned_icons[i].hide()
		banned_icons[i].self_modulate = bcolor[~cid]
	character_portrait.texture = load(portrait) as Texture2D

func _update_faced_up() -> void:
	if is_faced_up:
		card_face.show()
		card_back.hide()
	else:
		card_face.hide()
		card_back.show()

func _update_suit_banned(banned_suit: SUIT) -> void:
	if suit == banned_suit:
		is_banned = true
		banned_icons[0].show()
		banned_icons[1].show()
	else:
		is_banned = false
		banned_icons[0].hide()
		banned_icons[1].hide()

func _update_caps_atks() -> void:
	if rank > RANK.TEN:
		caps = 10
	elif rank > RANK.ACE:
		caps = rank + 1
	if rank == RANK.KING:
		atks = 20
	elif rank == RANK.QUEEN:
		atks = 15
	elif rank == RANK.JACK:
		atks = 10
	elif rank >= RANK.ACE:
		atks = rank + 1

func _on_card_click_button_pressed() -> void:
	if is_suppressed:
		return
	match zone:
		ZONE.CASTLE, ZONE.BAR, ZONE.GRAVE:
			Events.stack_card_clicked.emit(self)
		ZONE.PARTY:
			Events.party_card_clicked.emit(self)
		ZONE.BATTLE:
			Events.battle_card_clicked.emit(self)

func _on_card_click_button_mouse_entered() -> void:
	if is_suppressed:
		return
	match zone:
		ZONE.CASTLE, ZONE.BAR, ZONE.GRAVE:
			Events.stack_card_entered.emit(self)
		ZONE.PARTY, ZONE.BATTLE:
			Events.pile_card_entered.emit(self)

func _on_card_click_button_mouse_exited() -> void:
	if is_suppressed:
		return
	match zone:
		ZONE.CASTLE, ZONE.BAR, ZONE.GRAVE:
			Events.stack_card_exited.emit(self)
		ZONE.PARTY, ZONE.BATTLE:
			Events.pile_card_exited.emit(self)
