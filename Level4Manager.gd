# Level4Manager.gd
# Nivel 4 "La Travesía de la Cordillera": el granadero escala hasta la cima
# de los Andes (5.000 m) esquivando riesgos —derrumbes, ventiscas y abismos—
# mientras rescata suministros. Consigna: sobrevivir la travesía (60 s) con
# energía suficiente. Cada riesgo golpeado resta ENERGÍA (−30) y, de vez en
# cuando, aparece un ALIMENTO ENERGIZANTE que recupera lo perdido (+25).
# Al llegar a la cima: video del logro en pantalla completa (una sola vez,
# con la banda sonora silenciada) y ascenso a GRANADERO HONORARIO.
# - Si la energía llega a cero: mensaje motivador + "Jugar nuevamente".
extends Node2D

const CollectibleScene := preload("res://scenes/Collectible.tscn")
const HazardScript := preload("res://scenes/Hazard.gd")
const GOLD := Color(0.851, 0.643, 0.255)
const RED := Color(0.9, 0.28, 0.22)
const IVORY := Color(0.949, 0.925, 0.859)
const GREEN := Color(0.45, 0.85, 0.45)
const GLOW := preload("res://assets/gdd/hazard_glow.png")
const PARTICLE := preload("res://assets/gdd/particle_soft.png")

const SUPPLY_ICONS := {
	"Poncho Cordillerano": preload("res://assets/gdd/collect_poncho_n1.png"),
	"Pólvora Seca": preload("res://assets/gdd/collect_polvora_n1.png"),
	"Charqui": preload("res://assets/gdd/collect_charqui_n1.png"),
}
const ENERGIA_NOMBRE := "Frutas Secas Energéticas"
const ENERGIA_ICONO := preload("res://assets/gdd/collect_energia.png")
const HAZARD_KINDS: Array[String] = ["Derrumbe", "Ventisca", "Abismo"]
const POINTS_PER_SUPPLY := 10
const HAZARD_ENERGIA_COST := 30
const ENERGIZANTE_RECUPERA := 25
const BAR_WIDTH := 300.0

@export var traverse_time: float = 60.0
@export var start_altitude: int = 2800
@export var summit_altitude: int = 5000
@export var max_energia: int = 100

var score := 0
var energia := 100
var supplies_rescued := 0
var time_left := 0.0
var active := false
var _supply_accum := 0.0
var _supply_interval := 1.1
var _hazard_accum := 0.0
var _hazard_interval := 2.2
var _energizante_accum := 0.0
var _energizante_interval := 0.0

@onready var hud: CanvasLayer = $HudLayer
@onready var collectibles: Node2D = $Collectibles
@onready var timer_label: Label = $HudLayer/TimerLabel
@onready var altitude_label: Label = $HudLayer/AltitudeLabel
@onready var energy_label: Label = $HudLayer/EnergyLabel
@onready var energy_fill: ColorRect = $HudLayer/EnergyBG/EnergyFill
@onready var supplies_label: Label = $HudLayer/SuppliesLabel
@onready var instruction_label: Label = $HudLayer/InstructionLabel
@onready var hurt_flash: ColorRect = $HudLayer/HurtFlash
@onready var win_layer: CanvasLayer = $WinLayer
@onready var fail_layer: CanvasLayer = $FailLayer

func _ready() -> void:
	time_left = traverse_time
	energia = max_energia
	# El avatar usa el tono elegido en la creación de personaje
	$PlayerToken/Body.texture = load("res://assets/gdd/avatar_skin_%d.png" % UserData.avatar_skin)
	$WinLayer/BtnContinue.pressed.connect(_on_continue)
	$FailLayer/Center/Panel/VBox/BtnRetry.pressed.connect(_on_retry)
	_update_hud()
	_update_timer_label()
	_update_altitude()
	_energizante_interval = randf_range(7.0, 12.0)
	active = true
	_fade_instruction()

func _climb_progress() -> float:
	return clampf(1.0 - time_left / traverse_time, 0.0, 1.0)

