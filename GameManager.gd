# GameManager.gd
extends Node

const SAVE_PATH := "user://partida_guardada.json"

var current_rank: RankData.RankType = RankData.RankType.RECLUTA
var completed_minigames: int = 0
var total_score: int = 0 # Puntaje acumulado de todos los minijuegos (Museo)

signal rank_promoted(new_rank: RankData.RankType)

func check_promotion() -> void:
	match completed_minigames:
		1: promote_to(RankData.RankType.SOLDADO)
		2: promote_to(RankData.RankType.CABO)
		3: promote_to(RankData.RankType.SARGENTO)
		4: promote_to(RankData.RankType.GRANADERO_HONORARIO)

func promote_to(new_rank: RankData.RankType) -> void:
	if new_rank > current_rank:
		current_rank = new_rank
		rank_promoted.emit(current_rank)

func add_score(points: int) -> void:
	total_score += points

# Reinicia la campaña para volver a empezar desde el Login.
func reset() -> void:
	current_rank = RankData.RankType.RECLUTA
	completed_minigames = 0
	total_score = 0

# --------------------------------------------------------------- guardado ---
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


# Guarda el progreso de la campaña (nombre, avatar, rango, misiones y puntos).
func save_game() -> bool:
	var data := {
		"player_name": UserData.player_name,
		"avatar_skin": UserData.avatar_skin,
		"avatar_hat": UserData.avatar_hat,
		"completed_minigames": completed_minigames,
		"total_score": total_score,
		"current_rank": int(current_rank),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("No se pudo abrir el archivo de guardado: %s" % SAVE_PATH)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	return true


# Restaura el progreso guardado. Devuelve false si no hay partida válida.
func load_game() -> bool:
	if not has_save():
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var data: Variant = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return false
	UserData.player_name = String(data.get("player_name", "Recluta"))
	UserData.avatar_skin = int(data.get("avatar_skin", 0))
	UserData.avatar_hat = int(data.get("avatar_hat", 0))
	completed_minigames = int(data.get("completed_minigames", 0))
	total_score = int(data.get("total_score", 0))
	current_rank = int(data.get("current_rank", 0))
	return true
