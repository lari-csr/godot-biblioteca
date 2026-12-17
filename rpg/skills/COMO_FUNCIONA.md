# skills — árvore de habilidades e atalhos

## O que faz
- Árvore com pré-requisitos e nível mínimo, liberada com pontos.
- Ativas: mana e recarga, nas teclas 1 a 4.
- Passivas: bônus fixo.

## Arquivos
- `skill_data.gd` — Resource da habilidade (posição na árvore, custo, efeito).
- `skill_tree.gd` — nó `SkillTree`: pontos e liberadas.
- `skill_bar.gd` — nó `SkillBar`: atalhos e recarga.

## Como funciona
1. `can_learn()` confere: já liberada? Pré-requisitos? Nível? Pontos?
2. Passivas liberadas viram a fonte `passives` no `CharacterStats`.
3. `SkillBar.try_use(i)` confere recarga e mana, gasta e emite `used`.
4. Quem executa o efeito (área, projétil, cura, buff) é o personagem (`game/player.gd`).

## Para mudar
- `data/skills/*.tres`. `tree_pos` = coluna e linha na árvore.

## Precisa de
- `stats/`.
- Ações `skill_1` a `skill_4`.
