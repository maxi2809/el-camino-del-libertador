# Level2Manager.gd
# Nivel 2 "Consejo del Saber": desafío histórico del Cruce de los Andes.
# En cada partida se sortean 6 preguntas al azar de un banco mayor (con las
# opciones mezcladas); al terminar, video del logro en pantalla completa
# (una sola vez) y el ascenso a CABO con la medalla en la pantalla de promoción.
extends Control

const POINTS_PER_CORRECT := 10
const QUESTIONS_PER_ROUND := 6  # cuántas preguntas se sortean por partida
const IVORY := Color(0.949, 0.925, 0.859)
const GREEN := Color(0.45, 0.85, 0.45)
const RED := Color(0.95, 0.4, 0.35)

const QUESTIONS: Array[Dictionary] = [
	{
		"q": "¿Quién lideró el Ejército de los Andes en el cruce de la cordillera?",
		"opts": ["José de San Martín", "Bernardo O'Higgins", "Manuel Belgrano", "Martín Miguel de Güemes"],
		"ok": 0,
		"dato": "San Martín entrenó a sus granaderos en El Plumerillo, Mendoza.",
	},
	{
		"q": "¿En qué año comenzó el cruce de la cordillera de los Andes?",
		"opts": ["1810", "1816", "1817", "1821"],
		"ok": 2,
		"dato": "El grueso del Ejército inició el cruce en enero de 1817.",
	},
	{
		"q": "¿Desde qué provincia partió el Ejército de los Andes?",
		"opts": ["Córdoba", "Mendoza", "Salta", "Buenos Aires"],
		"ok": 1,
		"dato": "El campamento de El Plumerillo estaba en Mendoza.",
	},
	{
		"q": "¿Qué animales fueron clave para transportar cañones y víveres por la montaña?",
		"opts": ["Cabras y ovejas", "Llamas y vicuñas", "Mulas y caballos", "Bueyes y carretas"],
		"ok": 2,
		"dato": "Miles de mulas cargaron el equipaje por los pasos de Uspallata y Los Patos.",
	},
	{
		"q": "¿Qué batalla se libró en Chile el 12 de febrero de 1817, tras el cruce?",
		"opts": ["Batalla de Maipú", "Combate de San Lorenzo", "Batalla de Chacabuco", "Sitio de Montevideo"],
		"ok": 2,
		"dato": "Chacabuco fue la primera gran victoria del Ejército en Chile.",
	},
	{
		"q": "¿Cuál era el gran objetivo del plan continental de San Martín?",
		"opts": ["Liberar Chile y luego Perú del dominio realista", "Comerciar con las colonias del Pacífico", "Fundar una nueva capital en los Andes", "Conquistar el Alto Perú"],
		"ok": 0,
		"dato": "El objetivo era liberar Chile y llegar por mar al Perú.",
	},
	{
		"q": "¿Cómo se llamaba el campamento donde San Martín entrenó al Ejército?",
		"opts": ["El Plumerillo", "La Fortaleza", "Yatasto", "El Retiro"],
		"ok": 0,
		"dato": "El Plumerillo, cerca de Mendoza, fue el campamento base entre 1816 y 1817.",
	},
	{
		"q": "¿Qué pasos de montaña usó el Ejército para cruzar la cordillera?",
		"opts": ["Uspallata y Los Patos", "El Vergara y El Planchón", "Córdoba y Salta", "Bermejo y Pilcomayo"],
		"ok": 0,
		"dato": "La columna principal pasó por Los Patos y otra división por Uspallata.",
	},
	{
		"q": "¿Qué país quedó liberado de los realistas tras el cruce y la Batalla de Chacabuco?",
		"opts": ["Chile", "Paraguay", "Bolivia", "Uruguay"],
		"ok": 0,
		"dato": "Tras Chacabuco, San Martín entró en Santiago junto a Bernardo O'Higgins.",
	},
	{
		"q": "¿Con qué grado comandó San Martín el Ejército de los Andes?",
		"opts": ["General en Jefe", "Capitán", "Teniente coronel", "Sargento mayor"],
		"ok": 0,
		"dato": "San Martín fue nombrado General en Jefe del Ejército de los Andes en 1816.",
	},
	{
		"q": "¿Quiénes donaron sus joyas para ayudar a financiar la campaña?",
		"opts": ["Las damas de Mendoza", "Los comerciantes de Cádiz", "La corte de Portugal", "Los caudillos del norte"],
		"ok": 0,
		"dato": "Las damas mendocinas respondieron al llamado de San Martín y donaron sus joyas para la campaña.",
	},
	{
		"q": "¿Qué batalla de 1818 consolidó definitivamente la independencia de Chile?",
		"opts": ["Batalla de Maipú", "Batalla de Ayacucho", "Batalla de Junín", "Batalla de Trafalgar"],
		"ok": 0,
		"dato": "Maipú (5 de abril de 1818) selló la independencia de Chile.",
	},
	{
		"q": "¿Aproximadamente cuántos soldados formaron el Ejército de los Andes?",
		"opts": ["Alrededor de 5.000", "Alrededor de 500", "Alrededor de 50.000", "Alrededor de 200"],
		"ok": 0,
		"dato": "Cerca de 5.000 soldados, miles de mulas y cientos de caballos formaron la expedición.",
	},
	{
		"q": "¿Qué combate de 1813 fue el bautismo de fuego de los Granaderos a Caballo?",
		"opts": ["Combate de San Lorenzo", "Batalla de Tucumán", "Batalla de Salta", "Combate de Perdriel"],
		"ok": 0,
		"dato": "San Lorenzo (3 de febrero de 1813) fue la primera victoria de los Granaderos a Caballo.",
	},
	{
		"q": "¿Qué alimento conservado alimentó a la tropa durante el cruce?",
		"opts": ["El charqui: carne salada y secada al sol", "Queso fresco de cabra", "Pan recién horneado", "Pescado ahumado"],
		"ok": 0,
		"dato": "El charqui, carne salada y secada al sol, era la ración básica de la campaña (¡uno de los suministros que atrapaste!).",
	},
]

