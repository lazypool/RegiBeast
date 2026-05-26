class_name CardStack extends Control

@export var num_label: Label

var cards: Array[Card]
var twn: Tween
var deck: CardDeck

func _ready() -> void:
	Events.stack_card_clicked.connect(_stack_card_clicked)
	Events.stack_card_exited.connect(_stack_card_exited)
	deck = get_parent()

func add(card: Card) -> void:
	cards.append(card)
	deck.move_child(card, deck.get_child_count() - 1)
	_update_cards_num()

func insert(card: Card) -> void:
	cards.insert(0, card)
	_update_cards_num()

func pop() -> Card:
	var card: Card = cards.pop_back()
	_update_cards_num()
	return card

func arrange() -> void:
	if cards.size() == 0:
		return
	if twn and twn.is_running():
		twn.kill()
	twn = create_tween()
	twn.set_parallel(true)
	for i in range(cards.size()):
		twn.tween_property(cards[i], "position", position, 0.2)
		cards[i].z_index = i

func shuffle(mode: int = 0) -> void:
	cards.shuffle()
	if mode == 1:
		cards.sort_custom(func(a, b): return a.rank > b.rank)

func _update_cards_num() -> void:
	num_label.text = "%d" % cards.size()

func _stack_card_clicked(card: Card) -> void:
	if card not in cards:
		return
	if not cards[-1].is_faced_up:
		cards[-1].flip()

func _stack_card_exited(card: Card) -> void:
	if card not in cards:
		return
	if cards[-1].is_faced_up:
		cards[-1].flip()
