# debug — teclas de teste

## O que faz
- F1: tempo ×1 → ×10 → ×100.
- F2: dá pontos.
- F3: simula 1 hora fora (abre a tela offline).
- F4: faz aparecer um bônus.

## Arquivos
- `debug_keys.gd` — nó `DebugKeys`.

## Como funciona
1. Tempo: muda `Engine.time_scale` (acelera produção, bônus e animações).
2. Pontos: dá o maior entre `min_points`, 1 hora de produção e 9× os pontos atuais.
3. Offline: chama `save_system.give_offline()`.
4. Avisa pelo sinal `message`.

## Para mudar
- `speeds`, `offline_seconds`, `min_points` no Inspector.
- Para tirar do jogo final: apague o nó `DebugKeys`.

## Precisa de
- Ações `debug_speed`, `debug_points`, `debug_offline`, `debug_bonus`.
- `economy/`, `save/`, `events/`.
