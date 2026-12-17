# Masmorra aleatória

**O que faz:** gera salas ligadas a partir de uma semente, com início, inimigos, tesouro, chave, porta trancada e chefe.

## Arquivos
- `dungeon_generator.gd`: `DungeonGenerator`, só dados (dá para testar sem cena).
- `dungeon.gd` + `dungeon.tscn`: monta as salas (tiles, portas, inimigos) quando a cena abre. Estende `level/level.gd`.

## Como gera
1. Começa numa sala e cresce: escolhe uma sala pronta e abre para um vizinho livre.
2. Isso forma uma árvore → **sempre há caminho** do início a todas as salas.
3. **Chefe:** a ponta mais longe do início. A porta antes dele precisa de chave.
4. **Chave:** outra ponta, alcançável sem passar pela porta trancada.
5. **Tesouro:** uma ponta que sobrou. O resto: inimigos (algumas escuras, com guardas).

## Portas
- Cada abertura tem uma porta do lado de dentro.
- Entrou em sala com inimigos → fecham. Morreu o último → abrem.
- A porta com chave não muda até usar a chave.

## Minimapa
No canto direito do HUD. Só mostra salas visitadas. Amarela = atual, verde = limpa. Letras: B chefe, K chave, T tesouro.

## Debug
**F2** gera outra com semente nova. A semente aparece no minimapa e numa mensagem.

## Para mudar
`seed_value` (0 = aleatória), `room_count`, `enemies_min`/`max`, `dark_chance`, `enemy_scenes`.

## Precisa de
Quase tudo do projeto (`level/`, `door/`, `chest/`, `enemy/`, `boss/`, `ally/`, `torch/`, `room/`, `tiles/`). Ação `new_dungeon`.
