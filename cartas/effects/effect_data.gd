class_name EffectData
extends Resource
## Um efeito de carta. Uma carta tem uma lista deles, rodados em ordem.
## Para criar um efeito novo: estenda esta classe e escreva apply() e describe().

enum Who { AUTO, TARGET, SELF }

## Em quem o efeito age. AUTO: o padrão do efeito (dano no alvo, escudo em si).
@export var who: Who = Who.AUTO
@export var amount: int = 1


## Faz o efeito. Devolve quanto tempo esperar (animação) antes do próximo.
func apply(_ctx: EffectContext) -> float:
	return 0.0


## Texto para a carta (usado quando a carta não tem descrição própria).
func describe() -> String:
	return ""


## Intenção do inimigo: {"icon": "attack"/"block"/"heal"/"buff", "value": n}.
func intent() -> Dictionary:
	return {}


## Padrão de who quando está em AUTO.
func default_who() -> Who:
	return Who.SELF


func on_target() -> bool:
	return (default_who() if who == Who.AUTO else who) == Who.TARGET


## Quem recebe o efeito, conforme who.
func receiver(ctx: EffectContext) -> Object:
	return ctx.target if on_target() else ctx.source
