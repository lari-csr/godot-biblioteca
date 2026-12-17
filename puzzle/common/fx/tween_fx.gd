class_name TweenFx
extends RefCounted
## Animações curtas com Tween para as peças (deslizar, girar, tremer, pulsar).


## Desliza até a posição. Devolve o Tween (dá para esperar com await tw.finished).
static func slide(node: Node2D, to: Vector2, time: float = 0.12) -> Tween:
	var tw := node.create_tween()
	tw.tween_property(node, "position", to, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	return tw


## Gira até o ângulo (radianos).
static func spin(node: Node2D, to: float, time: float = 0.15) -> Tween:
	var tw := node.create_tween()
	tw.tween_property(node, "rotation", to, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return tw


## Treme de lado (jogada inválida). Volta para a posição de antes.
static func shake(node: CanvasItem, strength: float = 3.0, time: float = 0.25) -> Tween:
	var prop := "position"
	var base: Vector2 = node.get(prop)
	if node.has_meta("shake_base"):
		base = node.get_meta("shake_base")
	node.set_meta("shake_base", base)
	var tw := node.create_tween()
	var steps := 6
	for i in steps:
		var k := 1.0 - float(i) / steps
		var off := Vector2(strength * k * (1.0 if i % 2 == 0 else -1.0), 0)
		tw.tween_property(node, prop, base + off, time / steps)
	tw.tween_property(node, prop, base, time / steps)
	tw.tween_callback(func() -> void: node.remove_meta("shake_base"))
	return tw


## Cresce e volta (acerto, clique).
static func pop(node: CanvasItem, amount: float = 1.15, time: float = 0.15) -> Tween:
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2.ONE * amount, time * 0.4).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector2.ONE, time * 0.6).set_ease(Tween.EASE_IN)
	return tw