func _process(delta: float) -> void:
	if not active:
		return
	# Cuenta regresiva hasta la cima: al llegar a 0, la travesía se logra
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		_update_timer_label()
		_win()
		return
	_update_timer_label()
	_update_altitude()
	# Suministros que rescatar (suman puntaje)
	_supply_accum += delta
	if _supply_accum >= _supply_interval:
		_supply_accum = 0.0
		_supply_interval = randf_range(0.8, 1.4)
		_spawn_supply()
	# Riesgos: cada vez más frecuentes a medida que sube la montaña
	_hazard_accum += delta
	if _hazard_accum >= _hazard_interval:
		_hazard_accum = 0.0
		_hazard_interval = lerpf(2.4, 1.0, _climb_progress())
		_spawn_hazard()
	# Alimento energizante: aparece al azar (7–12 s) solo si falta energía
	_energizante_accum += delta
	if _energizante_accum >= _energizante_interval:
		_energizante_accum = 0.0
		_energizante_interval = randf_range(7.0, 12.0)
		if energia < max_energia:
			_spawn_energizante()

func _spawn_supply() -> void:
	var item_name: String = SUPPLY_ICONS.keys().pick_random()
	var c := CollectibleScene.instantiate()
	c.position = Vector2(randf_range(100.0, 1180.0), -80.0)
	c.setup(item_name, SUPPLY_ICONS[item_name], randf_range(240.0, 340.0))
	_fit_icon(c, SUPPLY_ICONS[item_name])
	# CONNECT_DEFERRED: el procesamiento corre fuera del flush de física
	c.collected.connect(_on_supply_caught, CONNECT_DEFERRED)
	collectibles.add_child(c)

func _fit_icon(c: Area2D, tex: Texture2D) -> void:
	# Las fotos nuevas son más grandes: escala al tamaño de los íconos
	# originales (160 px) para conservar la zona de captura.
	var icon: Sprite2D = c.get_node("Icon")
	icon.scale = Vector2.ONE * (160.0 / maxf(tex.get_width(), tex.get_height()))

func _spawn_energizante() -> void:
	# Alimento energizante (pasas y nueces): recupera energía perdida
	var c := CollectibleScene.instantiate()
	c.position = Vector2(randf_range(100.0, 1180.0), -80.0)
	c.setup(ENERGIA_NOMBRE, ENERGIA_ICONO, randf_range(200.0, 260.0))
	_fit_icon(c, ENERGIA_ICONO)

	# Resplandor dorado-verde con latido continuo
	var glow := Sprite2D.new()
	glow.texture = GLOW
	glow.modulate = Color(0.55, 1.0, 0.48, 0.9)
	glow.scale = Vector2.ONE * 1.5
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	glow.z_index = -1
	c.add_child(glow)
	var tw := glow.create_tween().set_loops()
	tw.tween_property(glow, "scale", Vector2.ONE * 1.85, 0.65) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(glow, "scale", Vector2.ONE * 1.35, 0.65) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Chispas de energía que suben mientras cae
	var sparks := CPUParticles2D.new()
	sparks.texture = PARTICLE
	sparks.amount = 14
	sparks.lifetime = 0.7
	sparks.direction = Vector2(0, -1)
	sparks.spread = 40.0
	sparks.gravity = Vector2(0, -40)
	sparks.initial_velocity_min = 25.0
	sparks.initial_velocity_max = 70.0
	sparks.scale_amount_min = 0.2
	sparks.scale_amount_max = 0.5
	sparks.color = GREEN
	sparks.emitting = true
	c.add_child(sparks)

	c.collected.connect(_on_energizante_caught, CONNECT_DEFERRED)
	collectibles.add_child(c)

func _spawn_hazard() -> void:
	var h := Area2D.new()
	h.set_script(HazardScript)
	h.position = Vector2(randf_range(100.0, 1180.0), -80.0)
	h.setup(HAZARD_KINDS.pick_random(), randf_range(250.0, 350.0))
	h.hit.connect(_on_hazard_hit, CONNECT_DEFERRED)
	collectibles.add_child(h)

func _on_supply_caught(_item_name: String) -> void:
	if not active:
		return
	supplies_rescued += 1
	score += POINTS_PER_SUPPLY
	_update_hud()
	if has_node("PlayerToken"):
		$PlayerToken.celebrate()
		_spawn_float_label("+1 %s" % _item_name, GOLD)

func _on_energizante_caught(_item_name: String) -> void:
	if not active:
		return
	energia = mini(energia + ENERGIZANTE_RECUPERA, max_energia)
	_update_hud()
	_spawn_burst($PlayerToken.global_position + Vector2(0.0, -90.0), GREEN)
	if has_node("PlayerToken"):
		$PlayerToken.celebrate()
		_spawn_float_label("+%d energía ¡%s!" % [ENERGIZANTE_RECUPERA, ENERGIA_NOMBRE], GREEN)

