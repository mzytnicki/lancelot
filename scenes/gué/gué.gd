extends Node2D

@onready var _lancelot:       CharacterBody2D    = $Lancelot
@onready var _command_area_1: Area2D             = $AreaCommand1
@onready var _command_area_2: Area2D             = $AreaCommand2
@onready var _command_area_3: Area2D             = $AreaCommand3
@onready var _attack_area:    Area2D             = $AttackArea
@onready var _command_1:      RichTextLabel      = $Command1
@onready var _command_2:      RichTextLabel      = $Command2
@onready var _command_3:      RichTextLabel      = $Command3
@onready var _sword:          NPC                = $Sword
@onready var _guardian:       NPC                = $Guardian
@onready var _dame_cross:     NPC                = $DameCrossroad
@onready var _dame_area:      Area2D             = $DameArea
@onready var _parallax:       ParallaxBackground = $Parallax
@onready var _guenievre:      Sprite2D           = $GuenievreFace
@onready var _dialogue_box:  CanvasLayer         = $DialogueBox



var _seen_command_1: bool = false
var _seen_command_2: bool = false
var _seen_command_3: bool = false

static var _awake: bool = false
static var _after_battle: bool = false


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_M:
		if _after_battle:
			SceneManager.change_scene("res://ui/credits/credits.tscn")
		elif _awake:
			_after_battle = true
			SceneManager.change_scene("res://scenes/gué/gué.tscn", "wakeup")
		else:
			_awake = true
			SceneManager.change_scene("res://scenes/gué/gué.tscn", "wakeup")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_dame_area.body_entered.connect(_on_dame_area_enter)
	if _after_battle:
		after_battle()
	elif not _awake:
		dream()
	else:
		wakeup()


func dream() -> void:
	_command_area_1.body_entered.connect(_on_command_area_1_enter)
	_command_area_2.body_entered.connect(_on_command_area_2_enter)
	_command_area_3.body_entered.connect(_on_command_area_3_enter)
	_attack_area.body_entered.connect(_on_attack_area_enter)
	_lancelot.change_sprites("horse")
	_lancelot.face_direction("right")


func wakeup() -> void:
	_parallax.visible = false
	_guenievre.visible = false
	_guardian.visible = true
	_guardian.play_animation("idle_left", true)
	_lancelot.getup_animation()
	await get_tree().create_timer(1).timeout
	_lancelot.modify_data("prouesse", 30, false)
	_lancelot.face_direction("right")
	_lancelot.start_interaction()
	_dialogue_box.start_dialogue(DialogueLine.make_lines(
		"Le Chevalier", [
			"De quel droit m'attaquez-vous sans préavis, lâche ?",
		]
	))
	await _dialogue_box.dialogue_finished
	_dialogue_box.start_dialogue(DialogueLine.make_lines(
		"Le Gardien", [
			"Je vous ai interdit trois fois le passage et vous m'avez ignoré. Le nierez-vous ?",
		]
	))
	await _dialogue_box.dialogue_finished
	_dialogue_box.start_dialogue(DialogueLine.make_lines(
		"Le Chevalier", [
			"Je ne sais ce que vous me dites, mais battons-nous si vous le souhaitez.",
		]
	))
	await _dialogue_box.dialogue_finished

	var hero_data := BattlerData.new()
	hero_data.character_data = load("res://data/characters/lancelot.tres")
	hero_data.is_player_controlled = true

	var guardian_data := EnemyData.new()
	guardian_data = load("res://data/enemies/guardian.tres")
	var enemy_data: BattlerData = BattlerData.from_enemy(guardian_data)

	_after_battle = true
	SceneManager.start_battle([hero_data], [enemy_data])

func after_battle() -> void:
	_lancelot.face_direction("left")
	_parallax.visible = false
	_guenievre.visible = false
	_guardian.visible = true
	_guardian.play_animation("kneel", true)
	_lancelot.start_interaction()
	await get_tree().create_timer(2).timeout
	_dame_cross.visible = true
	_dame_cross.play_animation("idle_down", true)
	await get_tree().create_timer(1).timeout
	_dame_cross.go_to("right", 70, true)
	await get_tree().create_timer(1).timeout
	_dialogue_box.start_dialogue(DialogueLine.make_lines(
		"La Demoiselle", [
			"Sire, épargnez le gardien, je vous en prie.",
		]
	))
	await _dialogue_box.dialogue_finished
	_dialogue_box.start_dialogue(DialogueLine.make_lines(
		"Le Chevalier", [
			"Impossible ! Je dois affacer avec sa mort la honte d'être tombé dans la rivière !",
		]
	))
	var lines := DialogueLine.make_lines(
		"La Demoiselle", [
				"Grâce, au nom de Dieu !",
			]
		)
	lines[0].choices = ["Dame, mon honneur me contraint de le refuser.",
		"Je devine qui vous êtes. Je vous accorde la liberté de cet homme."]
	_dialogue_box.start_dialogue(lines)
	var choice : int = await _dialogue_box.choice_made
	if choice == 0:
		_lancelot.modify_data("courtoisie", 40, false)
		_dame_cross.surprise()
		await get_tree().create_timer(1).timeout
		_lancelot.attack_animation("right")
		await get_tree().create_timer(3).timeout
		_lancelot.face_direction("right")
		_dame_cross.visible = false
		_guardian.visible   = false
	else:
		_lancelot.modify_data("courtoisie", 20, true)
		_dame_cross.go_to("left", 50, true)
		_guardian.go_to("right", 50, true)
		await get_tree().create_timer(0.5).timeout
		_dame_cross.go_to("down", 300, true)
		_guardian.go_to("right", 300, true)
		await get_tree().create_timer(3).timeout
		_dame_cross.visible = false
		_guardian.visible   = false
		_lancelot.face_direction("right")


func _on_command_area_1_enter(body: Node2D) -> void:
	if body.is_in_group("player") and not _seen_command_1 and not _awake:
		_command_1.visible = true
		await get_tree().create_timer(2).timeout
		_command_1.visible = false
		_seen_command_1 = true


func _on_command_area_2_enter(body: Node2D) -> void:
	if body.is_in_group("player") and not _seen_command_2 and not _awake:
		_command_2.visible = true
		await get_tree().create_timer(2).timeout
		_command_2.visible = false
		_seen_command_2 = true


func _on_command_area_3_enter(body: Node2D) -> void:
	if body.is_in_group("player") and not _seen_command_3 and not _awake:
		_command_3.visible = true
		await get_tree().create_timer(2).timeout
		_command_3.visible = false
		_seen_command_3 = true


func _on_attack_area_enter(body: Node2D) -> void:
	if body.is_in_group("player") and not _awake:
		_sword.visible = true
		_sword.global_position = _lancelot.global_position
		_sword.play_animation("attack_right", true)
		_lancelot.start_interaction()
		await get_tree().create_timer(2).timeout
		_sword.visible = false
		_awake = true
		SceneManager.change_scene("res://scenes/gué/gué.tscn", "wakeup")


func _on_dame_area_enter(body: Node2D) -> void:
	if body.is_in_group("player"):
		_lancelot.start_interaction()
		_dialogue_box.start_dialogue_lines(
			"", [
				"[i]Vous voilà presque arrivés au millième vers du [/i] Chevalier de la Charette.",
				"[i]Qu'avez-vous retenu ? Qu'avez-vous compris des enjeux du roman ? Qu'imaginez-vous pour la suite ? Répondez à ces trois questions en quelques lignes.[/i]",
				]
			, true
		)
		await _dialogue_box.dialogue_finished
		SceneManager.change_scene("res://ui/credits/credits.tscn")
