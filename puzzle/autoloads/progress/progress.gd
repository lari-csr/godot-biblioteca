extends Node
## Progresso salvo: fases liberadas, estrelas e melhores marcas por puzzle.
## Arquivo: user://progress.cfg. A primeira fase de cada puzzle já vem liberada.

const PATH := "user://progress.cfg"

## Arquivo usado (o teste troca para não mexer no save de verdade).
var file_path: String = PATH

var _cfg := ConfigFile.new()


func _ready() -> void:
	_cfg.load(file_path)


func is_unlocked(puzzle_id: String, index: int) -> bool:
	return index == 0 or bool(_cfg.get_value(puzzle_id, "unlocked_%d" % index, false))


func stars(puzzle_id: String, index: int) -> int:
	return int(_cfg.get_value(puzzle_id, "stars_%d" % index, 0))


func best_moves(puzzle_id: String, index: int) -> int:
	return int(_cfg.get_value(puzzle_id, "moves_%d" % index, 0))


func total_stars(puzzle_id: String, count: int) -> int:
	var total := 0
	for i in count:
		total += stars(puzzle_id, i)
	return total


## Guarda o resultado (só melhora) e libera a próxima fase.
func complete(puzzle_id: String, index: int, new_stars: int, moves: int, time: float) -> void:
	if new_stars > stars(puzzle_id, index):
		_cfg.set_value(puzzle_id, "stars_%d" % index, new_stars)
	var best := best_moves(puzzle_id, index)
	if moves > 0 and (best == 0 or moves < best):
		_cfg.set_value(puzzle_id, "moves_%d" % index, moves)
	var best_time := float(_cfg.get_value(puzzle_id, "time_%d" % index, 0.0))
	if best_time == 0.0 or time < best_time:
		_cfg.set_value(puzzle_id, "time_%d" % index, time)
	unlock(puzzle_id, index + 1)


func unlock(puzzle_id: String, index: int) -> void:
	_cfg.set_value(puzzle_id, "unlocked_%d" % index, true)
	_cfg.save(file_path)


## Apaga todo o progresso.
func reset_all() -> void:
	_cfg = ConfigFile.new()
	_cfg.save(file_path)


## Troca o arquivo de save (usado pelo teste).
func use_file(path: String) -> void:
	file_path = path
	_cfg = ConfigFile.new()
	_cfg.load(file_path)
