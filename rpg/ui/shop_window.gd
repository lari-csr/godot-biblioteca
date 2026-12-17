class_name ShopWindow
extends GameWindow
## Loja: comprar da lista, vender com clique direito (Shift = pilha toda) ou arrastando.

signal message(text: String, good: bool)

var inventory: Inventory
var wallet: Wallet
var reputation: Reputation
var equipment: Equipment
var shop: ShopData

var _list: VBoxContainer
var _grid: InventoryGrid
var _info: RichTextLabel


func _init() -> void:
	super("Loja", Vector2(900, 480))


func setup(p_inv: Inventory, p_wallet: Wallet, p_rep: Reputation, p_equip: Equipment) -> void:
	inventory = p_inv
	wallet = p_wallet
	reputation = p_rep
	equipment = p_equip
	_info = UiKit.rich("", 860)
	body.add_child(_info)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	body.add_child(row)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(440, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	var right := VBoxContainer.new()
	row.add_child(right)
	right.add_child(UiKit.label("Mochila (vender)", 17, UiKit.GOLD))
	_grid = InventoryGrid.new()
	_grid.columns = 6
	_grid.compare = equipment
	_grid.extra_hint = func(s: ItemStack) -> String:
		var p := Shop.sell_price(s, shop, reputation) if shop else 0
		return "Vende por %d cada (clique direito)" % p if p > 0 else "Não se vende"
	right.add_child(_grid)
	_grid.set_inventory(inventory)
	_grid.activated.connect(_sell)
	var zone := SellZone.new()
	zone.window = self
	right.add_child(zone)
	right.add_child(UiKit.label("Clique direito: vende 1 · Shift+clique direito: pilha toda", 12, UiKit.TEXT_DIM))
	wallet.changed.connect(func(_g: int) -> void: if visible: refresh())


func open_shop(p_shop: ShopData) -> void:
	shop = p_shop
	set_title(shop.display_name)
	open()


func refresh() -> void:
	_info.text = "Moedas: [color=#%s][b]%d[/b][/color]   ·   Reputação: %s (compra ×%s, venda ×%s)" % [
		UiKit.hex(UiKit.GOLD), wallet.gold, reputation.tier_name(),
		Stat._num(reputation.buy_mult()), Stat._num(reputation.sell_mult())]
	for c in _list.get_children():
		c.queue_free()
	for it in shop.stock:
		_list.add_child(_row(it))
	_grid.refresh()


func _row(it: ItemData) -> Control:
	var price := Shop.buy_price(it, reputation)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(36, 36)
	icon.draw.connect(func() -> void: ItemIcon.draw(icon, it, Rect2(2, 2, 32, 32)))
	h.add_child(icon)
	var name := UiKit.label(it.display_name, 15, it.rarity_color())
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sample := ItemStack.new()
	sample.item = it
	for k in it.stat_ranges:
		sample.stats[k] = it.stat_ranges[k].y
	h.add_child(name)
	var tip := func(_t: String) -> Control: return ItemTooltip.build(sample,
		equipment.get_item(it.slot) if it.is_equipment() else null, "Atributos sorteados na compra (mostrando o máximo)")
	var p := UiKit.label("%d" % price, 15, UiKit.GOLD if wallet.can_pay(price) else UiKit.BAD)
	p.custom_minimum_size.x = 50
	h.add_child(p)
	var b := UiKit.button("Comprar", func() -> void:
		var err := Shop.buy(it, inventory, wallet, reputation)
		message.emit("Comprou %s" % it.display_name if err == "" else err, err == "")
		refresh())
	b.disabled = not wallet.can_pay(price)
	h.add_child(b)
	var wrap := TooltipBox.new()
	wrap.tip = tip
	wrap.add_child(h)
	return wrap


func _sell(v: SlotView) -> void:
	sell_view(v, Input.is_key_pressed(KEY_SHIFT))


func sell_view(v: SlotView, all: bool) -> void:
	var s := v.stack()
	if s == null:
		return
	var name := s.item.display_name
	var got := Shop.sell(v.inventory, v.index, s.count if all else 1, shop, wallet, reputation)
	message.emit("Vendeu %s por %d" % [name, got] if got > 0 else "Esse item não se vende", got > 0)
	refresh()


## Área onde soltar itens para vender a pilha arrastada.
class SellZone:
	extends PanelContainer
	var window: ShopWindow

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 44)
		add_theme_stylebox_override("panel", UiKit.panel_style(Color(0.2, 0.15, 0.08, 0.8), UiKit.GOLD, 6, 8))
		var l := UiKit.label("Solte aqui para vender", 14, UiKit.GOLD)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(l)

	func _can_drop_data(_p: Vector2, data: Variant) -> bool:
		return data is Dictionary and data.has("from") and (data.from as SlotView).mode == SlotView.Mode.INVENTORY

	func _drop_data(_p: Vector2, data: Variant) -> void:
		var v: SlotView = data.from
		var s := v.stack()
		var got := Shop.sell(v.inventory, v.index, int(data.amount), window.shop, window.wallet, window.reputation)
		window.message.emit("Vendeu %s por %d" % [s.item.display_name, got] if got > 0 else "Esse item não se vende", got > 0)
		window.refresh()


## Caixa que mostra uma dica personalizada (ItemTooltip).
class TooltipBox:
	extends MarginContainer
	var tip: Callable

	func _ready() -> void:
		tooltip_text = " "
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _make_custom_tooltip(t: String) -> Object:
		return tip.call(t)
