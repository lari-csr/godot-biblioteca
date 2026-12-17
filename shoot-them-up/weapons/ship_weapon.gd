class_name ShipWeapon
extends Resource
## Uma arma da nave, com 3 níveis de tiro (o índice das listas é o nível - 1).
## Tipos: tiros comuns (espalhado), míssil (tiros com `homing`) e laser.

enum Kind { BULLETS, LASER }

@export var name := "Espalhado"
## Letra mostrada no item e no HUD.
@export var letter := "S"
@export var color := Color(0.55, 0.85, 1.0)
@export var kind: Kind = Kind.BULLETS
## Segundos entre disparos (segurando o botão).
@export var interval := 0.08

@export_group("Tiros")
## Tiros por disparo em cada nível. Ex.: [1, 3, 5] = 1 tiro, 3 tiros, leque.
@export var shots_per_level: Array[int] = [1, 3, 5]
## Abertura do leque (graus) em cada nível. 0 = tiros paralelos.
@export var spread_per_level: Array[float] = [0.0, 0.0, 40.0]
## Distância entre tiros paralelos em cada nível.
@export var spacing_per_level: Array[float] = [0.0, 9.0, 0.0]
## No modo foco, o leque fecha (0,3 = 30% da abertura).
@export var focus_spread_scale := 0.3
@export var speed := 520.0
## Aceleração (míssil começa devagar e acelera).
@export var accel := 0.0
@export var damage := 1
@export var radius := 2.5
@export var shape: ShotPool.Shape = ShotPool.Shape.BOLT
## Curva até o alvo mais perto (graus/s). 0 = sem teleguiado.
@export var homing_deg := 0.0

@export_group("Laser")
## Largura do raio em cada nível.
@export var laser_width_per_level: Array[float] = [4.0, 7.0, 11.0]
## Dano por toque (a cada `interval`) em cada nível.
@export var laser_damage_per_level: Array[int] = [1, 2, 3]


static func pick(list: Array, level: int, fallback: Variant) -> Variant:
	if list.is_empty():
		return fallback
	return list[clampi(level - 1, 0, list.size() - 1)]
