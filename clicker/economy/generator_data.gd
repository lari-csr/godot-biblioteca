class_name GeneratorData
extends Resource
## Um gerador: custa pontos e produz pontos por segundo.
## Preço da unidade k (começando em 0): base_cost × cost_growth^k

@export var id: StringName
@export var display_name: String = "Gerador"
@export_multiline var description: String = ""
@export var color: Color = Color.WHITE
## Lados do ícone desenhado (3 = triângulo, 0 = círculo).
@export_range(0, 8) var icon_sides: int = 4

@export_group("Equilíbrio")
@export var base_cost: float = 10.0
## Quanto o preço cresce a cada unidade comprada (1,15 = +15%).
@export var cost_growth: float = 1.15
## Pontos por segundo de cada unidade (antes dos multiplicadores).
@export var base_production: float = 0.1


## Preço de comprar `amount` unidades tendo `owned`. Soma da progressão geométrica.
func cost(owned: int, amount: int) -> Big:
	if amount <= 0:
		return Big.zero()
	var first := Big.of(base_cost).mul(Big.pow10(owned * log(cost_growth) / log(10.0)))
	if is_equal_approx(cost_growth, 1.0):
		return first.mul_f(amount)
	# base × r^k × (r^n − 1) / (r − 1)
	var rn := Big.pow10(amount * log(cost_growth) / log(10.0))
	return first.mul(rn.sub(Big.of(1.0))).div_f(cost_growth - 1.0)


## Quantas unidades dá para comprar com `money` (fórmula inversa da soma).
func max_affordable(owned: int, money: Big) -> int:
	var first := cost(owned, 1)
	if money.lt(first):
		return 0
	var n: int
	if is_equal_approx(cost_growth, 1.0):
		n = int(money.div(first).floored().to_float())
	else:
		# n = log_r( money × (r − 1) / primeiro + 1 )
		var x := money.mul_f(cost_growth - 1.0).div(first).add(Big.of(1.0))
		n = floori(x.log10() / (log(cost_growth) / log(10.0)))
	n = clampi(n, 0, 1_000_000)
	# corrige erro de arredondamento
	while n > 0 and cost(owned, n).gt(money):
		n -= 1
	return n
