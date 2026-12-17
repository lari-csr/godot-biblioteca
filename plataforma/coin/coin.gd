extends Area2D
## Moeda: some ao encostar e emite "collected" com o valor.

signal collected(coin: Area2D, value: int)

@export var value := 1
@export var bob_height := 3.0 ## Quanto sobe e desce parada.

var _time := 0.0
var _taken := false

@onready var _visual: Node2D = $Visual


func _ready() -> void:
	add_to_group("coin")
	_time = position.x * 0.01 # cada moeda num ponto diferente da animação
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _taken:
		return
	_time += delta
	_visual.position.y = sin(_time * 4.0) * bob_height
	_visual.scale.x = absf(cos(_time * 2.5)) * 0.6 + 0.4 # "gira"


func _on_body_entered(_body: Node2D) -> void:
	if _taken:
		return
	_taken = true
	set_deferred("monitoring", false)
	collected.emit(self, value)
	var tw := create_tween().set_parallel()
	tw.tween_property(_visual, "position:y", -24.0, 0.25)
	tw.tween_property(_visual, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(queue_free)
