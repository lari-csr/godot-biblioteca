class_name Big
extends RefCounted
## Número grande: mantissa (1 a 10) × 10^expoente. Não estoura como int ou float.
## Imutável: toda conta devolve um Big novo. Ex.: Big.of(15).mul_f(2).add(Big.of(1))

## Diferença de expoente a partir da qual o número menor é ignorado na soma.
const PRECISION := 17

var m: float = 0.0
var e: int = 0


func _init(mantissa: float = 0.0, exponent: int = 0) -> void:
	m = mantissa
	e = exponent
	_normalize()


static func of(v: float) -> Big:
	return Big.new(v, 0)


static func zero() -> Big:
	return Big.new()


## 10 elevado a x (x pode ser enorme, ex. 500).
static func pow10(x: float) -> Big:
	var ex := floori(x)
	return Big.new(pow(10.0, x - ex), ex)


## Lê o formato salvo por to_save() ("m|e"). Aceita número comum também.
static func parse(s: String) -> Big:
	if s.contains("|"):
		var p := s.split("|")
		return Big.new(p[0].to_float(), p[1].to_int())
	return Big.of(s.to_float())


static func max_of(a: Big, b: Big) -> Big:
	return a if a.gte(b) else b


static func min_of(a: Big, b: Big) -> Big:
	return a if a.lte(b) else b


func _normalize() -> void:
	if m == 0.0 or is_nan(m) or is_inf(m):
		m = 0.0
		e = 0
		return
	var shift := floori(log(absf(m)) / log(10.0))
	if shift != 0:
		m /= pow(10.0, shift)
		e += shift
	# corrige erro de arredondamento do log
	if absf(m) >= 10.0:
		m /= 10.0
		e += 1
	elif absf(m) < 1.0:
		m *= 10.0
		e -= 1


# --- contas ---

func add(o: Big) -> Big:
	if o.m == 0.0:
		return self
	if m == 0.0:
		return o
	var d := e - o.e
	if d > PRECISION:
		return self
	if d < -PRECISION:
		return o
	if d >= 0:
		return Big.new(m + o.m / pow(10.0, d), e)
	return Big.new(m / pow(10.0, -d) + o.m, o.e)


func sub(o: Big) -> Big:
	return add(o.neg())


func neg() -> Big:
	return Big.new(-m, e)


func mul(o: Big) -> Big:
	return Big.new(m * o.m, e + o.e)


func mul_f(f: float) -> Big:
	return Big.new(m * f, e)


func div(o: Big) -> Big:
	if o.m == 0.0:
		return Big.zero()
	return Big.new(m / o.m, e - o.e)


func div_f(f: float) -> Big:
	if f == 0.0:
		return Big.zero()
	return Big.new(m / f, e)


## Potência com expoente comum (ex.: raiz quadrada = pow_f(0.5)). Só para positivos.
func pow_f(f: float) -> Big:
	if m <= 0.0:
		return Big.zero()
	return Big.pow10(log10() * f)


## Arredonda para baixo (acima de 10^16 já é inteiro).
func floored() -> Big:
	if e >= 16:
		return self
	return Big.of(floorf(to_float() + 1e-9))


# --- comparação ---

func cmp(o: Big) -> int:
	var sa := signf(m)
	var sb := signf(o.m)
	if sa != sb:
		return 1 if sa > sb else -1
	if sa == 0.0:
		return 0
	if e != o.e:
		return (1 if e > o.e else -1) * int(sa)
	if is_equal_approx(m, o.m):
		return 0
	return 1 if m > o.m else -1


func gte(o: Big) -> bool:
	return cmp(o) >= 0


func gt(o: Big) -> bool:
	return cmp(o) > 0


func lte(o: Big) -> bool:
	return cmp(o) <= 0


func lt(o: Big) -> bool:
	return cmp(o) < 0


func is_zero() -> bool:
	return m == 0.0


# --- conversão ---

## log10 do número (-INF se for zero ou negativo).
func log10() -> float:
	if m <= 0.0:
		return -INF
	return e + log(m) / log(10.0)


## Valor como float comum (INF se for grande demais).
func to_float() -> float:
	if m == 0.0:
		return 0.0
	if e > 307:
		return INF * signf(m)
	if e < -307:
		return 0.0
	return m * pow(10.0, e)


func to_save() -> String:
	return "%.15f|%d" % [m, e]


func _to_string() -> String:
	return "%se%d" % [m, e]
