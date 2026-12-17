# Debug das variáveis

**O que faz:** F1 mostra as variáveis, a afinidade e os nós visitados.

## Arquivos
- `debug_vars.gd` (`DebugVars`).

## Como funciona
1. `debug.state = runner.state`.
2. Atualiza sozinho quando o estado muda.
3. `extra`: outras coisas para mostrar (ex.: itens).

## Precisa de
- `dialogue/`. Input Map: `debug_vars`.
