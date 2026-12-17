class_name UndoHistory
extends RefCounted
## Desfazer e refazer por fotos do estado (snapshot). Antes de cada jogada,
## chame push(estado_atual). O estado precisa ser uma cópia (duplicate).

var max_size: int = 500
var _undo: Array = []
var _redo: Array = []


func push(state: Variant) -> void:
	_undo.append(state)
	if _undo.size() > max_size:
		_undo.pop_front()
	_redo.clear()


func can_undo() -> bool:
	return not _undo.is_empty()


func can_redo() -> bool:
	return not _redo.is_empty()


## Devolve o estado anterior; current vai para a pilha de refazer.
func undo(current: Variant) -> Variant:
	_redo.append(current)
	return _undo.pop_back()


func redo(current: Variant) -> Variant:
	_undo.append(current)
	return _redo.pop_back()


func clear() -> void:
	_undo.clear()
	_redo.clear()
