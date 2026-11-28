# Level5Manager.gd
# Misión 5 — "El cañón de Chacabuco": el granadero carga y apunta un cañón
# para derribar el campamento realista. ↑/↓ ajustan el ángulo; mantener
# ESPACIO (o clic izquierdo) carga el cañón y al soltar se dispara.
# Cada estructura alcanzada se derrumba con partículas y suma puntos.
extends Node2D

const BALL := preload("res://assets/gdd/cannonball.png")
const PARTICLE := preload("res://assets/gdd/particle_soft.png")
const TEXTURES := {
	"tienda": preload("res://assets/gdd/camp_tienda.png"),
	"barricada": preload("res://assets/gdd/camp_barricada.png"),
	"carreta": preload("res://assets/gdd/camp_carreta.png"),
	"polvorin": preload("res://assets/gdd/camp_polvorin.png"),
	"bandera": preload("res://assets/gdd/camp_bandera.png"),
}
# [tipo, x, y, puntos] — 8 estructuras del campamento realista
const LAYOUT := [
	["tienda", 420, 510, 100],
	["barricada", 585, 560, 80],
	["carreta", 760, 525, 120],
	["polvorin", 900, 560, 150],
	["bandera", 700, 430, 200],
	["tienda", 1010, 510, 100],
	["carreta", 1160, 545, 120],
	["barricada", 330, 580, 80],
]

const TOTAL_TARGETS := 8
const COUNT_LIMIT := 100
const MIN_ANGLE := 12.0
const MAX_ANGLE := 78.0
const CHARGE_TIME := 1.3
const GRAVITY := 720.0
const SPEED_MIN := 380.0
const SPEED_MAX := 900.0
const GOLD := Color(0.851, 0.643, 0.255)
const IVORY := Color(0.949, 0.925, 0.859)
const RED := Color(0.92, 0.3, 0.24)
const CANNON_PIVOT := Vector2(170, 575)
const MUZZLE_LENGTH := 190.0

@onready var barrel: Sprite2D = $Cannon/Barrel
@onready var gunner: Sprite2D = $Gunner
@onready var aim_line: Line2D = $AimLine
@onready var projectiles: Node2D = $Projectiles
@onready var targets_root: Node2D = $Targets
@onready var charge_fill: ColorRect = $HudLayer/ChargeBG/ChargeFill
@onready var timer_label: Label = $HudLayer/TimerLabel
@onready var targets_label: Label = $HudLayer/TargetsLabel
@onready var angle_label: Label = $HudLayer/AngleLabel
@onready var instruction_label: Label = $HudLayer/InstructionLabel
@onready var win_layer: CanvasLayer = $WinLayer
@onready var fail_layer: CanvasLayer = $FailLayer

var active := true
var elapsed := 0.0
var destroyed := 0
var score := 0
var charge := 0.0
var charging := false
var angle_deg := 45.0


func _ready() -> void:
	_create_targets()
	var continue_btn := $WinLayer/BtnContinue as Button
	if continue_btn != null:
		continue_btn.pressed.connect(_on_continue)
	var retry_btn := $FailLayer/Center/Panel/VBox/BtnRetry as Button
	if retry_btn != null:
		retry_btn.pressed.connect(_on_retry)
	_update_hud()
	_fade_instruction()
	if gunner != null:
		var idle := create_tween().set_loops()
		idle.tween_property(gunner, "position:y", gunner.position.y - 3.0, 0.9) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		idle.tween_property(gunner, "position:y", gunner.position.y, 0.9) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _create_targets() -> void:
	for entry in LAYOUT:
		var tex := TEXTURES[entry[0]] as Texture2D
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.position = Vector2(entry[1], entry[2])
		sprite.set_meta("size", Vector2(tex.get_width(), tex.get_height()))
		sprite.set_meta("points", int(entry[3]))
		targets_root.add_child(sprite)


func _process(delta: float) -> void:
	if not active:
		return

	# Apuntar con las flechas verticales
	if Input.is_action_pressed("ui_up"):
		angle_deg = minf(angle_deg + 45.0 * delta, MAX_ANGLE)
	if Input.is_action_pressed("ui_down"):
		angle_deg = maxf(angle_deg - 45.0 * delta, MIN_ANGLE)
	barrel.rotation = deg_to_rad(-angle_deg)

	# Cargar con ESPACIO o clic; al soltar, disparar
	var pressed := Input.is_action_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if pressed:
		charging = true
		charge = minf(charge + delta / CHARGE_TIME, 1.0)
	elif charging:
		charging = false
		_fire()

	_update_aim()
	_update_projectiles(delta)

	# Contador hacia arriba: 0 → 100, sumando 1 por segundo
	elapsed += delta
	if elapsed >= float(COUNT_LIMIT):
		_update_hud()
		_lose()
		return
	_update_hud()


# ---------------------------------------------------------------- disparo ---
func _direction() -> Vector2:
	var rad := deg_to_rad(angle_deg)
	return Vector2(cos(rad), -sin(rad))


func _muzzle() -> Vector2:
	return CANNON_PIVOT + _direction() * MUZZLE_LENGTH


func _update_aim() -> void:
	aim_line.clear_points()
	var speed := lerpf(SPEED_MIN, SPEED_MAX, maxf(charge, 0.35))
	var velocity := _direction() * speed
	var pos := _muzzle()
	for i in range(30):
		aim_line.add_point(pos)
		velocity.y += GRAVITY * 0.045
		pos += velocity * 0.045
		if pos.y > 636.0 or pos.x > 1280.0:
			break


