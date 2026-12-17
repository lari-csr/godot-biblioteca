# Fase de teste e HUD

## `test_level.tscn`
- É gerada por `tools/build_level.gd`. Mude o gerador e rode de novo; não edite a cena à mão.
- 11 áreas, cada uma com título amarelo em `Label3D` (`BILLBOARD_FIXED_Y`).
- Geometria só com CSG (`use_collision`).
- O chão tem textura xadrez de 1 m feita em código (triplanar), para ver distância e movimento.
- A geometria fica dentro do `NavigationRegion3D`. O gerador assa a malha e ela fica salva na cena.
- Na fase, o `NavRebaker` refaz a malha com portas e caixas (veja `nav_rebake/`).
- `LinksPulo`: três `NavigationLink3D` ligam o chão da arena ao palco (o inimigo pula).

## `level.gd`
- Volta ao início se cair abaixo de `kill_height` ou morrer.
- Botão → `spawn_crate()`; armadilha → chuva de caixas; terremoto → `shake(1)`.
- T pula 3 horas.
- **Som:** `_connect_sounds()` liga os sinais (jogador, portas, alavanca, inimigos...) ao `Sfx`. Objetos no mundo usam `play_at`.
- **Navegação:** porta abriu/fechou → `nav_rebaker.request(duração)`.
- **Pausa e save:**
  - `save_game()`: junta `save_state()` de todo nó, corpos e caixas criadas → `SaveGame.write()`;
  - `load_game()`: abre a cena de novo pelo `SaveGame`; o `_ready` aplica com `_apply_save()` (sem som).

## `hud.gd`
- `CanvasLayer`: o 2D por cima do 3D.
- Mostra os controles, o estado, a vida, a mira no centro, a dica do Interactor e as mensagens.

## Precisa de
Todas as outras pastas e os autoloads `Sfx` e `SaveGame`.
