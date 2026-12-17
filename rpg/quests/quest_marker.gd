class_name QuestMarker
extends Node2D
## Desenha "!" (tem missão) ou "?" (hora de entregar) sobre o NPC.

@export var quest_log: QuestLog
@export var npc_id: StringName
@export var height: float = -52.0

var _mark: String = ""
var _t: float = 0.0


func _ready() -> void:
	if quest_log:
		quest_log.changed.connect(refresh)
	refresh()


func refresh() -> void:
	_mark = quest_log.marker_for(npc_id) if quest_log else ""
	queue_redraw()


func _process(delta: float) -> void:
	if _mark != "":
		_t += delta
		queue_redraw()


func _draw() -> void:
	if _mark == "":
		return
	var y := height + sin(_t * 4.0) * 3.0
	var col := Color(1.0, 0.85, 0.2) if _mark == "!" else Color(0.5, 0.9, 1.0)
	draw_circle(Vector2(0, y), 11.0, Color(0, 0, 0, 0.55))
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(-5, y + 7), _mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 4, Color.BLACK)
	draw_string(font, Vector2(-5, y + 7), _mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, col)
