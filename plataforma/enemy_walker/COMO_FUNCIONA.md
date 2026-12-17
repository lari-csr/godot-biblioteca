# Inimigo que anda

**O que faz:** anda de um lado para o outro e vira na parede ou na beirada. Pular em cima derrota.

## Arquivos
- `enemy_walker.gd` + `.tscn`: um `CharacterBody2D` com um RayCast (`LedgeCheck`) e uma área (`Hitbox`).

## Como funciona
1. Anda na direção `_dir` com gravidade.
2. Bateu na parede → vira.
3. O RayCast à frente não acha chão → beirada → vira.
4. Alguém entra na `Hitbox`:
   - está caindo e com os pés acima do inimigo → **pisão**: o inimigo morre e o jogador ganha `bounce()`;
   - senão → chama `die()` em quem encostou.
5. Ao morrer: achata, some e emite `defeated`.

## Para mudar
- `speed`: velocidade.
- `turn_at_ledges = false`: só vira na parede (cai das beiradas).
- `stomp_bounce`: altura do pulo do jogador ao pisar.

## Precisa de
Camada 4. Máscara 1 + 3. O jogador na camada 2.
