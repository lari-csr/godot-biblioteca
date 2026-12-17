# Mola

**O que faz:** joga para cima quem pisa nela.

## Arquivos
- `spring.gd` + `.tscn`: uma `Area2D`.

## Como funciona
1. Alguém entra na área.
2. Tem o método `bounce`? E não está subindo? → chama `bounce(strength)`.
3. A mola achata e volta com efeito elástico.
4. Emite `bounced`.

## Por que "tem o método bounce"?
Funciona com qualquer personagem que tenha esse método, sem depender da classe Player.

## Para mudar
- `strength`: velocidade para cima.

## Precisa de
O jogador na camada 2.
