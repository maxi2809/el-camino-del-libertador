# MuseoDelLibertador.gd
# Meta final del GDD: "el mensaje del libertador" — el video de la entrega
# del diploma en TODA la pantalla (una sola vez); al terminar aparecen el
# recorrido, el rango y las estadísticas, sobre el logo del juego de fondo.
extends Control

const MISSIONS_TOTAL := 5

@onready var recorrido_label: Label = $Margin/VBoxContainer/BottomRow/RecorridoBox/RecorridoLabel
@onready var rank_label: Label = $Margin/VBoxContainer/BottomRow/RangoBox/RankLabel
@onready var stats_label: Label = $Margin/VBoxContainer/BottomRow/StatsBox/StatsLabel
@onready var ceremony_label: Label = $Margin/VBoxContainer/CeremonyRow/CeremonyLabel
@onready var back_button: Button = $Margin/VBoxContainer/CeremonyRow/BackButton

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	# Ocultar textos y botones hasta que termine "el mensaje del libertador"
	$Margin/VBoxContainer/CeremonyRow.visible = false
	$Margin/VBoxContainer/BottomRow.visible = false
	_fill_recorrido()
	_fill_rank()
	_fill_stats()
	_fill_ceremony()
	_play_ceremony_intro()

# "El mensaje del libertador": el video de la ceremonia ocupa TODA la
# pantalla, se reproduce UNA sola vez y al terminar aparecen el recorrido,
# el rango, las estadísticas y el botón para volver al inicio.
func _play_ceremony_intro() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CeremonyIntro"
	layer.layer = 10
	add_child(layer)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0431373, 0.0627451, 0.121569)  # Azul Noche
	layer.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var video := VideoStreamPlayer.new()
	video.expand = true
	video.stream = load("res://assets/video/entrega_diploma.ogv")
	layer.add_child(video)
	video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# La banda sonora se silencia durante el video de la ceremonia
	MusicPlayer.pause_for_video()
	video.finished.connect(_on_ceremony_intro_finished.bind(layer), CONNECT_ONE_SHOT)
	video.play()

func _on_ceremony_intro_finished(layer: CanvasLayer) -> void:
	MusicPlayer.resume_after_video()
	layer.queue_free()
	$Margin/VBoxContainer/CeremonyRow.visible = true
	$Margin/VBoxContainer/BottomRow.visible = true

func _fill_recorrido() -> void:
	var lines: Array[String] = []
	lines.append("✔ Campamento del Plumerillo — logística")
	if GameManager.completed_minigames >= 2:
		lines.append("✔ Consejo del Saber — historia")
	if GameManager.completed_minigames >= 3:
		lines.append("✔ Desafío de memoria histórica")
	if GameManager.completed_minigames >= 4:
		lines.append("✔ Travesía de la cordillera — valentía")
	if GameManager.completed_minigames >= 5:
		lines.append("✔ Asalto al campamento realista — artillería")
	for i in range(GameManager.completed_minigames + 1, MISSIONS_TOTAL + 1):
		lines.append("○ Misión %d: por escribirse en la historia" % i)
	recorrido_label.text = "\n".join(lines)

func _fill_rank() -> void:
	var rank_data: Dictionary = RankData.RANKS[GameManager.current_rank]
	rank_label.text = "%s\n%s\n%s" % [
		UserData.player_name,
		rank_data["title"],
		"⭐".repeat(rank_data["stars"]),
	]

func _fill_stats() -> void:
	stats_label.text = "Puntaje total: %d\nMisiones completadas: %d / %d" % [
		GameManager.total_score,
		GameManager.completed_minigames,
		MISSIONS_TOTAL,
	]

func _fill_ceremony() -> void:
	if GameManager.current_rank == RankData.RankType.GRANADERO_HONORARIO:
		ceremony_label.text = "¡Diploma y medalla entregados! Sos Granadero Honorario del Ejército de los Andes."
	else:
		ceremony_label.text = "El diploma de Granadero Honorario te espera al completar la campaña: cada decisión te acerca al ideal."

func _on_back_pressed() -> void:
	UserData.reset()
	GameManager.reset()
	get_tree().change_scene_to_file("res://scenes/LoginUI.tscn")
