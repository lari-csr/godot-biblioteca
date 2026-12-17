# game — a cena do jogo

## O que faz
- Monta a tela (3 colunas) e liga os componentes por sinais.

## Arquivos
- `main.tscn` — nós dos componentes (gerada por `tools/build_data.gd`).
- `main.gd` — interface e reações.

## Como funciona
1. Clique no cristal → `combo.register()` → `economy.click()` → número, partículas e som com tom aleatório.
2. Comprou algo → som, partículas. Caro (mais que 30 s de produção e 50 cliques)? Tremor.
3. Conquista → aviso. Bônus clicado → aplica no `Economy`.
4. Save → guarda opções (notação, som) junto.

## Para mudar
- Grupo "Sensação" no Inspector do nó `Main` (variação de tom, o que é "caro", força do tremor).

## Precisa de
- Todas as pastas. Ações `click_main` e `buy_amount`. Autoload `Sfx`.
