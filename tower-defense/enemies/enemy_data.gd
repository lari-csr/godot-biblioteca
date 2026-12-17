class_name EnemyData
extends Resource
## Um tipo de inimigo. Os valores da onda (multiplicador de vida) entram ao criar.

enum DamageType { PHYSICAL, EXPLOSIVE, ICE, ENERGY, FIRE }
enum Shape { CIRCLE, TRIANGLE, SQUARE, DIAMOND, BLOB, CROWN }

const TYPE_NAMES: Array[String] = ["físico", "explosivo", "gelo", "energia", "fogo"]
const TYPE_COLORS: Array[Color] = [Color(1, 1, 1), Color(1, 0.65, 0.25), Color(0.55, 0.85, 1),
	Color(1, 0.4, 0.9), Color(1, 0.5, 0.15)]

@export var id: String = ""
@export var display_name: String = ""
@export var max_hp: float = 40.0
## Pixels por segundo.
@export var speed: float = 60.0
## Dinheiro ao derrotar.
@export var reward: int = 5
## Vidas que tira ao chegar na base.
@export var lives_cost: int = 1

@export_group("Defesa")
## Tipo de dano que resiste (só se resist > 0).
@export var resist_type: DamageType = DamageType.PHYSICAL
## 0 = normal, 0.75 = leva só 25% desse tipo.
@export_range(0.0, 1.0) var resist: float = 0.0
## Reduz a força da lentidão (0 = normal, 1 = imune).
@export_range(0.0, 1.0) var slow_resist: float = 0.0

@export_group("Especial")
## Voa: ignora o caminho e vai reto até a base. Algumas torres não acertam.
@export var flying: bool = false
## Ao morrer, vira estes inimigos.
@export var split_into: EnemyData
@export var split_count: int = 0

@export_group("Visual")
@export var color: Color = Color(0.4, 0.85, 0.4)
@export var shape: Shape = Shape.CIRCLE
## Raio em pixels.
@export var size: float = 12.0


## Multiplicador de dano para um tipo.
func damage_mult(type: DamageType) -> float:
	return 1.0 - resist if resist > 0.0 and type == resist_type else 1.0


## Texto curto para a prévia de onda e dicas.
func traits_text() -> String:
	var t: Array[String] = []
	if flying:
		t.append("voa")
	if resist > 0.0:
		t.append("resiste a %s" % TYPE_NAMES[resist_type])
	if split_into and split_count > 0:
		t.append("divide em %d" % split_count)
	if slow_resist > 0.0:
		t.append("pouco lento")
	return ", ".join(t)


## Desenha o corpo do inimigo (usado no mapa e nos ícones da interface).
static func draw_body(ci: CanvasItem, data: EnemyData, at: Vector2, r: float, tint: Color = Color.WHITE) -> void:
	var c := data.color * tint
	var dark := c.darkened(0.4)
	match data.shape:
		Shape.CIRCLE:
			ci.draw_circle(at, r, c)
			ci.draw_arc(at, r, 0, TAU, 24, dark, 2.0)
		Shape.TRIANGLE:
			var p := PackedVector2Array([at + Vector2(r * 1.2, 0), at + Vector2(-r * 0.8, -r), at + Vector2(-r * 0.8, r)])
			ci.draw_colored_polygon(p, c)
			p.append(p[0])
			ci.draw_polyline(p, dark, 2.0)
		Shape.SQUARE:
			ci.draw_rect(Rect2(at - Vector2(r, r), Vector2(r, r) * 2), c)
			ci.draw_rect(Rect2(at - Vector2(r, r), Vector2(r, r) * 2), dark, false, 3.0)
		Shape.DIAMOND:
			# asas
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r * 0.4), at + Vector2(-r * 0.6, -r * 1.5), at + Vector2(-r * 0.2, 0)]), c.lightened(0.4))
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, r * 0.4), at + Vector2(-r * 0.6, r * 1.5), at + Vector2(-r * 0.2, 0)]), c.lightened(0.4))
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(r, 0), at + Vector2(0, -r * 0.6), at + Vector2(-r, 0), at + Vector2(0, r * 0.6)]), c)
		Shape.BLOB:
			ci.draw_circle(at, r, c)
			ci.draw_circle(at + Vector2(-r * 0.35, -r * 0.3), r * 0.45, c.lightened(0.25))
			ci.draw_circle(at + Vector2(r * 0.3, r * 0.35), r * 0.35, c.lightened(0.15))
			ci.draw_arc(at, r, 0, TAU, 24, dark, 2.0)
		Shape.CROWN:
			ci.draw_circle(at, r, c)
			ci.draw_arc(at, r, 0, TAU, 32, dark, 3.0)
			var top := at + Vector2(0, -r * 0.2)
			ci.draw_colored_polygon(PackedVector2Array([top + Vector2(-r * 0.6, 0), top + Vector2(-r * 0.6, -r * 0.6),
				top + Vector2(-r * 0.3, -r * 0.3), top + Vector2(0, -r * 0.7), top + Vector2(r * 0.3, -r * 0.3),
				top + Vector2(r * 0.6, -r * 0.6), top + Vector2(r * 0.6, 0)]), Color(1, 0.85, 0.3))
