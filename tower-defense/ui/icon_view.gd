class_name IconView
extends Control
## Desenha um inimigo ou uma torre (ícones da interface).

var enemy: EnemyData
var tower: TowerData


static func of_enemy(d: EnemyData, s: float = 28.0) -> IconView:
	var v := IconView.new()
	v.enemy = d
	v.custom_minimum_size = Vector2(s, s)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


static func of_tower(d: TowerData, s: float = 40.0) -> IconView:
	var v := IconView.new()
	v.tower = d
	v.custom_minimum_size = Vector2(s, s)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


func _draw() -> void:
	var c := size / 2.0
	var half := minf(size.x, size.y) / 2.0
	if enemy:
		# cabe o maior inimigo no quadrado
		EnemyData.draw_body(self, enemy, c, half * clampf(enemy.size / 16.0, 0.55, 0.8))
	elif tower:
		TowerData.draw_icon(self, tower, c, half - 2.0, 1.0 if not has_meta("dim") else 0.4)
