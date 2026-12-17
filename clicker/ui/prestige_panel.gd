class_name PrestigePanel
extends VBoxContainer
## Recomeçar do zero em troca de pontos de prestígio (bônus permanente).

@export var economy: Economy

var _info: RichTextLabel
var _button: Button
var _confirm: ConfirmationDialog
var _t: float = 0.0


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	_info = RichTextLabel.new()
	_info.bbcode_enabled = true
	_info.fit_content = true
	_info.scroll_active = false
	add_child(_info)
	_button = Button.new()
	_button.custom_minimum_size = Vector2(0, 48)
	_button.focus_mode = Control.FOCUS_NONE
	_button.pressed.connect(func() -> void: _confirm.popup_centered())
	add_child(_button)
	_confirm = ConfirmationDialog.new()
	_confirm.title = "Recomeçar?"
	_confirm.ok_button_text = "Recomeçar"
	_confirm.cancel_button_text = "Cancelar"
	_confirm.confirmed.connect(func() -> void: economy.do_prestige())
	add_child(_confirm)
	refresh()


func _process(delta: float) -> void:
	_t += delta
	if _t >= 0.25 and is_visible_in_tree():
		_t = 0.0
		refresh()


func refresh() -> void:
	var c := economy.config
	var gain := economy.prestige_gain()
	var name := c.prestige_name
	var bonus_now := economy.prestige_points.mul_f(c.prestige_bonus * 100.0)
	var bonus_after := economy.prestige_points.add(gain).mul_f(c.prestige_bonus * 100.0)
	_info.text = ("[font_size=22][color=#c9a0ff]%s %s[/color][/font_size]\n" % [NumberFormat.big(economy.prestige_points), name]
		+ "Bônus permanente: [b]+%s%%[/b] em cliques e produção.\n\n" % NumberFormat.big(bonus_now)
		+ "Recomeçar zera [b]pontos, geradores e melhorias[/b].\n"
		+ "Ficam: %s, conquistas e estatísticas.\n\n" % name
		+ "Se recomeçar agora: [color=#c9a0ff][b]+%s %s[/b][/color] (bônus vai para +%s%%)\n" % [
			NumberFormat.big(gain), name, NumberFormat.big(bonus_after)]
		+ "[color=#8a8fa8]Próximo ponto ao ganhar %s no total (já ganhou %s).[/color]" % [
			NumberFormat.big(economy.next_prestige_at()), NumberFormat.big(economy.lifetime_earned)])
	_button.disabled = not economy.can_prestige()
	_button.text = "Recomeçar (+%s %s)" % [NumberFormat.big(gain), name] if economy.can_prestige() \
		else "Precisa de %s ganhos no total" % NumberFormat.big(Big.of(c.prestige_base))
	_confirm.dialog_text = "Você perde pontos, geradores e melhorias\ne ganha %s %s. Continuar?" % [NumberFormat.big(gain), name]
