class_name TowerData
extends Resource
## Um tipo de torre e como ela melhora por nível.

enum Kind { BULLET, CANNON, FROST, LASER, SUPPORT }

@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var kind: Kind = Kind.BULLET
@export var cost: int = 50
## Custo para ir ao nível 2, 3... (o tamanho define o nível máximo).
@export var upgrade_costs: Array[int] = [40, 80]

@export_group("Ataque")
## Dano por tiro (no laser: dano por segundo).
@export var damage: float = 8.0
## Tiros por segundo.
@export var fire_rate: float = 2.0
@export var attack_range: float = 130.0
@export var damage_type: EnemyData.DamageType = EnemyData.DamageType.PHYSICAL
@export var hits_air: bool = true
@export var projectile_speed: float = 600.0
## Dano em área (0 = só o alvo).
@export var splash_radius: float = 0.0
## Graus por segundo que a cabeça gira.
@export var turn_speed: float = 540.0

@export_group("Efeitos")
## 0.4 = deixa 40% mais lento.
@export_range(0.0, 0.9) var slow_amount: float = 0.0
@export var slow_time: float = 0.0
@export var burn_dps: float = 0.0
@export var burn_time: float = 0.0

@export_group("Suporte")
## Bônus para torres vizinhas no alcance (0.25 = +25%).
@export var support_damage: float = 0.0
@export var support_rate: float = 0.0

@export_group("Por nível")
## Multiplica o dano a cada nível acima do 1.
@export var damage_per_level: float = 1.45
@export var range_per_level: float = 12.0
@export var rate_per_level: float = 1.1
## Bônus do suporte somado a cada nível.
@export var support_per_level: float = 0.1

@export_group("Visual")
@export var color: Color = Color(0.4, 0.7, 1.0)


func max_level() -> int:
	return upgrade_costs.size() + 1


func damage_at(level: int) -> float:
	return damage * pow(damage_per_level, level - 1)


func rate_at(level: int) -> float:
	return fire_rate * pow(rate_per_level, level - 1)


func range_at(level: int) -> float:
	return attack_range + range_per_level * (level - 1)


func support_damage_at(level: int) -> float:
	return support_damage + support_per_level * (level - 1) if support_damage > 0.0 else 0.0


func support_rate_at(level: int) -> float:
	return support_rate + support_per_level * 0.5 * (level - 1) if support_rate > 0.0 else 0.0


## Custo para sair do nível atual (-1 se já está no máximo).
func upgrade_cost(level: int) -> int:
	return upgrade_costs[level - 1] if level - 1 < upgrade_costs.size() else -1


## Total gasto até o nível (para calcular a venda).
func total_spent(level: int) -> int:
	var t := cost
	for i in level - 1:
		t += upgrade_costs[i]
	return t


## Desenha o ícone da torre (menu de construir e prévia).
static func draw_icon(ci: CanvasItem, data: TowerData, at: Vector2, half: float, alpha: float = 1.0) -> void:
	var base := Color(0.22, 0.24, 0.3, alpha)
	ci.draw_rect(Rect2(at - Vector2(half, half), Vector2(half, half) * 2), base)
	ci.draw_rect(Rect2(at - Vector2(half, half), Vector2(half, half) * 2), Color(0.12, 0.13, 0.17, alpha), false, 2.0)
	var c := data.color
	c.a = alpha
	Tower.draw_head(ci, data.kind, at, 0.0, half / 20.0, c)
