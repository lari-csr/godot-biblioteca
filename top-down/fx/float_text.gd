class_name FloatText
extends Node2D
## Texto que sobe e some no mundo ("Parry!", "Furtivo!").
## FloatText.spawn(pai, posição, texto, cor).

var text: String = ""
var color: Color = Color.WHITE
var _t: float = 0.0
const LIFE := 0.8


static func spawn(parent: Node, at: Vector2, txt: String, col: Color = Color.WHITE) -> void:
	var f := FloatText.new()
	f.text = txt
	f.color = col
	f.position = at
	parent.add_child.call_deferred(f)


func _ready() -> void:
	z_index = 60
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m


func _process(delta: float) -> void:
	_t += delta
	if _t >= LIFE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var k := _t / LIFE
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var p := Vector2(-w / 2.0, -k * 12.0)
	var a := 1.0 - maxf(0.0, k - 0.6) / 0.4
	draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color(0, 0, 0, a))
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(color, a))
