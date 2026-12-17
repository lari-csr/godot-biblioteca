# save — salvar e carregar

## O que faz
- Junta vários componentes num JSON e devolve ao carregar.

## Arquivos
- `save_game.gd` — `SaveGame`.

## Como funciona
1. `targets`: lista de nós com `to_dict()` e `from_dict()`.
2. A chave de cada um é o nome do nó (ou a metadata `save_key`).
3. Sinais `saving(data)` e `loading(data)` para dados extras (ex.: posição).
4. Itens são salvos pelo caminho do `.tres` + atributos sorteados.

## O que é salvo na demo
- Atributos, nível e pontos.
- Inventário, equipamento, moedas e baú.
- Habilidades e barra de atalhos.
- Missões, reputação, hora e posição.

## Precisa de
- Nada.
