class_name CardDeck extends Control

@export var card_scene: PackedScene
@export var castle_stack: CardStack
@export var grave_stack: CardStack
@export var bar_stack: CardStack
@export var battle_pile: CardPile
@export var party_pile: CardPile

var caps: int = 0:
	set = _update_party_pile_suppression
var atks: int = 0:
	set = _update_battle_pile_attacks

var cards: Array[Card]
var is_attacking: bool = true
var boss_card: Card

func _ready() -> void:
	Events.party_card_clicked.connect(_party_card_clicked)
	Events.battle_card_clicked.connect(_battle_card_clicked)
	Events.battle_cards_discard.connect(_battle_cards_discard)
	Events.resurrection_triggered.connect(_resurrection_triggered)
	Events.recruitment_triggered.connect(_recruitment_triggered)
	Events.rehabilitation_triggered.connect(_rehabilitation_triggered)
	Events.regicide_triggered.connect(_regicide_triggered)
	_build_deck()
	_init_stack()
	_init_party()

func pop_boss() -> void:
	if castle_stack.twn.is_running():
		await castle_stack.twn.finished
	boss_card = castle_stack.pop()
	var twn: Tween = create_tween()
	twn.tween_property(boss_card, "position", boss_card.position + Vector2(160.0, 0.0), 0.15)
	twn.tween_callback(func(): boss_card.flip())
	twn.tween_interval(1.0)
	twn.tween_property(boss_card, "modulate:a", 0.0, 0.15)
	await twn.finished
	remove_child(boss_card)
	boss_card.modulate = Color.WHITE
	Events.boss_card_selected.emit(boss_card)
	
func _build_deck() -> void:
	for suit in Card.SUIT.values():
		for rank in Card.RANK.values():
			var card: Card = card_scene.instantiate()
			add_child(card)
			if rank >= Card.RANK.JACK:
				card.setup(suit, rank, Card.ZONE.CASTLE, "res://icon.svg")
			else:
				card.setup(suit, rank, Card.ZONE.BAR, "res://icon.svg")
			card.position = size * 0.5
			cards.append(card)

func _init_stack() -> void:
	for i in range(cards.size()):
		match cards[i].zone:
			Card.ZONE.CASTLE:
				castle_stack.add(cards[i])
			Card.ZONE.BAR:
				bar_stack.add(cards[i])
	castle_stack.shuffle(1)
	bar_stack.shuffle(0)
	castle_stack.arrange()
	bar_stack.arrange()

func _init_party() -> void:
	for i in range(8):
		var card: Card = bar_stack.pop()
		party_pile.add(card)
		card.moveto(Card.ZONE.PARTY)
	party_pile.arrange()

func _update_party_pile_suppression(_caps: int) -> void:
	caps = _caps
	if not is_attacking:
		return
	for i in range(party_pile.cards.size()):
		var card: Card = party_pile.cards[i]
		card.suppress(caps + card.caps > 10)

func _update_battle_pile_suppression() -> void:
	for i in range(battle_pile.cards.size()):
		var card: Card = battle_pile.cards[i]
		card.suppress(false)

func _update_battle_pile_attacks(_atks) -> void:
	atks = _atks
	Events.update_confirm_button.emit(caps, atks)

func _party_card_clicked(card: Card) -> void:
	if is_attacking and caps + card.caps > 10:
		return
	card.scale = Vector2(1.0, 1.0)
	party_pile.remove(card)
	party_pile.arrange()
	card.moveto(Card.ZONE.BATTLE)
	battle_pile.add(card)
	battle_pile.arrange()
	caps += card.caps
	atks += card.atks
	
func _battle_card_clicked(card: Card) -> void:
	card.scale = Vector2(1.0, 1.0)
	battle_pile.remove(card)
	battle_pile.arrange()
	card.moveto(card.ZONE.PARTY)
	party_pile.add(card)
	party_pile.arrange()
	caps -= card.caps
	atks -= card.atks

func _battle_cards_discard() -> void:
	_update_battle_pile_suppression()
	while battle_pile.cards.size() > 0:
		var card: Card = battle_pile.pop()
		card.moveto(card.ZONE.GRAVE)
		grave_stack.add(card)
	caps = 0
	atks = 0
	grave_stack.arrange()

func _resurrection_triggered(n: int) -> void:
	for i in range(min(n, grave_stack.cards.size())):
		var card: Card = grave_stack.pop()
		card.moveto(card.ZONE.BAR)
		bar_stack.insert(card) # to bottom
	bar_stack.arrange()

func _recruitment_triggered(n: int) -> void:
	for i in range(min(n, bar_stack.cards.size())):
		var card: Card = bar_stack.pop()
		card.moveto(Card.ZONE.PARTY)
		party_pile.add(card)
	party_pile.arrange()

func _rehabilitation_triggered() -> void:
	boss_card.position = size * 0.5
	add_child(boss_card)
	boss_card.moveto(Card.ZONE.BAR)
	bar_stack.add(boss_card)
	bar_stack.arrange()

func _regicide_triggered() -> void:
	cards.erase(boss_card)
