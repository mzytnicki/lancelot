extends Control
## Scrolling credits.

@onready var _credits_label: RichTextLabel = $CreditsLabel


func _ready() -> void:
	_credits_label.text = "[b][i]Le Chevalier de la Charrette[/i][/b]\n\n"
	_credits_label.text += "Créé avec Godot Engine, avec le tutorial JRPG.\n\n"
	_credits_label.text += "[b]Éléments graphiques[/b]\nNikoichu\nbluecarrot16\nJaidynReiman\nBenjamin K. Smith (BenCreating)\nEvert\nEliza Wyatt (ElizaWy)\nTheraHedwig\nMuffinElZangano\nDurrani\nJohannes Sjölund (wulax)\nStephen Challener (Redshrike)\nCasper Nilsson\nDaniel Eddeland\nJohann Charlot\nSkyler Robert Colladay\nLanea Zimmerman\nStephen Challener\nCharles Sanchez\nManuel Riecke\nDaniel Armstrong\nWilliam Thompson\n\n"
	_credits_label.text += "[b]Musique[/b]\nFoxSynergy\n\n\n\n\n"
	_credits_label.text += "[b]Merci d'avoir joué ![/b]"

	_credits_label.position.y = get_viewport_rect().size.y

	# Wait one frame so the label's size is calculated after setting text
	await get_tree().process_frame

	var tween := create_tween()
	tween.tween_property(
		_credits_label, "position:y",
		-_credits_label.size.y,
		15.0,  # 15 seconds to scroll
	)
	tween.finished.connect(_return_to_title)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		_return_to_title()


func _return_to_title() -> void:
	SceneManager.change_scene("res://ui/title_screen/title_screen.tscn")
