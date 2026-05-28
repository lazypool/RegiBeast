class_name Tutorial extends Control

@export var chapter_containers: Array[MarginContainer]
@export var chapter_buttons: Array[TextureButton]
@export var chapter_tags: Array[TextureRect]
@export var left_pagenote: Label
@export var right_pagenote: Label

var chapter: MarginContainer
var page_num: int
var page_idx: int

func _ready() -> void:
	for i in range(chapter_buttons.size()):
		var button: TextureButton = chapter_buttons[i]
		button.pressed.connect(_chapter_button_pressed.bind(i))
	chapter_buttons[0].pressed.emit()

func _chapter_button_pressed(bid: int) -> void:
	for i in range(chapter_buttons.size()):
		chapter_containers[i].visible = bid == i
		chapter_tags[i].modulate.a = 0.0 if bid != i else 1.0
		chapter_buttons[i].modulate.a = 0.0 if bid == i else 1.0
	chapter = chapter_containers[bid]
	page_num = chapter.get_child_count()
	page_idx = 0
	_on_prev_page_pressed()

func _update_pagenote() -> void:
	var i: int = 2 * page_idx + 1
	var n: int = 2 * page_num
	left_pagenote.text = "%d/%d" % [i, n]
	right_pagenote.text = "%d/%d" % [i + 1, n]

func _on_prev_page_pressed() -> void:
	page_idx = max(page_idx - 1, 0)
	for i in range(page_num):
		chapter.get_child(i).visible = page_idx == i
	_update_pagenote()

func _on_next_page_pressed() -> void:
	page_idx = min(page_idx + 1, page_num - 1)
	for i in range(page_num):
		chapter.get_child(i).visible = page_idx == i
	_update_pagenote()
