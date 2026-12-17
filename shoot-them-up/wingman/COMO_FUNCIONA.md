# Wingman (ajudante)

**O que faz:** acompanha a nave e atira junto.

## Como funciona
1. Fica em `leader.position + offset`, chegando lá aos poucos (`lerp`), com um pequeno atraso.
2. No modo foco usa `focus_offset`: chega mais perto, na frente da nave.
3. Tem um `ShipGun` filho com arma própria (`weapons/helper_shot.tres`).
4. A nave liga `gun.firing` e `focused` dos ajudantes junto com os dela.

## Na demo
- O item **O** dá um ajudante (máximo 2, um de cada lado).
- Ao morrer, perde um.

## Precisa de
`weapons/`, `bullets/`. O líder e o ajudante devem ter o mesmo pai.
