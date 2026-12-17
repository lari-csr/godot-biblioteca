# Objetos escondidos

**O que faz:** cena com lista do que achar. Achou → risca.

## Arquivos
- `hidden_target.gd` (`HiddenTarget`): um objeto para achar. Lugares possíveis = `Marker2D` filhos.
- `hidden_list.gd` (`HiddenList`): a lista embaixo (nomes ou silhuetas).
- `hidden_object_game.gd` (`HiddenObjectGame`): nó raiz da cena. Cria lista, botões e tempo.

## Como funciona
1. No começo, cada objeto sorteia um dos seus `Marker2D` e um giro. Cada partida é diferente.
2. Clique em cima → acha: o objeto voa até a lista e o nome fica riscado.
3. Clique errado → um X. `wrong_limit` erros seguidos → penalidade: `penalty_time` sem clicar e `penalty_seconds` a mais no tempo.
4. Dica (H) → um objeto brilha. Depois espera `hint_cooldown` segundos.
5. Botão "Ver silhuetas" troca nomes por silhuetas (`show_silhouettes`).
6. Achou tudo → painel com o tempo.

## Para mudar
- Objeto novo: adicione um `HiddenTarget`, escolha um `ItemData` e ponha uns `Marker2D` filhos.
- `random_seed`: diferente de 0 → sempre o mesmo sorteio (bom para testar).

## Precisa de
- `inventory/` (`ItemData`, `ItemIcon`), `cursor/`.
- Input Map: `hint`, `debug_areas`, `back`.
