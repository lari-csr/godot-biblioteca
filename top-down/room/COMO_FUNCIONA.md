# Room (sala)

**O que faz:** marca o retângulo de uma sala.

## Arquivo
- `room.gd`: um `Node2D` no grupo `rooms`.

## Como funciona
- `rect()` devolve o retângulo da sala.
- Só guarda dados. **Quem usa é a fase:**
  - o jogador saiu do retângulo → troca de sala;
  - `dark` → escurece e acende a luz do jogador;
  - `title` → aparece na tela.
- No editor, uma borda amarela mostra o tamanho.

## Para mudar
- `size`, `title`, `dark`.

## Precisa de
Nada.
