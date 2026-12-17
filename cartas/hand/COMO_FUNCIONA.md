# Mão

**O que faz:** cartas em leque. Passar o mouse, arrastar, mirar e jogar com controle.

## Arquivos
- `hand.gd` (`Hand`): a mão. A origem é onde fica a carta do meio.
- `target_arrow.gd` (`TargetArrow`): a seta curva de mira.

## Como funciona
1. `add_card(dados, de_onde)` cria a carta, que vem voando e virando. Mão cheia → `null`.
2. `layout()` calcula o leque: espaço, giro e curva. Roda sempre que entra ou sai carta.
3. Mouse em cima → a carta sobe, aumenta e fica na frente. As vizinhas abrem espaço.
4. Clique e arraste:
   - Carta **sem alvo**: segue o mouse. Soltou numa área que aceita → `play_requested`.
   - Carta **com alvo**: ao subir acima de `aim_height`, para no meio e aparece a seta. Soltou num alvo → `play_requested`.
   - Soltou em lugar errado (ou clique direito) → volta para a mão.
5. Controle: ←/→ escolhe, A pega (a seta já aponta para o primeiro alvo), ←/→ troca o alvo, A joga, B cancela.
6. `can_play` (função) diz se pode jogar. Não pode → a carta treme e sai `play_refused`.

## Para mudar
- `max_cards`, `width`, `spacing`, `fan_angle`, `arc`, `hover_raise`, `hover_scale`, `aim_height`.

## Precisa de
- `card/`, `drop_zone/`.
- Input Map: `nav_left`, `nav_right`, `confirm`, `cancel`.
