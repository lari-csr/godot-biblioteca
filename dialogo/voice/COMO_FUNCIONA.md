# Voz (bipes)

**O que faz:** um bipe a cada letra, com o tom de cada personagem.

## Arquivos
- `voice.gd` (`Voice`).

## Como funciona
1. Ligue `character_typed` do `TypewriterLabel` em `on_character`.
2. Defina `voice.character` antes de cada fala.
3. O som é gerado por código (onda quadrada, triângulo ou seno).
4. O tom vem de `voice_pitch`, com uma variação aleatória pequena.
5. `voice_every`: um bipe a cada quantas letras. Espaços e pontuação não bipam.

## Precisa de
- `characters/`.
