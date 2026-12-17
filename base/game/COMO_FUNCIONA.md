# Fase de demonstração (game/)

**O que faz:** uma fase curta que liga todos os componentes. Pegue a chave e chegue à porta.

## Arquivos
- `player/player.gd`: o jogador (andar, pular, levar dano).
- `level/level.gd`: a fase, que liga tudo.
- `level/hud.gd`: pontos, tempo, corações, inventário e mensagens.
- `objects/`: moeda, espinhos, plataforma e porta.
- `items/`: a chave e a gema (`ItemData`).

## Jogador
1. Andar → `move_toward` até `speed` (acelera e freia).
2. Pular → só funciona no chão, mas com duas ajudas:
   - **coyote time**: ainda pula logo depois de sair da borda;
   - **jump buffer**: um aperto um pouco antes de tocar o chão também vale.
3. Soltar o pulo cedo → pulo mais baixo.
4. `hurt()` → emite `hurt_taken` e pisca invencível por `invincible_time`.

## A fase (`level.gd`) liga tudo
- Moeda → soma pontos.
- Item → vai para o inventário (a gema também dá pontos).
- Checkpoint → muda o ponto de renascer e **salva sozinho**.
- Espinho ou queda (`kill_y`) → perde 1 vida e volta ao checkpoint. Sem vida → game over.
- Porta → só abre com a chave (`required_item`) → vitória e recorde.

## Save
- `_save_game()` guarda: posição, vidas, pontos, tempo, inventário e o que já foi pego.
- `_apply_save()` carrega e apaga do mapa as moedas e itens que já tinham sido pegos.

## Objetos
- `platform.gd`: mude `size` e a colisão acompanha.
- `hazard.gd`: mude `width` e os espinhos se redesenham.
- Os dois têm `@tool`: o resultado aparece direto no editor.

## Precisa de
- Ações `move_left`, `move_right`, `jump` e `pause`.
- Camadas: 1 = mundo, 2 = jogador.