var question_index := 0
var score := 0
var answered := false
var round_questions: Array[Dictionary] = []

var sb_normal: StyleBoxFlat
var sb_ok: StyleBoxFlat
var sb_wrong: StyleBoxFlat

@onready var progress_label: Label = $TopBar/ProgressLabel
@onready var score_label: Label = $TopBar/ScoreLabel
@onready var question_label: Label = $Center/VBoxContainer/QuestionLabel
@onready var options_box: VBoxContainer = $Center/VBoxContainer/OptionsBox
@onready var feedback_label: Label = $Center/VBoxContainer/FeedbackLabel
@onready var next_button: Button = $Center/VBoxContainer/NextButton
@onready var end_layer: CanvasLayer = $EndLayer
@onready var logro_video: VideoStreamPlayer = $EndLayer/LogroVideo

func _ready() -> void:
	sb_normal = _make_style(Color(0.1, 0.15, 0.28))
	sb_ok = _make_style(Color(0.16, 0.5, 0.3))
	sb_wrong = _make_style(Color(0.55, 0.2, 0.16))
	_build_round()
	next_button.pressed.connect(_on_next)
	$EndLayer/EndBtn.pressed.connect(_on_end)
	# El video del logro se reproduce UNA sola vez: al terminar aparece el botón
	logro_video.finished.connect(_on_logro_video_finished, CONNECT_ONE_SHOT)
	_show_question()

# Sortea la ronda: QUESTIONS_PER_ROUND preguntas al azar del banco,
# cada una con sus opciones mezcladas.
func _build_round() -> void:
	var bank := QUESTIONS.duplicate()
	bank.shuffle()
	round_questions.clear()
	for i in QUESTIONS_PER_ROUND:
		round_questions.append(_shuffle_options(bank[i]))

