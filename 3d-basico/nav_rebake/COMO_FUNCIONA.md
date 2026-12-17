# Navegação que se refaz

**O que faz:** refaz a malha de navegação quando o cenário muda (porta abriu/fechou, caixa parou).

## Arquivo
- `nav_rebaker.gd` (`NavRebaker`): nó solto na fase.

## Como funciona
1. A malha (`NavigationMesh`) lê só um grupo: `geometry_source_geometry_mode = GROUPS_WITH_CHILDREN`, grupo `navigation_source`.
2. No grupo:
   - chão e paredes (CSG com colisão);
   - folha de cada porta (`AnimatableBody3D`): fechada corta o caminho;
   - caixas, com um `NavigationObstacle3D` (`affect_navigation_mesh`).
3. `request(espera)` pede uma refeita. Vários pedidos viram um só (`min_interval`).
4. Refaz em outra thread: `bake_navigation_mesh(true)`. Sinal `rebaked` no fim.
5. Corpos do grupo pedem sozinhos quando dormem (`sleeping_state_changed`) ou somem.
6. Portas: a fase chama `request(duração da porta)`.
7. Malha nova vazia (cenário ainda montando) → volta a anterior e tenta de novo.

## Para mudar
`min_interval`, `ready_delay`, `watch_group`, `bake_on_ready`.

## Precisa de
- `region`: o `NavigationRegion3D`.
- A malha no modo grupo e os objetos no grupo `navigation_source`.
- Caixa rolando não entra na malha: o `NavigationObstacle3D` com `avoidance_enabled` faz os inimigos desviarem.
