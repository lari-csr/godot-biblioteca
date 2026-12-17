class_name PuzzleBase
extends Node2D
## Base de todos os minijogos. A tela em volta (PuzzleShell) chama start(),
## undo(), redo(), restart() e show_hint(), e escuta os sinais.
##
## Para criar um puzzle: estenda, preencha _setup() e, se tiver desfazer,
## get_state()/set_state(). Antes de cada jogada chame record(); depois,
## add_move(). Quando terminar, win() (ou fail()).

signal moves_changed(moves: int)
signal solved
signal failed(reason: String)
## Pede um som: "move", "rotate", "flip", "correct", "wrong", "win", "select" ou "tone".
signal sound_requested(id: StringName, value: float)
## Texto extra para o HUD (rodada, pontos...).
signal status_changed(text: String)

var level: PuzzleLevel
## Onde o tabuleiro deve caber (coordenadas locais).
var area: Rect2
var moves: int = 0
var finished: bool = false
## true durante animações: não aceita jogada.
var busy: bool = false
var history := UndoHistory.new()

var _initial: Variant = null


func start(new_level: PuzzleLevel, new_area: Rect2) -> void:
	level = new_level
	area = new_area
	finished = false
	busy = false
	moves = 0
	history.clear()
	for child in get_children():
		child.queue_free()
	_setup()
	var s: Variant = get_state()
	_initial = s
	moves_changed.emit(moves)


# --- Para os puzzles sobrescreverem ---

func _setup() -> void:
	pass


## Cópia do estado (para desfazer). null = sem desfazer.
func get_state() -> Variant:
	return null


func set_state(_state: Variant) -> void:
	pass


func supports_undo() -> bool:
	return _initial != null


func show_hint() -> void:
	pass


## Menor número de movimentos, se o puzzle souber calcular (0 = não sabe).
func par_moves() -> int:
	return 0


## Estrelas de 1 a 3. Padrão: movimentos e tempo da fase (ou o mínimo calculado).
func score_stars(time: float) -> int:
	var m3 := level.three_star_moves
	var m2 := level.two_star_moves
	if m3 <= 0 and par_moves() > 0:
		m3 = par_moves()
		m2 = ceili(par_moves() * 1.5) + 1
	if m3 <= 0 and level.three_star_time <= 0.0:
		return 3
	var ok3 := (m3 <= 0 or moves <= m3) and (level.three_star_time <= 0.0 or time <= level.three_star_time)
	var ok2 := (m2 <= 0 or moves <= m2) and (level.two_star_time <= 0.0 or time <= level.two_star_time)
	return 3 if ok3 else (2 if ok2 else 1)


## Texto da meta de 3 estrelas para o HUD.
func goal_text() -> String:
	var m3 := level.three_star_moves if level.three_star_moves > 0 else par_moves()
	var parts := PackedStringArray()
	if m3 > 0:
		parts.append("%d mov." % m3)
	if level.three_star_time > 0.0:
		parts.append("%ds" % int(level.three_star_time))
	return "3★: " + " / ".join(parts) if not parts.is_empty() else ""


# --- Ajudantes ---

## Guarda o estado antes de uma jogada (para desfazer).
func record() -> void:
	var s: Variant = get_state()
	if s != null:
		history.push({"state": s, "moves": moves})


func add_move(n: int = 1) -> void:
	moves += n
	moves_changed.emit(moves)


func sound(id: StringName, value: float = 0.0) -> void:
	sound_requested.emit(id, value)


func win() -> void:
	if finished:
		return
	finished = true
	solved.emit()


func fail(reason: String) -> void:
	if finished:
		return
	finished = true
	failed.emit(reason)


func undo() -> bool:
	if busy or finished or not history.can_undo():
		return false
	var snap: Dictionary = history.undo({"state": get_state(), "moves": moves})
	_apply(snap)
	return true


func redo() -> bool:
	if busy or finished or not history.can_redo():
		return false
	var snap: Dictionary = history.redo({"state": get_state(), "moves": moves})
	_apply(snap)
	return true


func _apply(snap: Dictionary) -> void:
	set_state(snap.state)
	moves = snap.moves
	moves_changed.emit(moves)


## Volta ao começo da fase (mesmo embaralhamento). Sem estado: começa de novo.
func restart() -> void:
	if _initial == null:
		start(level, area)
		return
	finished = false
	busy = false
	history.clear()
	moves = 0
	set_state(_initial)
	moves_changed.emit(moves)