func _shuffle_options(data: Dictionary) -> Dictionary:
	var opts: Array = (data["opts"] as Array).duplicate()
	var correct_text: String = opts[int(data["ok"])]
	opts.shuffle()
	var shuffled := data.duplicate()
	shuffled["opts"] = opts
	shuffled["ok"] = opts.find(correct_text)
	return shuffled

func _make_style(bg: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_border_width_all(2)
	sb.border_color = Color(0.851, 0.643, 0.255, 1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 18.0
	sb.content_margin_top = 10.0
	sb.content_margin_right = 18.0
	sb.content_margin_bottom = 10.0
	return sb

func _show_question() -> void:
	answered = false
	feedback_label.text = ""
	next_button.visible = false
	var data: Dictionary = round_questions[question_index]
	progress_label.text = "Pregunta %d / %d" % [question_index + 1, round_questions.size()]
	score_label.text = "Puntaje: %d" % score
	question_label.text = data["q"]
	for child in options_box.get_children():
		child.queue_free()
	var opts: Array = data["opts"]
	for i in opts.size():
		var btn := Button.new()
		btn.text = "%s)  %s" % [char(65 + i), opts[i]]
		btn.custom_minimum_size = Vector2(780, 54)
		btn.add_theme_font_size_override("font_size", 24)
		btn.add_theme_color_override("font_color", IVORY)
		btn.add_theme_color_override("font_hover_color", IVORY)
		btn.add_theme_color_override("font_pressed_color", IVORY)
		btn.add_theme_color_override("font_focus_color", IVORY)
		btn.add_theme_color_override("font_disabled_color", IVORY)
		btn.add_theme_stylebox_override("normal", sb_normal)
		btn.add_theme_stylebox_override("hover", sb_normal)
		btn.add_theme_stylebox_override("pressed", sb_normal)
		btn.add_theme_stylebox_override("disabled", sb_normal)
		btn.pressed.connect(_on_option.bind(i))
		options_box.add_child(btn)

func _on_option(index: int) -> void:
	if answered:
		return
	answered = true
	var data: Dictionary = round_questions[question_index]
	var ok: int = data["ok"]
	var buttons := options_box.get_children()
	for i in buttons.size():
		var b: Button = buttons[i]
		b.disabled = true
		if i == ok:
			b.add_theme_stylebox_override("normal", sb_ok)
			b.add_theme_stylebox_override("hover", sb_ok)
			b.add_theme_stylebox_override("pressed", sb_ok)
			b.add_theme_stylebox_override("disabled", sb_ok)
		elif i == index:
			b.add_theme_stylebox_override("normal", sb_wrong)
			b.add_theme_stylebox_override("hover", sb_wrong)
			b.add_theme_stylebox_override("pressed", sb_wrong)
			b.add_theme_stylebox_override("disabled", sb_wrong)
		else:
			b.modulate = Color(1, 1, 1, 0.4)
	if index == ok:
		score += POINTS_PER_CORRECT
		score_label.text = "Puntaje: %d" % score
		feedback_label.add_theme_color_override("font_color", GREEN)
		feedback_label.text = "¡Correcto, granadero! %s" % data["dato"]
	else:
		feedback_label.add_theme_color_override("font_color", RED)
		feedback_label.text = "Casi... %s" % data["dato"]
	next_button.visible = true
	next_button.text = "Siguiente pregunta" if question_index < round_questions.size() - 1 else "Ver mi ascenso"

func _on_next() -> void:
	question_index += 1
	if question_index < round_questions.size():
		_show_question()
	else:
		_finish()

func _finish() -> void:
	end_layer.visible = true
	# La banda sonora se silencia durante el video del logro
	MusicPlayer.pause_for_video()
	# Una sola vez: al terminar el video, aparece "Recibir mi ascenso"
	logro_video.play()

func _on_logro_video_finished() -> void:
	MusicPlayer.resume_after_video()
	$EndLayer/EndBtn.visible = true

func _on_end() -> void:
	GameManager.add_score(score)
	GameManager.completed_minigames += 1
	GameManager.check_promotion()
	get_tree().change_scene_to_file("res://scenes/LevelCompleteScreen.tscn")
