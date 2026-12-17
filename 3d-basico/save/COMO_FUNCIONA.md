# Save

**O que faz:** grava e lê o jogo num arquivo JSON em `user://save_3d.json`.

## Arquivo
- `save_game.gd`: autoload `SaveGame`. Não conhece a fase: recebe e devolve um `Dictionary`.

## Como funciona
1. `write(dados)`: `JSON.from_native` guarda `Vector3`, `Transform3D` etc. com o tipo.
2. `read()`: `JSON.to_native` devolve os tipos. Arquivo estragado → `{}`.
3. `continue_game()`: lê, guarda em `pending` e abre a cena do save.
4. A fase pega `take_pending()` no `_ready` e aplica.

## Quem guarda o quê
- Cada objeto tem `save_state() -> Dictionary` e `load_state(d)`:
  - jogador: posição, giro, vida, visão;
  - porta: aberta, trancada; alavanca: ligada; tocha: acesa;
  - inimigo: morto, posição, vida; dia e noite: hora.
- A fase procura todo nó com `save_state` (chave = caminho do nó).
- Caixas e bola: a fase guarda a posição de cada `RigidBody3D`.

## Para mudar
- `path`: outro arquivo (o teste usa outro para não apagar o seu).
- `has_save()`, `delete()`.

## Precisa de
- Autoload `SaveGame`. Só a fase e o menu chamam.
