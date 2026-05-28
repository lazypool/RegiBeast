class_name Hud extends Control

@export var tutorial: Tutorial

func _ready() -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		match event.keycode:
			KEY_ESCAPE:
				tutorial.hide()
			KEY_SPACE:
				print("space")

func _on_tutorial_button_pressed() -> void:
	if not tutorial.visible:
		tutorial.show()
	else:
		tutorial.hide()
