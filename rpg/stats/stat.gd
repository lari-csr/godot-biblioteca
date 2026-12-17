class_name Stat
## Nomes dos atributos (use estas constantes em vez de digitar o texto).

const FORCA := &"forca"
const DEFESA := &"defesa"
const AGILIDADE := &"agilidade"
const VIDA := &"vida"
const MANA := &"mana"
## Chave especial de modificador: multiplica a velocidade (lentidão = 0,5).
const SPEED_MULT := &"speed_mult"

const ALL: Array[StringName] = [FORCA, DEFESA, AGILIDADE, VIDA, MANA]


static func label(s: StringName) -> String:
	match s:
		FORCA: return "Força"
		DEFESA: return "Defesa"
		AGILIDADE: return "Agilidade"
		VIDA: return "Vida máx."
		MANA: return "Mana máx."
		SPEED_MULT: return "Velocidade"
	return String(s)


## Texto curto de bônus: "+3 Força", "−2 Defesa".
static func bonus_text(s: StringName, v: float) -> String:
	if s == SPEED_MULT:
		return "Velocidade ×%s" % _num(v)
	return "%s%s %s" % ["+" if v >= 0 else "−", _num(absf(v)), label(s)]


static func _num(v: float) -> String:
	return str(int(v)) if is_equal_approx(v, roundf(v)) else ("%.1f" % v).replace(".", ",")
