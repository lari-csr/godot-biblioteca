# world — relógio, rotinas, reputação, NPCs e interação

## O que faz
- Relógio do jogo e rotina dos NPCs por hora.
- Reputação que muda preços e falas.
- NPCs, baú e interação ("[E] Falar").
- Portas que levam o jogador a outro ponto (interiores).

## Arquivos
- `game_clock.gd` — `GameClock` (1 s real = 2 min, ajustável).
- `routine_step.gd`, `npc_routine.gd` — a partir da hora X, vai para o lugar Y.
- `reputation.gd` — `Reputation` (−100 a 100, 4 níveis).
- `npc_data.gd`, `npc.gd` — NPC: aparência, falas por reputação, loja ou receitas.
- `person_drawer.gd` — desenha uma pessoa.
- `chest.gd` — baú com `Inventory` próprio.
- `interactable.gd`, `interactor.gd` — interação.
- `door.gd` — `Door`: área que avisa `used(door, corpo)` quando o jogador pisa nela.

## Como funciona
1. A cada hora nova, `NpcRoutine` pega o passo de maior hora ≤ agora e anda até lá.
2. `Reputation.tier()` define o nível. Ele escolhe as falas e os multiplicadores de preço.
3. O `Interactor` (no jogador) acha o `Interactable` mais perto.
4. Ao apertar E, chama `interact()`.
5. `Door` só avisa. Quem a usa (ex.: `main.gd`) faz o fade e teleporta para `destination`.
6. Passo de rotina com `entrance`: o NPC anda até essa porta e aparece em `position` (dentro).

## Para mudar
- Rotinas e falas: `data/npcs/*.tres`.
- Faixas e preços da reputação: Inspector.

## Precisa de
- Camada 4 (interação). Ação `interact`.
- NPC: `quests/` (marcador).
