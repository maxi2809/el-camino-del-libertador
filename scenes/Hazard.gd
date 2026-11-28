# Hazard.gd
# Riesgo de la Travesía de la Cordillera (Nivel 4): derrumbes, ventiscas
# y abismos que caen hacia el granadero. No se recolectan: se esquivan.
# Si alcanzan al CatchArea del jugador, avisan "hit" y el manager resta energía.
# Cada tipo tiene arte propio, resplandor pulsante, estela de partículas y
# una pequeña explosión al impactar.
extends Area2D

signal hit(kind: String)
signal missed(kind: String)

const TEXTS := {
	"Derrumbe": preload("res://assets/gdd/hazard_derrumbe.png"),
	"Ventisca": preload("res://assets/gdd/hazard_ventisca.png"),
	"Abismo": preload("res://assets/gdd/hazard_abismo.png"),
}
const GLOW := preload("res://assets/gdd/hazard_glow.png")
const PARTICLE := preload("res://assets/gdd/particle_soft.png")

const COLORS := {
	"Derrumbe": Color(0.95, 0.62, 0.28, 1),
	"Ventisca": Color(0.72, 0.88, 1.0, 1),
	"Abismo": Color(0.68, 0.42, 0.95, 1),
}

var kind := "Derrumbe"
var fall_speed := 280.0
var falling := true
var _sway_time := 0.0
var _glow: Sprite2D
var _icon: Sprite2D


func setup(p_kind: String, p_speed: float) -> void:
	kind = p_kind
	fall_speed = p_speed


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	_sway_time = randf() * TAU

	# Resplandor detrás del riesgo (modo aditivo, se tiñe según el tipo)
	_glow = Sprite2D.new()
	_glow.texture = GLOW
	_glow.scale = Vector2.ONE * 1.35
	_glow.modulate = COLORS.get(kind, Color.WHITE)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = mat
	_glow.z_index = -1
	add_child(_glow)

	# Ícono principal
	_icon = Sprite2D.new()
	_icon.texture = TEXTS.get(kind, TEXTS["Derrumbe"])
	_icon.scale = Vector2.ONE * 0.85
	add_child(_icon)

	# Estela de partículas: polvo en el derrumbe, nieve en la ventisca,
	# chispas oscuras en el abismo.
	var trail := CPUParticles2D.new()
	trail.texture = PARTICLE
	trail.amount = 10
	trail.lifetime = 0.55
	trail.direction = Vector2(0, -1)
	trail.spread = 35.0
	trail.gravity = Vector2(0, -60)
	trail.initial_velocity_min = 20.0
	trail.initial_velocity_max = 60.0
	trail.scale_amount_min = 0.25
	trail.scale_amount_max = 0.55
	trail.color = COLORS.get(kind, Color.WHITE)
	trail.emitting = true
	add_child(trail)

	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 34.0
	cs.shape = shape
	add_child(cs)


func _process(delta: float) -> void:
	if not falling:
		return
	position.y += fall_speed * delta
	_sway_time += delta * 2.6
	rotation = sin(_sway_time) * 0.18
	# Latido del resplandor: se agranda y se apaga suavemente
	var pulse: float = 1.25 + sin(_sway_time * 2.3) * 0.18
	_glow.scale = Vector2.ONE * pulse
	_glow.modulate.a = 0.65 + sin(_sway_time * 2.3) * 0.25


func _on_area_entered(area: Area2D) -> void:
	if not falling:
		return
	if area.is_in_group("player_catch"):
		falling = false
		_burst()
		hit.emit(kind)
		queue_free()


func _burst() -> void:
	# Explosión breve de partículas en el punto de impacto
	var burst := CPUParticles2D.new()
	burst.texture = PARTICLE
	burst.amount = 18
	burst.lifetime = 0.5
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.direction = Vector2(0, -1)
	burst.spread = 180.0
	burst.gravity = Vector2(0, 140)
	burst.initial_velocity_min = 80.0
	burst.initial_velocity_max = 190.0
	burst.scale_amount_min = 0.3
	burst.scale_amount_max = 0.8
	burst.color = COLORS.get(kind, Color.WHITE)
	burst.global_position = global_position
	if get_parent():
		get_parent().add_child(burst)
		burst.emitting = true
		# El tween se ata a la explosión (no al riesgo, que se libera ya mismo)
		var tw := burst.create_tween()
		tw.tween_interval(0.7)
		tw.tween_callback(burst.queue_free)
