# Hazard.gd
# Riesgo de la Travesía de la Cordillera (Nivel 4): derrumbes, ventiscas
# y abismos que caen hacia el granadero. No se recolectan: se esquivan.
# Si alcanzan al CatchArea del jugador, avisan "hit" y el manager resta energía.
extends Area2D

signal hit(kind: String)
signal missed(kind: String)

const KIND_COLORS := {
	"Derrumbe": Color(0.42, 0.32, 0.24),
	"Ventisca": Color(0.88, 0.93, 1.0, 0.8),
	"Abismo": Color(0.12, 0.1, 0.2),
}

var kind := "Derrumbe"
var fall_speed := 280.0
var falling := true
var _sway_time := 0.0

func setup(p_kind: String, p_speed: float) -> void:
	kind = p_kind
	fall_speed = p_speed

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	_sway_time = randf() * TAU
	# Cuerpo visual: polígono irregular según el tipo de riesgo
	var poly := Polygon2D.new()
	poly.polygon = _shape_points()
	poly.color = KIND_COLORS.get(kind, Color(0.4, 0.3, 0.2))
	add_child(poly)
	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 34.0
	cs.shape = shape
	add_child(cs)

func _shape_points() -> PackedVector2Array:
	var pts := PackedVector2Array()
	if kind == "Ventisca":
		# Remolino de nieve: círculo grande y difuso
		for i in 10:
			var ang := TAU * i / 10.0
			pts.append(Vector2(cos(ang), sin(ang)) * 40.0)
		return pts
	# Roca (derrumbe) o grieta (abismo): contorno irregular
	for i in 7:
		var ang := TAU * i / 7.0 + randf_range(-0.25, 0.25)
		var r := randf_range(24.0, 40.0)
		pts.append(Vector2(cos(ang), sin(ang)) * r)
	return pts

func _process(delta: float) -> void:
	if not falling:
		return
	position.y += fall_speed * delta
	_sway_time += delta * 2.6
	rotation = sin(_sway_time) * 0.18
	if position.y > 680.0:
		falling = false
		missed.emit(kind)
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if not falling:
		return
	if area.is_in_group("player_catch"):
		falling = false
		hit.emit(kind)
		queue_free()
