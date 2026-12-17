class_name NumberFormat
## Mostra Big como "1,5 mil", "2,3 mi", "4,1 bi" ou em notação científica ("4,10e9").
## Sempre arredonda para baixo: nunca mostra mais do que você tem.

enum Notation { NAMES, SCIENTIFIC }

## Escala curta em português. Depois do último nome, usa notação científica.
const NAMES: Array[String] = ["", "mil", "mi", "bi", "tri", "quatri", "quinti", "sexti",
	"septi", "octi", "noni", "deci", "undeci", "duodeci", "tredeci"]

static var notation: Notation = Notation.NAMES


## decimals: casas decimais para números menores que 100 (ex.: 1 para "0,5/s").
static func big(n: Big, decimals: int = 0) -> String:
	if n.m < 0.0:
		return "-" + big(n.neg(), decimals)
	if n.is_zero():
		return "0"
	if n.e < 3:
		return small(n.to_float(), decimals)
	var group := n.e / 3
	if notation == Notation.SCIENTIFIC or group >= NAMES.size():
		var mm := floorf(n.m * 100.0 + 1e-6) / 100.0
		return "%se%d" % [_comma("%.2f" % mm), n.e]
	var v := n.m * pow(10.0, n.e % 3)
	v = floorf(v * 10.0 + 1e-6) / 10.0
	return "%s %s" % [_comma("%.1f" % v), NAMES[group]]


static func small(v: float, decimals: int = 0) -> String:
	if decimals > 0 and v < 100.0:
		var p := pow(10.0, decimals)
		var f := floorf(v * p + 1e-6) / p
		if is_equal_approx(f, roundf(f)):
			return str(int(roundf(f)))
		return _comma(("%." + str(decimals) + "f") % f)
	return str(int(floorf(v + 1e-6)))


## Tempo legível: "45s", "3min 20s", "2h 13min", "4d 6h".
static func time(seconds: float) -> String:
	var s := int(seconds)
	if s < 60:
		return "%ds" % s
	if s < 3600:
		return "%dmin %ds" % [s / 60, s % 60]
	if s < 86400:
		return "%dh %dmin" % [s / 3600, (s % 3600) / 60]
	return "%dd %dh" % [s / 86400, (s % 86400) / 3600]


static func _comma(s: String) -> String:
	return s.replace(".", ",")
