class_name BossPart
extends Node2D
## Parte do chefe que pode ser destruída sozinha (asa, canhão...).
## Tem vida e padrões próprios; destruída, para de atirar e dá pontos.
## Também é alvo dos tiros do jogador (grupo "shmup_enemy").

signal destroyed(part: BossPart)
signal damaged(part: BossPart, point: Vector2)

@export var hp := 60
@export var hit_radius := 10.0
@export var score := 3000
@export var emitter: PatternEmitter
@export var flash: FlashOnHit
## Desenho que escurece quando a parte quebra.
@export var visual: CanvasItem

var active := false:
	set(v):
		active = v
		if emitter:
			emitter.active = v and not broken
var broken := false


func can_be_hit() -> bool:
	return active and not broken


func take_hit(damage: int, point: Vector2) -> void:
	if not can_be_hit():
		return
	hp -= damage
	if flash:
		flash.flash()
	damaged.emit(self, point)
	if hp <= 0:
		broken = true
		emitter.active = false
		if visual:
			visual.modulate = Color(0.35, 0.3, 0.35)
		destroyed.emit(self)
