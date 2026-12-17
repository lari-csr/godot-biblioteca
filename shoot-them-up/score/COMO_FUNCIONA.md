# ScoreBoard (pontos, multiplicador e recorde)

**O que faz:** soma pontos com multiplicador, conta raspões e salva o recorde.

## Multiplicador
- Começa em x1.
- Sobe `kill_gain` por inimigo e `graze_gain` por raspão, até `max_multiplier`.
- `reset_multiplier()` ao morrer.

## Funções
- `add(pontos)`: com multiplicador. `add(pontos, false)`: sem (bônus).
- `add_kill(pontos)`, `add_graze()`: também sobem o multiplicador.
- Todas devolvem quanto ganhou (para o texto na tela).

## Recorde
- `load_record()` no `_ready`. `save_record()` na tela de resultado.
- Arquivo: `save_path` (`user://shmup_record.cfg`, ConfigFile).
- `new_record` avisa a primeira vez que passa do recorde.

## Precisa de
Nada.
