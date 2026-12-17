class_name Shop
## Regras de compra e venda. Reputação muda os preços.
## Comprar: preço × multiplicador da reputação.
## Vender: preço × sell_ratio × multiplicador de venda × (0,75 + 0,5 × qualidade do sorteio).


static func buy_price(item: ItemData, rep: Reputation = null) -> int:
	return ceili(item.price * (rep.buy_mult() if rep else 1.0))


static func sell_price(s: ItemStack, shop: ShopData, rep: Reputation = null) -> int:
	if s.item.type == ItemData.Type.QUEST or s.item.price <= 0:
		return 0
	var q := 0.75 + 0.5 * s.quality() if s.item.is_equipment() else 1.0
	return maxi(1, floori(s.item.price * shop.sell_ratio * (rep.sell_mult() if rep else 1.0) * q))


## Devolve "" se deu certo, ou o motivo do erro.
static func buy(item: ItemData, inv: Inventory, wallet: Wallet, rep: Reputation = null) -> String:
	var p := buy_price(item, rep)
	if not wallet.can_pay(p):
		return "Dinheiro insuficiente"
	if not inv.can_fit(item, 1):
		return "Inventário cheio"
	wallet.spend(p)
	inv.add_item(item, 1)
	return ""


## Vende n itens do espaço i. Devolve o dinheiro recebido (0 = não vendeu).
static func sell(inv: Inventory, i: int, n: int, shop: ShopData, wallet: Wallet, rep: Reputation = null) -> int:
	var s := inv.get_slot(i)
	if s == null:
		return 0
	var unit := sell_price(s, shop, rep)
	if unit <= 0:
		return 0
	n = mini(n, s.count)
	inv.take_at(i, n)
	wallet.add(unit * n)
	return unit * n
