# economy — pontos, geradores, melhorias, prestígio

## O que faz
- Guarda pontos, geradores comprados, melhorias, bônus ativos, prestígio e estatísticas.
- Calcula clique, produção por segundo, preços e prestígio.
- Não desenha nada: a interface só lê daqui.

## Arquivos
- `economy.gd` — nó `Economy` (o coração do jogo).
- `generator_data.gd` — Resource de gerador (preço e produção).
- `upgrade_data.gd` — Resource de melhoria (efeito e marco para aparecer).
- `economy_config.gd` — Resource com as listas e os números de equilíbrio.

## Como funciona
1. A cada quadro: pontos += produção por segundo × tempo.
2. `click()` soma o valor do clique (× combo).
3. `buy(gerador, n)` cobra o preço de n unidades (soma geométrica) e soma n.
4. `buy_upgrade()` só funciona se o marco foi atingido (`is_unlocked`).
5. Multiplicadores ficam em cache; recalcula só quando algo muda (`mark_dirty`).
6. `do_prestige()` zera a rodada e soma pontos de prestígio.
7. `to_dict()` / `from_dict()` viram e voltam do save.

## Para mudar
- Números de equilíbrio: `data/config.tres` (fórmulas no README).
- Gerador ou melhoria nova: crie um `.tres` e ponha na lista do `config.tres`.

## Precisa de
- `numbers/`.
