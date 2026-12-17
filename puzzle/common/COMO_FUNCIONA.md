# Base comum (common/)

**O que faz:** dá a todos os puzzles a mesma base: grade, desfazer, fases, estrelas, HUD e tela de vitória.

## Arquivos
- `puzzle_base.gd`: classe mãe de todo puzzle (`PuzzleBase`).
- `grid/grid.gd`: converte célula ↔ posição, acha vizinhos e checa limites.
- `grid/grid_cursor.gd`: seleção por teclado, controle e mouse.
- `history/undo_history.gd`: pilha de desfazer e refazer.
- `level/`: fases (`PuzzleLevel`), leitor de texto (`LevelText`) e ficha do puzzle (`PuzzleInfo`).
- `shell/puzzle_shell.gd`: a tela em volta do puzzle (HUD, botões, vitória, confete).
- `fx/tween_fx.gd`: animações prontas (deslizar, girar, tremer, pulsar).
- `art/procedural_art.gd`: gera a imagem de paisagem dos puzzles com imagem.
- `ui/ui.gd`: tema dos botões e desenho das estrelas.

## Como um puzzle funciona
1. O shell chama `start(fase, área)` → o puzzle monta tudo em `_setup()`.
2. Antes de cada jogada → `record()` (guarda o estado para o Ctrl+Z).
3. Depois da jogada → `add_move()` (soma no contador).
4. Venceu → `win()`. Perdeu → `fail("motivo")`.
5. Para tocar um som → `sound("move")`. O shell toca de verdade (o puzzle não depende de autoload).

## Para criar um puzzle novo
```gdscript
extends PuzzleBase

func _setup() -> void:        # monta o tabuleiro
func get_state() -> Variant:  # cópia do estado (para desfazer)
func set_state(s) -> void:    # volta para um estado
```
Depois, crie um `info.tres` (PuzzleInfo) e ponha na lista `puzzles` do menu.

## Fases em texto
```
= Nome da fase
stars: 10 14     ← até 10 mov. = 3★, até 14 = 2★
hint: texto da dica
#####            ← o resto é o desenho
#@$.#
```

## Estrelas
- Com `stars:` na fase: usa esses números.
- Sem `stars:`: usa o mínimo que o puzzle calcula (`par_moves()`).
