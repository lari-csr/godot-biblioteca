# inventory — inventário e equipamento

## O que faz
- `Inventory`: grade de espaços. Junta pilhas, divide, troca e conta itens.
- `Equipment`: cabeça, corpo, arma e acessório. Soma os atributos no personagem.

## Arquivos
- `inventory.gd` — nó `Inventory` (mochila e baú usam o mesmo).
- `equipment.gd` — nó `Equipment`.

## Como funciona
1. `add_item()` junta primeiro nas pilhas iguais, depois usa espaços vazios. Devolve a sobra.
2. `Inventory.transfer(origem, i, destino, j, quantidade)`:
   - vazio → move ou divide;
   - igual → junta;
   - diferente → troca.
3. `Equipment.equip()` devolve o que estava no lugar.
4. A soma dos atributos vai para o `CharacterStats` como fonte `equip`.

## Para mudar
- `size` no Inspector.

## Precisa de
- `items/`, `stats/`.
