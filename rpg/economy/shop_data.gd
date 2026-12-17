class_name ShopData
extends Resource
## Loja de um NPC: o que vende e quanto paga pelo que compra.

@export var display_name: String = "Loja"
@export var stock: Array[ItemData] = []
## Fração do preço paga ao comprar do jogador (0,4 = 40%).
@export var sell_ratio: float = 0.4
