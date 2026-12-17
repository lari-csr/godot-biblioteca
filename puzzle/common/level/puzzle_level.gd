class_name PuzzleLevel
extends Resource
## Uma fase. Pode vir de um .tres (Resource) ou de um arquivo de texto
## (veja LevelText). map é o desenho com letras; options guarda o resto.

@export var title: String = ""
## Desenho da fase, uma linha por linha da grade.
@export var map: PackedStringArray = PackedStringArray()
## Valores extras ("size": "4 4", "random": "7 7"...).
@export var options: Dictionary = {}
@export_multiline var hint_text: String = ""

@export_group("Estrelas")
## Movimentos para 3 e 2 estrelas (0 = usa o mínimo calculado pelo jogo, se houver).
@export var three_star_moves: int = 0
@export var two_star_moves: int = 0
## Tempo (s) para 3 e 2 estrelas (0 = não conta).
@export var three_star_time: float = 0.0
@export var two_star_time: float = 0.0


func opt_str(key: String, default: String = "") -> String:
	return str(options.get(key, default))


func opt_int(key: String, default: int = 0) -> int:
	return int(options[key]) if options.has(key) else default


func opt_float(key: String, default: float = 0.0) -> float:
	return float(options[key]) if options.has(key) else default


func opt_bool(key: String, default: bool = false) -> bool:
	if not options.has(key):
		return default
	return str(options[key]).to_lower() in ["1", "sim", "true", "yes"]


## "4 3" -> Vector2i(4, 3)
func opt_vec2i(key: String, default: Vector2i = Vector2i.ZERO) -> Vector2i:
	if not options.has(key):
		return default
	var parts := str(options[key]).split(" ", false)
	return Vector2i(int(parts[0]), int(parts[1] if parts.size() > 1 else parts[0]))


## Largura do desenho (linha mais comprida).
func map_width() -> int:
	var w := 0
	for line in map:
		w = maxi(w, line.length())
	return w


## Letra na célula (espaço fora do desenho).
func char_at(c: Vector2i) -> String:
	if c.y < 0 or c.y >= map.size() or c.x < 0 or c.x >= map[c.y].length():
		return " "
	return map[c.y][c.x]
