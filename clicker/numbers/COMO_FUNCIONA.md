# numbers — números grandes

## O que faz
- `Big`: número que não estoura (passa de 10^308 sem problema).
- `NumberFormat`: mostra como "1,5 mil", "2,3 mi", "4,1 bi" ou "4,10e9".

## Arquivos
- `big.gd` — classe `Big`.
- `number_format.gd` — classe `NumberFormat` (só funções estáticas).

## Como funciona
1. Um `Big` guarda **mantissa** (1 a 10) e **expoente**: 2.500 = 2,5 × 10³.
2. Somar: alinha os expoentes e soma as mantissas. Diferença maior que 17 casas? O menor é ignorado.
3. Multiplicar: multiplica as mantissas e soma os expoentes.
4. É imutável: `a.add(b)` devolve um Big novo, `a` não muda.
5. Para salvar: `to_save()` vira texto `"2.5|3"`; `Big.parse()` lê de volta.
6. `NumberFormat.big()` agrupa de 3 em 3 casas e usa o nome do grupo (mil, mi, bi...). Sempre arredonda para baixo.

## Para mudar
- Nomes dos grupos: lista `NAMES` em `number_format.gd`. Depois do último, vira notação científica.
- Notação padrão: `NumberFormat.notation`.

## Precisa de
- Nada.
