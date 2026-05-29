class_name CutScene extends Control

@export var ribbon: ColorRect
@export var image: TextureRect
@export var attack_img: Texture2D
@export var defense_img: Texture2D
@export var hint: Label

func _ready() -> void:
	Events.play_attack_cutscene.connect(_play_attack_cutscene)
	Events.play_defense_cutscene.connect(_play_defense_cutscene)
	ribbon.hide()
	image.hide()
	hint.hide()

func _play_attack_cutscene() -> void:
	ribbon.color = Color(1.0, 0.53, 0.47)
	image.texture = attack_img
	hint.text = "进攻回合"
	await _play_animation()

func _play_defense_cutscene() -> void:
	ribbon.color = Color(0.47, 0.62, 0.80)
	image.texture = defense_img
	hint.text = "防守回合"
	await _play_animation()

func _play_animation() -> void:
	ribbon.position.x = -100.0
	ribbon.size = Vector2(0.0, 120.0)
	ribbon.modulate = Color.WHITE
	ribbon.show()
	
	image.pivot_offset = image.size * 0.5
	image.scale = Vector2(0.0, 0.0)
	image.modulate = Color.WHITE
	image.show()
	
	hint.pivot_offset = hint.size * 0.5
	hint.scale = Vector2(0.0, 0.0)
	hint.modulate = Color.WHITE
	hint.show()

	var start_twn: Tween = create_tween()
	start_twn.set_parallel(true)
	start_twn.tween_property(ribbon, "size:x", get_viewport_rect().size.x + 100, 0.2).set_ease(Tween.EASE_IN_OUT)
	start_twn.tween_property(image, "scale", Vector2(1.0, 1.0), 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	start_twn.tween_property(hint, "scale", Vector2(1.0, 1.0), 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	start_twn.tween_interval(0.5)
	await start_twn.finished

	var end_twn: Tween = create_tween()
	end_twn.set_parallel(true)
	end_twn.tween_property(ribbon, "modulate:a", 0.0, 0.3).set_ease(Tween.EASE_IN)
	end_twn.tween_property(image, "scale", Vector2(1.5, 1.5), 0.3).set_ease(Tween.EASE_IN)
	end_twn.tween_property(image, "modulate:a", 0.0, 0.3).set_ease(Tween.EASE_IN)
	end_twn.tween_property(hint, "scale", Vector2(1.5, 1.5), 0.3).set_ease(Tween.EASE_IN)
	end_twn.tween_property(hint, "modulate:a", 0.0, 0.3).set_ease(Tween.EASE_IN)
	await end_twn.finished

	ribbon.hide()
	hint.hide()
