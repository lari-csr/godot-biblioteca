class_name RoutineStep
extends Resource
## Um passo da rotina: a partir de `hour`, o NPC vai para `position`.
## Se `entrance` não for zero, `position` fica num interior: o NPC anda até
## a entrada (lado de fora) e aparece lá dentro.

@export_range(0, 23) var hour: int = 8
@export var position: Vector2
@export var place: String = ""
## Porta do lado de fora (Vector2.ZERO = lugar ao ar livre).
@export var entrance: Vector2 = Vector2.ZERO
