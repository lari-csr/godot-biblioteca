extends Node
## Autoload "ButtonFx": aumenta levemente qualquer botão quando o mouse passa por cima.
## Vale para todos os botões do jogo, sem configurar nada nas cenas (inclusive com o jogo pausado).
## O som do hover fica no autoload Audio.

@export var hover_scale := 1.06 ## Tamanho com o mouse em cima (1.0 = sem efeito).
@export var duration := 0.08 ## Duração da animação (segundos).


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	# CheckBox/CheckButton ocupam a linha toda nas opções; aumentar fica estranho.
	if not node is Button or node is CheckBox or node is CheckButton:
		return
	var b := node as Button
	b.mouse_entered.connect(_on_hover.bind(b, true))
	b.mouse_exited.connect(_on_hover.bind(b, false))
	# Se o painel some com o mouse em cima, o botão volta ao tamanho normal.
	b.visibility_changed.connect(_on_visibility_changed.bind(b))


func _on_hover(b: Button, hovered: bool) -> void:
	if hovered and b.disabled:
		return
	_animate(b, hover_scale if hovered else 1.0)


func _on_visibility_changed(b: Button) -> void:
	if not b.is_visible_in_tree():
		_kill_tween(b)
		b.scale = Vector2.ONE


func _animate(b: Button, target: float) -> void:
	_kill_tween(b)
	b.pivot_offset = b.size / 2.0 # cresce a partir do centro
	var tw := b.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS) # funciona no menu de pausa
	tw.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(b, "scale", Vector2.ONE * target, duration)
	b.set_meta(&"_button_fx_tween", tw)


func _kill_tween(b: Button) -> void:
	if not b.has_meta(&"_button_fx_tween"):
		return
	var old: Tween = b.get_meta(&"_button_fx_tween")
	if old and old.is_valid():
		old.kill()
