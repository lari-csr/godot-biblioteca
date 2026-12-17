# game — a demo

## O que faz
- Vila com loja (Marta), ferreiro (Bruno), Lia e Velho Tomé (missões), baú e campos com inimigos.

## Arquivos
- `main.tscn` / `main.gd` — monta o mundo e liga tudo por sinais.
- `player.tscn` / `player.gd` — jogador (componentes como nós filhos).
- `world_map.gd` — desenha a vila e cria as paredes.
- `interior.gd` — `Interior`: um cômodo (piso, paredes, móveis por tipo, colisão).

## Como funciona
1. O jogador lê o teclado e chama os componentes.
   - Atacar: acerta inimigos num arco à frente.
   - Habilidades: área, projétil, cura e buff.
2. `main.gd` cria NPCs, spawners e itens no chão.
3. Ouve os sinais: XP, loot, missões, sons e mensagens.
4. Ao desmaiar: volta para casa e perde 10% das moedas.
5. A cor da tela muda com a hora (`CanvasModulate`).
6. Interiores ficam numa área separada do mapa (y ≈ 2200).
   - Cada prédio tem 2 `Door`: fora → dentro e dentro → fora.
   - Ao passar: fade preto, teleporte, câmera presa ao cômodo.

## Para mudar
- Posições dos inimigos e itens: constantes no topo de `main.gd`.
- Cômodos: `INTERIORS` em `main.gd`; móveis em `interior.gd`.
- Se mudar uma porta, mude também em `tools/build_data.gd` (rotinas).
- Velocidade e alcance do ataque: Inspector do `Player`.

## Precisa de
- Todas as pastas. Autoload `Sfx`. Todas as ações do Input Map.
