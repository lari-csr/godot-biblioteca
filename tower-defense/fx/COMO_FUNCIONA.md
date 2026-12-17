# fx — sensação de jogo

## O que faz
- Tremor de câmera, explosões e números de dano subindo.

## Arquivos
- `screen_shake.gd` — `ScreenShake`: `shake(0 a 1)` treme a `Camera2D`.
- `explosion.gd` — `Explosion.spawn(pai, posição, raio, cor)`.
- `damage_number.gd` — `DamageNumber.spawn(pai, posição, texto, cor)`.

## Como funciona
1. O tremor soma "trauma" e cai sozinho. O deslocamento é o trauma ao quadrado (fica mais natural).
2. A explosão é um círculo que cresce rápido e some, com faíscas.
3. O número sobe e some com um tween e se apaga sozinho.

## Para mudar
- Força do tremor: `max_offset` e `decay`.

## Precisa de
- Nada.
