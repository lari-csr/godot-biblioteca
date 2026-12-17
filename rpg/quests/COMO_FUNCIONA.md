# quests — missões

## O que faz
- Missões de derrotar, coletar, falar com alguém e entregar item.
- Diário, marcador "!" e "?" sobre o NPC, recompensas e missões em sequência.

## Arquivos
- `quest_data.gd` — Resource da missão (quem dá, falas, recompensas, `requires`).
- `quest_objective.gd` — Resource de um objetivo.
- `quest_log.gd` — nó `QuestLog`: estado e progresso.
- `quest_marker.gd` — desenha o "!" ou "?".

## Como funciona
1. Estado: bloqueada → disponível → ativa → pronta → concluída.
2. Fica bloqueada até concluir a `requires` e atingir o `min_level`.
3. Avise os eventos:
   - `notify_kill(id_do_inimigo)`;
   - `notify_talk(id_do_npc)` (também faz as entregas).
4. Coletar: conta direto no inventário. Os itens saem ao entregar.
5. `turn_in()` dá XP, moedas, itens e reputação (se você ligou esses nós).

## Para mudar
- `data/quests/*.tres`.

## Precisa de
- `items/`. Opcionais: `inventory/`, `stats/`, `economy/` (Wallet), `world/` (Reputation).
