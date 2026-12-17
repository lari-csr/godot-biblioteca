# Estado do mundo (variáveis e save)

**O que faz:** guarda o progresso: variáveis, itens, diário e sala atual.

## Arquivos
- `world_state.gd` (`WorldState`): objeto simples (não é nó, não é autoload).

## Como funciona
1. Variáveis são nomes ligados ou desligados: `set_flag("gaveta_aberta")`, `has_flag(...)`.
2. Itens: `add_item`, `remove_item`, `has_item`.
3. Diário: `add_clue(texto)` (não repete).
4. Avisa por sinais: `flags_changed`, `inventory_changed`, `journal_changed`.
5. `save()` grava num `ConfigFile` (`user://adventure.cfg`). Itens são gravados pelo caminho do `.tres`.
6. `load_save()` lê de volta. O `Adventure` salva ao trocar de sala e após cada ação.

## Para mudar
- Nome do arquivo: `save_path` no `Adventure`.

## Precisa de
- `inventory/` (`ItemData`). Itens precisam ser `.tres` salvos em arquivo.
