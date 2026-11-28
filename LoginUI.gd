# LoginUI.gd
extends Control

@onready var username_input: LineEdit = $VBoxContainer/UsernameInput
@onready var start_button: Button = $VBoxContainer/StartButton
@onready var continue_button: Button = $VBoxContainer/ContinueButton

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	continue_button.visible = GameManager.has_save()
	continue_button.pressed.connect(_on_continue_pressed)
	# Enter en el campo de texto también inicia la aventura
	username_input.text_submitted.connect(func(_text: String) -> void:
		_on_start_pressed())

func _on_start_pressed() -> void:
	var player_name = username_input.text.strip_edges()
	if player_name != "":
		UserData.player_name = player_name
	else:
		UserData.player_name = "Recluta"
	# "Iniciar Aventura" empieza una campaña nueva; la partida guardada
	# sigue disponible desde el botón "Continuar".
	GameManager.reset()
	get_tree().change_scene_to_file("res://scenes/AvatarCreation.tscn")


func _on_continue_pressed() -> void:
	if not GameManager.load_game():
		continue_button.visible = false
		return
	var next_scene := "res://scenes/Level1_Plumerillo.tscn"
	match GameManager.completed_minigames:
		1:
			next_scene = "res://scenes/Level2_Consejo.tscn"
		2:
			next_scene = "res://minigames/memory_challenge/Main.tscn"
		3:
			next_scene = "res://scenes/Level4_Travesia.tscn"
		4:
			next_scene = "res://scenes/Level5_Canon.tscn"
		5:
			next_scene = "res://scenes/MuseoDelLibertador.tscn"
	get_tree().change_scene_to_file(next_scene)
