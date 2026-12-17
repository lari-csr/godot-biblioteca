# Moeda

**O que faz:** some ao ser tocada e avisa o valor.

## Arquivos
- `coin.gd` + `.tscn`: uma `Area2D` no grupo `coin`.

## Como funciona
1. Parada: sobe e desce, e "gira" (estica no eixo X).
2. O jogador encosta → emite `collected(moeda, valor)`.
3. Sobe, some com fade e se apaga.
4. **A fase** é quem soma as moedas (ouve o sinal).

## Para mudar
- `value`: quanto vale.
- `bob_height`: quanto sobe e desce.

## Precisa de
O jogador na camada 2.
