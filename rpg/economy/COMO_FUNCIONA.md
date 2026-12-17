# economy — dinheiro, loja e crafting

## O que faz
- Carteira, compra e venda (com reputação) e receitas.

## Arquivos
- `wallet.gd` — nó `Wallet` (moedas).
- `shop_data.gd` — Resource da loja (estoque e quanto paga).
- `shop.gd` — regras de compra e venda.
- `recipe_data.gd` — Resource de receita.
- `crafting.gd` — confere o que falta e cria.

## Como funciona
1. Comprar: `preço × multiplicador da reputação`.
2. Vender: `preço × sell_ratio × multiplicador de venda`.
   - Equipamento vale mais se o sorteio foi bom: `× (0,75 + 0,5 × qualidade)`.
3. Itens de missão não se vendem.
4. `Crafting.missing()` lista o que falta.
5. `craft()` gasta os ingredientes e cria o item. Se não couber, devolve tudo.

## Para mudar
- `data/shops/marta.tres`, `data/recipes/*.tres`.

## Precisa de
- `items/`, `inventory/`. Reputação (opcional): `world/reputation.gd`.
