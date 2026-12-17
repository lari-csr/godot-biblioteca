# Fase de demonstração (level/)

**O que faz:** liga tudo. Os componentes não se conhecem; `demo_stage.gd` conecta os sinais.

## Arquivos
- `demo_stage.tscn` / `.gd`: a fase.
- `shmup_hud.gd`: HUD num `_draw` (faixas dos lados no vertical, cantos no horizontal; barra do chefe dividida em fases).
- `result_screen.gd`: pontos contando, raspões, vidas restantes, recorde.
- `hitbox_overlay.gd`: debug das colisões e dos caminhos.

## Ligações
- **Inimigo:** `killed` → explosão + tremor + pontos + item.
- **Nave:**
  - `grazed` → pontos + faísca;
  - `died` → explosão, multiplicador x1, limpa os tiros;
  - `bomb_used` → limpa os tiros (e continua limpando enquanto dura) + dano em todos.
- **Chefe:**
  - `phase_ended` → limpa os tiros (viram pontos) + bônus;
  - `part_destroyed` → explosão;
  - `defeated` → câmera lenta + tremor;
  - `finished` → resultado.
- **Som:** `ShipGun.fired` → `Sfx.play("shot")` (o som que não cansa: veja `sfx/`).

## Debug
F1 invencível, F2 pula para o chefe, F3 mostra colisões e caminhos.

## Precisa de
Todas as outras pastas e o autoload `Sfx`.
