# Caixas (estilo Sokoban)

**O que faz:** você empurra as caixas até os alvos. Não dá para puxar.

## Arquivos
- `sokoban.gd`: regras, desenho e solucionador da dica.
- `levels.txt`: as fases.

## Letras das fases
| Letra | O que é |
|---|---|
| `#` | parede |
| `.` | alvo |
| `$` | caixa |
| `*` | caixa no alvo |
| `@` | jogador |
| `+` | jogador no alvo |

## Como funciona
1. Seta → `try_move(direção)`.
2. Parede na frente → treme. Caixa na frente → empurra, se atrás dela estiver livre.
3. Antes de mover → `record()` (para o Ctrl+Z).
4. Todas as caixas nos alvos → `win()`.
5. Clique longe → `_path_to()` acha um caminho e anda até lá.

## Dica (`solve_first_push()`)
- Testa os empurrões possíveis em largura até achar a solução.
- Pula caixa presa em canto (`_dead_corner()`).
- Mostra uma seta na caixa a empurrar.

## Para mudar
- Velocidade: `@export step_time`.
- Nova fase: desenhe em `levels.txt` com `stars: A B`.

## Para copiar
A pasta `sokoban/` + `common/`.