func _fire() -> void:
	var ball := Sprite2D.new()
	ball.texture = BALL
	var pos := _muzzle()
	ball.global_position = pos
	ball.z_index = 3
	var speed := lerpf(SPEED_MIN, SPEED_MAX, maxf(charge, 0.16))
	ball.set_meta("velocity", _direction() * speed)
	projectiles.add_child(ball)
	_spawn_burst(pos, Color(1.0, 0.82, 0.45), 20)
	# Retroceso del cañón
	var tw := create_tween()
	tw.tween_property(barrel, "position:x", barrel.position.x - 10.0, 0.07)
	tw.tween_property(barrel, "position:x", 0.0, 0.18)
	if gunner != null:
		# El granadero retrocede un instante al disparar
		var reaction := create_tween()
		reaction.tween_property(gunner, "scale", Vector2(0.53, 0.46), 0.08)
		reaction.tween_property(gunner, "scale", Vector2(0.5, 0.5), 0.22)
	charge = 0.0


func _update_projectiles(delta: float) -> void:
	for child in projectiles.get_children():
		var ball := child as Sprite2D
		if ball == null:
			continue
		var velocity := Vector2(ball.get_meta("velocity"))
		velocity.y += GRAVITY * delta
		ball.set_meta("velocity", velocity)
		ball.global_position += velocity * delta
		if ball.global_position.x > 1300.0 or ball.global_position.x < -40.0 \
			or ball.global_position.y > 700.0:
			_spawn_burst(ball.global_position, Color(0.72, 0.66, 0.55), 8)
			ball.queue_free()
			continue
		for target_child in targets_root.get_children():
			var target := target_child as Sprite2D
			if target == null or target.has_meta("destroyed"):
				continue
			var size := Vector2(target.get_meta("size"))
			var rect := Rect2(target.position - size * 0.5, size)
			if rect.has_point(ball.global_position):
				_destroy_target(target, ball.global_position)
				ball.queue_free()
				break


# ------------------------------------------------------------- derrumbe ---
func _destroy_target(target: Sprite2D, at: Vector2) -> void:
	target.set_meta("destroyed", true)
	destroyed += 1
	var points := int(target.get_meta("points"))
	score += points
	GameManager.add_score(points)
	_spawn_burst(at, GOLD, 26)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(target, "rotation", deg_to_rad(randf_range(-70.0, 70.0)), 0.45)
	tw.tween_property(target, "position:y", target.position.y + 28.0, 0.45)
	tw.tween_property(target, "scale", Vector2(0.7, 0.7), 0.45)
	tw.tween_property(target, "modulate:a", 0.0, 0.45)
	tw.chain().tween_callback(target.queue_free)
	_spawn_float_label("+%d  ¡Derribado!" % points, at)
	_update_hud()
	if destroyed >= TOTAL_TARGETS:
		_win()


func _spawn_burst(pos: Vector2, color: Color, amount: int) -> void:
	var burst := CPUParticles2D.new()
	burst.texture = PARTICLE
	burst.amount = amount
	burst.lifetime = 0.7
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.direction = Vector2(0, -1)
	burst.spread = 180.0
	burst.gravity = Vector2(0, 220)
	burst.initial_velocity_min = 70.0
	burst.initial_velocity_max = 230.0
	burst.scale_amount_min = 0.4
	burst.scale_amount_max = 1.2
	burst.color = color
	burst.global_position = pos
	add_child(burst)
	burst.emitting = true
	var tw := create_tween()
	tw.tween_interval(1.0)
	tw.tween_callback(burst.queue_free)


func _spawn_float_label(text: String, pos: Vector2) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos + Vector2(-90.0, -30.0)
	lbl.add_theme_color_override("font_color", IVORY)
	lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.12))
	lbl.add_theme_constant_override("outline_size", 6)
	lbl.add_theme_font_size_override("font_size", 24)
	add_child(lbl)
	var tw := create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 60.0, 1.0) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 1.0).set_delay(0.3)
	tw.tween_callback(lbl.queue_free)


# ------------------------------------------------------------------- HUD ---
func _update_hud() -> void:
	timer_label.text = "Contador: %d / %d" % [int(floor(elapsed)), COUNT_LIMIT]
	timer_label.modulate = RED if elapsed >= 85.0 else IVORY
	targets_label.text = "Campamento derribado: %d / %d" % [destroyed, TOTAL_TARGETS]
	angle_label.text = "Ángulo: %d°   Carga: %d%%" % [roundi(angle_deg), roundi(charge * 100.0)]
	charge_fill.size = Vector2(258.0 * charge, 10.0)


func _fade_instruction() -> void:
	var tw := create_tween()
	tw.tween_interval(9.0)
	tw.tween_property(instruction_label, "modulate:a", 0.0, 1.0)


# --------------------------------------------------------------- cierre ---
func _win() -> void:
	active = false
	win_layer.visible = true
	MusicPlayer.pause_for_video()
	var video: VideoStreamPlayer = $WinLayer/LogroVideo
	video.finished.connect(_on_video_finished, CONNECT_ONE_SHOT)
	video.play()


func _on_video_finished() -> void:
	MusicPlayer.resume_after_video()
	var continue_btn := $WinLayer/BtnContinue as Button
	if continue_btn != null:
		continue_btn.visible = true


func _lose() -> void:
	active = false
	fail_layer.visible = true
	var msg: Label = $FailLayer/Center/Panel/VBox/Msg
	var tw := create_tween().set_loops()
	tw.tween_property(msg, "modulate:a", 0.55, 0.65) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(msg, "modulate:a", 1.0, 0.65) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_continue() -> void:
	GameManager.completed_minigames += 1
	GameManager.check_promotion()
	get_tree().change_scene_to_file("res://scenes/LevelCompleteScreen.tscn")


func _on_retry() -> void:
	get_tree().reload_current_scene()
