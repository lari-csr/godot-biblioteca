# NPC no mapa

**O que faz:** área de conversa e o desenho dos personagens no mapa.

## Arquivos
- `talkable.gd` (`Talkable`): área em volta do NPC. Mostra "[E] Conversar" e emite `talk_requested`.
- `map_character.gd` (`MapCharacter`): corpo + rosto do retrato, visto de cima.

## Como funciona
1. O jogador (grupo `player`, camada 2) entra no círculo → aparece o aviso.
2. Aperta `interact` → `talk_requested(talkable)`.
3. Quem ouve começa o diálogo no nó `start_node`.
4. Fala diferente na segunda vez: use `visits("no") > 1` no JSON.

## Precisa de
- `characters/`. Camada 2 = jogador. Input Map: `interact`.
