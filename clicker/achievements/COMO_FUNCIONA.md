# achievements — conquistas e avisos

## O que faz
- Libera conquistas quando um valor chega na meta (cliques, pontos, combo...).
- Mostra um aviso descendo do topo.
- Cada conquista dá um bônus pequeno em tudo.

## Arquivos
- `achievement_data.gd` — Resource de conquista (tipo + meta).
- `achievement_tracker.gd` — nó que confere as conquistas.
- `toast.gd` — avisos na tela, um de cada vez (serve para qualquer aviso).

## Como funciona
1. A cada `interval` segundos o tracker olha cada conquista.
2. `progress()` dá 0 a 1. Chegou em 1: `economy.unlock_achievement()` e sinal `unlocked`.
3. O `Economy` guarda as liberadas (vão no save e dão o bônus).
4. A cena chama `toast.show_message(título, texto, cor)`.

## Para mudar
- Conquista nova: crie um `.tres` em `data/achievements/` e ponha na lista do `AchievementTracker`.
- Bônus por conquista: `achievement_bonus` no `config.tres`.

## Precisa de
- `economy/`.
