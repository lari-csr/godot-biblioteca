# Arena de teste (level/)

**O que faz:** liga tudo: ondas, efeitos, itens, melhorias e HUD.

## Arquivos
- `level.gd`: as ligações.
- `hud.gd`: vida, moedas, armas, munição, onda, power-ups, debug e fim de jogo.

## O que `level.gd` liga
| Quando | O que acontece |
|---|---|
| Onda acabou | mostra "onda completa" → menu de melhorias → próxima contagem |
| Inimigo surgiu | liga os sinais dele |
| Inimigo levou tiro | número de dano + faíscas + hit stop |
| Inimigo morreu | partículas + hit stop + tremor + moedas (às vezes um power-up) |
| Kamikaze explodiu | anel + tremor forte |
| Tiro bateu na parede (`impact`) | faíscas |
| Jogador levou dano | hit stop forçado + tremor |
| Jogador morreu | tela de fim; Enter recomeça |

## Por que ligar na fase?
Os objetos só **avisam** (sinais). Assim, o inimigo funciona em outro jogo mesmo sem esses efeitos.

## Debug
F1 abre o painel. ←/→ escolhem a onda e Enter pula para ela.
