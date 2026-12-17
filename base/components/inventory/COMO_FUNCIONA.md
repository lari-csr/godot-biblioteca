# Inventário

**O que faz:** guarda itens com quantidade, mostra numa barra e tem itens para pegar no chão.

## Arquivos
- `item_data.gd`: dados de um item (`id`, nome, cor, ícone, máximo por pilha). Um `.tres` por item.
- `inventory.gd`: a lista de itens (`Inventory`).
- `inventory_bar.gd`: a barra que desenha os itens na tela.
- `item_pickup.gd` + `.tscn`: o item no chão.

## Como funciona
1. O jogador encosta no `ItemPickup` → emite `collected`.
2. Se o `inventory` do pickup estiver definido → `add_item()` adiciona sozinho.
3. O `Inventory` avisa com o sinal `changed`.
4. A `InventoryBar` ouve `changed` e redesenha.
5. Inventário cheio → o item fica no chão.

## Para usar
```gdscript
inventory.add_item(chave)            # devolve false se não couber
inventory.has_item(&"key")           # tem a chave?
inventory.remove_item(&"key")
$HUD/InventoryBar.inventory = inventory
```

## Salvar
- `to_save()`: lista de [caminho do .tres, quantidade].
- `from_save(lista)`: carrega de volta.

## Item novo
No FileSystem, clique com o botão direito > New Resource > `ItemData`. Preencha `id` e `color`.

## Precisa de
O jogador na camada de colisão 2 (a máscara do pickup é a 2).