func _spawn_burst(pos: Vector2, color: Color) -> void:
	# Explosión de chispas al recoger el alimento energizante
	var burst := CPUParticles2D.new()
	burst.texture = PARTICLE
	burst.amount = 22
	burst.lifetime = 0.6
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.direction = Vector2(0, -1)
	burst.spread = 180.0
	burst.gravity = Vector2(0, 120)
	burst.initial_velocity_min = 90.0
	burst.initial_velocity_max = 210.0
	burst.scale_amount_min = 0.3
	burst.scale_amount_max = 0.8
	burst.color = color
	burst.global_position = pos
	add_child(burst)
	burst.emitting = true
	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_callback(burst.queue_free)

func _on_hazard_hit(kind: String) -> void:
	if not active:
		return
	energia -= HAZARD_ENERGIA_COST
	_update_hud()
	_flash_hurt()
	_spawn_float_label("¡%s! Energía −%d" % [kind, HAZARD_ENERGIA_COST], RED)
	if energia <= 0:
		_lose()

func _update_hud() -> void:
	var ratio: float = clampf(float(energia) / float(max_energia), 0.0, 1.0)
	energy_fill.size = Vector2(BAR_WIDTH * ratio, energy_fill.size.y)
	# El relleno pasa de dorado a rojo cuando la energía está baja
	energy_fill.color = RED if ratio < 0.35 else GOLD
	energy_label.text = "Energía: %d %%" % maxi(energia, 0)
	energy_label.add_theme_color_override("font_color", RED if ratio < 0.35 else IVORY)
	supplies_label.text = "Rescatados: %d" % supplies_rescued

func _update_timer_label() -> void:
	timer_label.text = "Tiempo: %d s" % ceili(time_left)
	if time_left <= 15.0 and active:
		timer_label.add_theme_color_override("font_color", RED)
	else:
		timer_label.add_theme_color_override("font_color", GOLD)

func _update_altitude() -> void:
	var alt := int(lerpf(float(start_altitude), float(summit_altitude), _climb_progress()))
	altitude_label.text = "Altitud: %d m / %d m" % [alt, summit_altitude]

func _spawn_float_label(text: String, color: Color) -> void:
	# Texto flotante sobre el avatar (rescate, energizante o riesgo)
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 26)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.position = $PlayerToken.position + Vector2(-80.0, -320.0)
	hud.add_child(lbl)
	var tw := create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 60.0, 1.1) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 1.1).set_delay(0.3)
	tw.tween_callback(lbl.queue_free)

func _flash_hurt() -> void:
	# Destello rojo breve al recibir un riesgo
	hurt_flash.modulate.a = 0.35
	var tw := create_tween()
	tw.tween_property(hurt_flash, "modulate:a", 0.0, 0.45)

func _freeze_gameplay() -> void:
	active = false
	$PlayerToken.controls_enabled = false
	for c in collectibles.get_children():
		c.falling = false

func _win() -> void:
	_freeze_gameplay()
	# Bonus final: 1 punto por cada punto de energía con el que se llegó
	score += maxi(energia, 0)
	win_layer.visible = true
	# La banda sonora se silencia durante el video del logro
	MusicPlayer.pause_for_video()
	# El video del logro ocupa TODA la pantalla y se reproduce UNA sola vez;
	# al terminar aparece el botón para avanzar.
	var video: VideoStreamPlayer = $WinLayer/LogroVideo
	video.finished.connect(_on_logro_video_finished, CONNECT_ONE_SHOT)
	video.play()

func _on_logro_video_finished() -> void:
	MusicPlayer.resume_after_video()
	$WinLayer/BtnContinue.visible = true

func _lose() -> void:
	_freeze_gameplay()
	fail_layer.visible = true
	# Mensaje flotante: pulso suave del texto motivador
	var msg: Label = $FailLayer/Center/Panel/VBox/Msg
	var tw := create_tween().set_loops()
	tw.tween_property(msg, "modulate:a", 0.55, 0.65) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(msg, "modulate:a", 1.0, 0.65) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_continue() -> void:
	GameManager.add_score(score)
	GameManager.completed_minigames += 1
	GameManager.check_promotion()  # caso 4 → GRANADERO HONORARIO
	get_tree().change_scene_to_file("res://scenes/LevelCompleteScreen.tscn")

func _on_retry() -> void:
	get_tree().reload_current_scene()

func _fade_instruction() -> void:
	var tw := create_tween()
	tw.tween_interval(6.0)
	tw.tween_property(instruction_label, "modulate:a", 0.0, 1.0)
