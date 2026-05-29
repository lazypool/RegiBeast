class_name Game extends Control

@export var confirm_button: Button
@export var card_deck: CardDeck
@export var boss_node: Boss

var boss_atks: int = 0
var boss_life: int = 0
var boss_suit: Card.SUIT:
	set = _update_boss_suit

var is_attacking: bool = true
var battle_cards: Array[Card]

func _ready() -> void:
	Events.boss_card_selected.connect(_update_boss_info)
	Events.update_confirm_button.connect(_update_confirm_button)
	await card_deck.pop_boss()

func _battle_settlement() -> void:
	var attack: int = 0
	var defend: int = 0
	var suit_points: Array[int] = [0, 0, 0, 0]
	for i in range(battle_cards.size()):
		var card: Card = battle_cards[i]
		suit_points[card.suit] += card.atks
		attack += card.atks
	if boss_suit != Card.SUIT.CLUB:
		await _play_suit_animation(Card.SUIT.CLUB)
		attack += suit_points[Card.SUIT.CLUB]
	boss_life -= attack
	await boss_node.update_life(boss_life, true)
	if boss_suit != Card.SUIT.SPADE:
		await _play_suit_animation(Card.SUIT.SPADE)
		defend += suit_points[Card.SUIT.SPADE]
	boss_atks -= defend
	await boss_node.update_atks(boss_atks, true)
	if boss_suit != Card.SUIT.HEART:
		await _play_suit_animation(Card.SUIT.HEART)
		Events.resurrection_triggered.emit(suit_points[Card.SUIT.HEART])
	if boss_suit != Card.SUIT.DIAMOND:
		await _play_suit_animation(Card.SUIT.DIAMOND)
		Events.recruitment_triggered.emit(suit_points[Card.SUIT.DIAMOND])

func _update_boss_info(card: Card) -> void:
	boss_atks = card.atks
	boss_node.update_atks(boss_atks, false)
	boss_life = 2 * boss_atks
	boss_node.update_life(boss_life, false)
	boss_suit = card.suit
	Events.new_boss_created.emit(card)
	is_attacking = true
	card_deck.update_is_attacking(true)
	_update_confirm_button(0, 0)

func _update_boss_suit(_suit: Card.SUIT) -> void:
	boss_suit = _suit
	Events.update_boss_suit.emit(boss_suit)

func _update_confirm_button(caps: int, atks: int) -> void:
	confirm_button.visible = caps > 0 or (not is_attacking and atks >= boss_atks)
	confirm_button.disabled = not is_attacking and atks < boss_atks
	confirm_button.text = "进攻！" if is_attacking else (
		"防守！（点数不足）" if atks < boss_atks else "防守！")

func _play_suit_animation(suit: Card.SUIT) -> void:
	var twns: Array[Tween] = []
	for i in range(battle_cards.size()):
		var card: Card = battle_cards[i]
		if card.suit == suit:
			var twn: Tween = card.work()
			if twn != null:
				twns.append(twn)
	if twns.size() == 0:
		return
	for i in range(twns.size()):
		await twns[i].finished

func _on_confirm_button_pressed() -> void:
	if is_attacking:
		battle_cards = card_deck.battle_pile.cards
		await _battle_settlement()
	else:
		Events.battle_cards_discard.emit()
	if boss_life > 0:
		is_attacking = not is_attacking
		card_deck.update_is_attacking(is_attacking)
		if is_attacking:
			Events.play_attack_cutscene.emit()
		else:
			Events.play_defense_cutscene.emit()
		for i in range(battle_cards.size()):
			battle_cards[i].suppress(true)
		card_deck.update_caps_atks(0, 0)
	else:
		if boss_life == 0:
			Events.rehabilitation_triggered.emit()
		elif boss_life < 0:
			Events.regicide_triggered.emit()
		Events.battle_cards_discard.emit()
		await card_deck.pop_boss()
