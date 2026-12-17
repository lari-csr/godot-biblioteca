class_name Room
extends Node2D
## Um cenário (ou um close, com closeup = true). Contém o desenho, os
## Hotspot, a WalkArea e as entradas (Marker2D dentro de um nó "Entries").
## Quem controla tudo é o Adventure; a sala só responde perguntas.

## Pede ao Adventure para rodar uma ação (usado por closes com script próprio, como o cadeado).
signal action_requested(action: ActionData, at: Vector2)

@export var room_name: String = ""
## Close: aparece por cima da sala, sem personagem, com botão de voltar.
@export var closeup: bool = false
@export var walk_area: WalkArea
@export_group("Perspectiva")
## O personagem tem far_scale em y = far_y e near_scale em y = near_y.
@export var far_y: float = 160.0
@export var near_y: float = 290.0
@export var far_scale: float = 0.6
@export var near_scale: float = 1.0


func hotspots() -> Array[Hotspot]:
	var out: Array[Hotspot] = []
	for n in find_children("*", "Hotspot", true, false):
		out.append(n as Hotspot)
	return out


## Hotspot visível no ponto; o de cima (último na árvore) ganha.
func hotspot_at(global_point: Vector2) -> Hotspot:
	var list := hotspots()
	for i in range(list.size() - 1, -1, -1):
		if list[i].contains(global_point):
			return list[i]
	return null


## Ponto de entrada pelo nome (Marker2D em "Entries"). Sem nome: o primeiro.
func entry_point(entry_name: String) -> Vector2:
	var entries := get_node_or_null("Entries")
	if entries and entries.get_child_count() > 0:
		var m := entries.get_node_or_null(entry_name) as Node2D
		if not m:
			m = entries.get_child(0) as Node2D
		return m.global_position
	return Vector2(320, 260)


## Atualiza o que depende das variáveis (hotspots e FlagToggle).
func refresh(flags: Dictionary) -> void:
	for h in hotspots():
		h.refresh(flags)
	for n in find_children("*", "FlagToggle", true, false):
		(n as FlagToggle).refresh(flags)
	if walk_area:
		walk_area.rebuild()


func set_debug(on: bool) -> void:
	for h in hotspots():
		h.show_debug = on
	if walk_area:
		walk_area.show_debug = on


## Closes com script próprio podem tratar o clique antes (devolva true se tratou).
func handle_click(_global_point: Vector2, _right: bool) -> bool:
	return false
