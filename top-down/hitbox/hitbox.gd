class_name Hitbox
extends Area2D
## Área que causa dano. Quem detecta é a Hurtbox, que pede o acerto aqui.
## Coloque na camada do ataque (ex.: 5 "ataque_jogador") e deixe a máscara vazia.

## Avisa quando acertou uma Hurtbox (bom para hit stop e tremor).
signal hit_landed(hurtbox: Area2D)

@export var damage: int = 1
@export var knockback: float = 150.0
## De onde sai o empurrão. Vazio: a própria hitbox.
@export var origin: Node2D
## Só causa dano quando ativa (ataques ligam durante o golpe).
@export var active: bool = true
## Acerta cada alvo uma vez por golpe (chame start() a cada golpe).
@export var once_per_attack: bool = false
## Efeito de status que o golpe aplica (quem apanha decide usar).
@export var effect: StatusEffectData
## Quem atacou (para o parry atordoar). Vazio: usa origin.
@export var attacker: Node2D

var _already_hit: Array[int] = []


func _ready() -> void:
	monitoring = false


func start() -> void:
	_already_hit.clear()
	active = true


func stop() -> void:
	active = false


func can_hit(hurtbox: Area2D) -> bool:
	return active and not (once_per_attack and hurtbox.get_instance_id() in _already_hit)


func register_hit(hurtbox: Area2D) -> void:
	if once_per_attack:
		_already_hit.append(hurtbox.get_instance_id())
	hit_landed.emit(hurtbox)


func knockback_origin() -> Vector2:
	return origin.global_position if origin else global_position


## Quem causou o golpe (para parry e ataque pelas costas).
func source() -> Node2D:
	return attacker if attacker else origin
