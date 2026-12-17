# Personagens e retrato

**O que faz:** dados do personagem e o retrato com expressões.

## Arquivos
- `character_data.gd` (`CharacterData`): id, nome, cor do nome, voz, cores do retrato.
- `portrait.gd` (`Portrait`): desenha o rosto com formas (ou usa as imagens de `portraits`).

## Como funciona
1. `id` é o que o JSON usa em `"who"`.
2. `mood`: `normal`, `happy`, `sad`, `angry` (ou `feliz`, `triste`, `bravo`).
3. A expressão muda sobrancelhas, olhos e boca. Feliz tem bochechas; triste, lágrima; bravo, marca de raiva.
4. `bust = true`: desenha também o tronco (visual novel).
5. `Portrait.draw_face(...)` pode ser usado por outros nós (o mapa usa).

## Personagem novo
Duplique um `.tres` de `data/characters/` e mude no Inspector. Para usar imagens, preencha `portraits`.

## Precisa de
Nada.
