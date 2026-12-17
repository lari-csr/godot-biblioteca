class_name Crafting
## Confere e executa receitas.


## Lista do que falta: [{item, have, need}] (só os que faltam).
static func missing(r: RecipeData, inv: Inventory) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ing in r.ingredients:
		var have := inv.count_item(ing.item)
		if have < ing.count:
			out.append({"item": ing.item, "have": have, "need": ing.count})
	return out


static func can_craft(r: RecipeData, inv: Inventory, wallet: Wallet) -> bool:
	return missing(r, inv).is_empty() and (wallet == null or wallet.can_pay(r.gold_cost))


## Gasta os ingredientes e põe o resultado. Devolve "" ou o motivo do erro.
static func craft(r: RecipeData, inv: Inventory, wallet: Wallet) -> String:
	if not missing(r, inv).is_empty():
		return "Faltam ingredientes"
	if wallet and not wallet.can_pay(r.gold_cost):
		return "Dinheiro insuficiente"
	for ing in r.ingredients:
		inv.remove_item(ing.item, ing.count)
	if not inv.can_fit(r.result, r.result_count):
		# devolve os ingredientes
		for ing in r.ingredients:
			inv.add_item(ing.item, ing.count)
		return "Inventário cheio"
	if wallet:
		wallet.spend(r.gold_cost)
	inv.add_item(r.result, r.result_count)
	return ""
