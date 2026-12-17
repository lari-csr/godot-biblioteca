class_name JournalWindow
extends GameWindow
## Diário de missões: lista à esquerda, objetivos e recompensas à direita.

var quest_log: QuestLog
var _list: ItemList
var _detail: RichTextLabel
var _shown: Array[QuestData] = []


func _init() -> void:
	super("Diário de missões", Vector2(820, 440))


func setup(p_log: QuestLog) -> void:
	quest_log = p_log
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(row)
	_list = ItemList.new()
	_list.custom_minimum_size = Vector2(260, 360)
	_list.focus_mode = Control.FOCUS_NONE
	_list.item_selected.connect(func(i: int) -> void: _show(_shown[i]))
	row.add_child(_list)
	_detail = UiKit.rich("", 500)
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_detail)
	quest_log.changed.connect(func() -> void: if visible: refresh())


func refresh() -> void:
	var sel := _list.get_selected_items()
	var keep: QuestData = _shown[sel[0]] if not sel.is_empty() and sel[0] < _shown.size() else null
	_list.clear()
	_shown.clear()
	var order := [QuestLog.State.READY, QuestLog.State.ACTIVE, QuestLog.State.DONE]
	for st in order:
		for q in quest_log.in_journal():
			if quest_log.state(q) == st:
				var tag: String = {QuestLog.State.READY: "? ", QuestLog.State.ACTIVE: "• ", QuestLog.State.DONE: "✔ "}[st]
				_list.add_item(tag + q.title)
				_list.set_item_custom_fg_color(_list.item_count - 1,
					Color(0.5, 0.9, 1.0) if st == QuestLog.State.READY else (Color.WHITE if st == QuestLog.State.ACTIVE else Color(0.5, 0.5, 0.55)))
				_shown.append(q)
	if _shown.is_empty():
		_detail.text = "[color=#888]Nenhuma missão ainda.\nProcure NPCs com [color=#ffd633]![/color] sobre a cabeça.[/color]"
		return
	var idx := maxi(_shown.find(keep), 0)
	_list.select(idx)
	_show(_shown[idx])


func _show(q: QuestData) -> void:
	var st := quest_log.state(q)
	var t := "[font_size=20][b]%s[/b][/font_size]\n[color=#%s]%s[/color]\n\n" % [q.title, UiKit.hex(UiKit.TEXT_DIM), q.description]
	t += "[b]Objetivos[/b]\n"
	for i in q.objectives.size():
		var pr := quest_log.objective_progress(q, i)
		var done := pr.x >= pr.y
		t += "[color=#%s]%s %s  %d/%d[/color]\n" % [UiKit.hex(UiKit.GOOD if done else Color.WHITE),
			"✔" if done else "○", q.objectives[i].describe(), pr.x, pr.y]
	t += "\n[b]Recompensa:[/b] [color=#%s]%s[/color]\n" % [UiKit.hex(UiKit.GOLD), q.rewards_text()]
	var who := quest_log.npc_name(q.turn_in_npc())
	match st:
		QuestLog.State.READY:
			t += "\n[color=#7fe0ff]Pronta! Fale com %s para entregar.[/color]" % who
		QuestLog.State.DONE:
			t += "\n[color=#888]Concluída.[/color]"
		_:
			t += "\n[color=#888]Entregar para: %s[/color]" % who
	_detail.text = t
