# Demos

## Visual novel (`vn/`)
- Parque com dois personagens (Ana e Beto). Quem fala fica aceso, o outro escurece.
- Escolhas mudam a afinidade. Uma escolha tem tempo limite (6 s).
- Dois finais: achar a gata (bom) ou deixar ela fugir.
- Eventos: `background` (troca o céu), `play_sound`, `ending`.
- Falas: `data/dialogues/vn.json`.

## NPC no mapa (`npc_map/`)
- Ande (WASD) e aperte E perto da Dona Zilda, do Tito ou da placa.
- Zilda dá a chave (`give_item`). Na segunda vez, fala outra coisa.
- Tito abre o portão se você tem a chave (`open_gate`). A placa pode voltar ao menu (`change_scene`).
- O progresso fica salvo em `user://npc_state.cfg`. O menu tem "Apagar progresso".
- Falas: `data/dialogues/npc.json`.

## Quiz (`quiz/`)
- 10 perguntas, 20 s cada. Perguntas: `data/quiz/quiz.json`.

## Dados (`data/`)
- `characters/`: gerados por `tools/build_characters.gd` (rodar de novo sobrescreve).
- `dialogues/` e `quiz/`: JSON escritos à mão. Edite à vontade.
