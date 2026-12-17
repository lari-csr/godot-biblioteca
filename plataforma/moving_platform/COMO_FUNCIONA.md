# Plataforma móvel

**O que faz:** vai e volta entre dois pontos, levando quem está em cima.

## Arquivos
- `moving_platform.gd` + `.tscn`: um `AnimatableBody2D`.

## Como funciona
1. No começo, cria um Tween em loop: vai até `posição + travel`, espera `pause`, volta e espera de novo.
2. Por ser `AnimatableBody2D`, quem está em cima anda junto sozinho.
3. Com `one_way` → vira plataforma vazada (camada 3): dá para subir por baixo e descer apertando para baixo.
4. No editor, uma linha tracejada mostra o caminho.

## Para mudar
- `size`: tamanho.
- `travel`: para onde vai (ex.: `(0, -200)` sobe).
- `duration`: segundos de um ponto ao outro.
- `pause`: espera em cada ponta.

## Precisa de
Nada. A origem é o canto superior esquerdo.
