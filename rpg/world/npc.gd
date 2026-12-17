class_name Npc
extends Node2D
## NPC da vila: desenho, nome, aviso de missão e rotina.
## Interagir emite `talk_requested`; a cena abre a conversa.

signal talk_requested(npc: Npc)

@export var data: NpcData
@export var quest_log: QuestLog
@export var clock: GameClock
## Distância para conversar (maior que o normal: dá para falar por cima do balcão).
@export var talk_radius: float = 60.0

var routine: NpcRoutine
var _t: float = 0.0
var _facing: Vector2 = Vector2.DOWN
var _last_pos: Vector2


func _ready() -> void:
	add_to_group(&"npcs")
	var inter := Interactable.new()
	inter.prompt = "Falar com " + data.display_name
	inter.radius = talk_radius
	inter.interacted.connect(func(_by: Node) -> void: talk_requested.emit(self))
	add_child(inter)
	var marker := QuestMarker.new()
	marker.quest_log = quest_log
	marker.npc_id = data.id
	add_child(marker)
	routine = NpcRoutine.new()
	routine.body = self
	routine.clock = clock
	routine.steps = data.routine
	add_child(routine)
	_last_pos = position


func _process(delta: float) -> void:
	_t += delta
	var moved := position - _last_pos
	if moved.length() > 0.01:
		_facing = moved
	_last_pos = position
	queue_redraw()


func _draw() -> void:
	var bob := absf(sin(_t * 10.0)) * -2.0 if routine and routine.walking else 0.0
	PersonDrawer.draw(self, data.skin, data.hair, data.shirt, _facing, Color(0, 0, 0, 0), bob)
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(data.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string_outline(font, Vector2(-w / 2.0, -26), data.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 3, Color(0, 0, 0, 0.7))
	draw_string(font, Vector2(-w / 2.0, -26), data.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
