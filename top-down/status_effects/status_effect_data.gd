class_name StatusEffectData
extends Resource
## Um efeito de status (veneno, queimadura, lentidão, congelamento).

@export var id: StringName = &""
@export var display_name: String = ""
@export var duration: float = 3.0
## Dano por tique (0 = sem dano).
@export var damage: int = 0
## Segundos entre um dano e outro.
@export var tick_interval: float = 1.0
## Multiplica a velocidade (1 = normal, 0 = parado).
@export_range(0.0, 1.0) var speed_mult: float = 1.0
## Não deixa agir (atacar, esquivar). Também para.
@export var freezes: bool = false
@export var color: Color = Color.WHITE
## Quanto o corpo fica da cor do efeito.
@export_range(0.0, 1.0) var tint: float = 0.5
## Depois de acabar, não pega de novo por este tempo (evita congelar para sempre no gelo).
@export var reapply_delay: float = 0.0
