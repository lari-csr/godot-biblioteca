class_name EffectContext
extends RefCounted
## Quem jogou, em quem e o jogo (para comprar carta, ganhar energia...).
## source e target precisam ter: take_damage(n), heal(n), add_block(n).
## game precisa ter: draw_cards(n), gain_energy(n).

var source: Object
var target: Object
var game: Object


func _init(p_source: Object = null, p_target: Object = null, p_game: Object = null) -> void:
	source = p_source
	target = p_target
	game = p_game
