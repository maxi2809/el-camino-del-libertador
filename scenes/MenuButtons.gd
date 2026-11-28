# MenuButtons.gd
# Utilitario compartido por todos los niveles: conecta los botones marcados
# con los grupos "menu_save_button" y "menu_main_button".
#  - Guardar: escribe el progreso de la campaña en user://partida_guardada.json.
#  - Menú principal: guarda y vuelve al Login (pantalla de inicio).
# Se agrega como un Node cualquiera dentro de cada escena de nivel.
extends Node

const MAIN_MENU := "res://scenes/LoginUI.tscn"

var _original_texts := {}


func _ready() -> void:
	for node in get_tree().get_nodes_in_group("menu_save_button"):
		var button := node as Button
		if button != null:
			_original_texts[button.get_instance_id()] = button.text
			button.pressed.connect(_on_save.bind(button))
	for node in get_tree().get_nodes_in_group("menu_main_button"):
		var button := node as Button
		if button != null:
			button.pressed.connect(_on_main_menu)


func _on_save(button: Button) -> void:
	var ok := GameManager.save_game()
	button.text = "¡Partida guardada!" if ok else "No se pudo guardar"
	await get_tree().create_timer(1.4).timeout
	button.text = String(_original_texts.get(button.get_instance_id(), "Guardar partida"))


func _on_main_menu() -> void:
	GameManager.save_game()
	get_tree().change_scene_to_file(MAIN_MENU)
