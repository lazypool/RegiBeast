class_name CardPile extends Control

@export var max_gap: float = 120
@export var max_len: float = 720

var gap: float = 0.0
var cards: Array[Card]
var offset: Array[Vector2]
var zindex: Array[int]
var twn: Tween
var deck: CardDeck

func _ready() -> void:
	Events.pile_card_entered.connect(_pile_card_entered)
	Events.pile_card_exited.connect(_pile_card_exited)
	deck = get_parent() as CardDeck

func add(card: Card) -> void:
	cards.append(card)
	deck.move_child(card, deck.get_child_count() - 1)
	_update_offset_zindex()

func remove(card: Card) -> void:
	cards.erase(card)
	_update_offset_zindex()

func pop() -> Card:
	var card: Card = cards.pop_back()
	_update_offset_zindex()
	return card

func arrange() -> void:
	if cards.size() == 0:
		return
	if twn and twn.is_running():
		twn.kill()
	twn = create_tween()
	twn.set_parallel(true)
	for i in range(cards.size()):
		twn.tween_property(cards[i], "position", offset[i], 0.2)
		cards[i].z_index = zindex[i]

func _update_offset_zindex() -> void:
	var n: int = cards.size()
	var base_offset = global_position
	gap = min(max_len / max(1, n - 1), max_gap)
	offset.resize(n)
	zindex.resize(n)
	for i in range(n):
		offset[i] = base_offset + Vector2((i - (n - 1) * 0.5) * gap, 0.0) - cards[i].size * 0.5
		zindex[i] = i

func _pile_card_entered(card: Card) -> void:
	if card not in cards:
		return
	_update_offset_zindex()
	card.scale = Vector2(1.1, 1.1)
	var ofs: float = gap - 120.0
	for i in range(cards.size()):
		if card != cards[i]:
			offset[i].x += ofs
		else:
			zindex[i] = 999
			ofs = -ofs
	arrange()

func _pile_card_exited(card: Card) -> void:
	if card not in cards:
		return
	_update_offset_zindex()
	card.scale = Vector2(1.0, 1.0)
	for i in range(cards.size()):
		if card == cards[i]:
			zindex[i] = i
	arrange()
