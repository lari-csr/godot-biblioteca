# build — construir, melhorar, vender

## O que faz
- Prévia na grade: verde se pode, vermelho se não pode (com o motivo), e o alcance.
- Clique em uma torre: seleciona (mostra alcance e painel).
- Melhorar, vender, trocar o alvo.
- No labirinto: mostra a rota dos inimigos e como ela ficaria com a torre nova.

## Arquivos
- `builder.gd` — `Builder`: toda a construção.
- `wallet.gd` — `Wallet`: dinheiro.

## Como funciona
1. `start_placing(torre)` liga a prévia. O mouse escolhe a célula.
2. `reason(célula, torre)` diz por que não pode ("" = pode):
   - fora do mapa;
   - já tem torre;
   - tile não deixa;
   - labirinto: tem inimigo ali ou fecharia a passagem;
   - dinheiro.
3. Clique: `try_place()` paga, cria a `Tower` e ocupa a célula. Shift: continua construindo.
4. Botão direito ou `cancel()`: para de construir ou tira a seleção.
5. `upgrade_selected()` e `sell_selected()` mexem no dinheiro e recalculam o suporte.
6. Avisa tudo por sinais: `placed`, `upgraded`, `sold`, `selection_changed`, `failed(motivo)`.

## Para mudar
- Parte devolvida na venda: `sell_ratio`.
- Cores da prévia: `ok_color`, `bad_color`.

## Precisa de
- `map/` (`BuildGrid`, e `MazeRouter` no labirinto), `towers/`, `enemies/`.
- Deve ser filho do mesmo nó que o `TileMapLayer` (mesmas coordenadas).
