# Habilidades

**O que faz:** 3 habilidades com recarga e custo de stamina: giro, investida e bola de fogo. Ícones no HUD mostram o tempo.

## Arquivos
- `skill_data.gd`: Resource `SkillData` (tipo, recarga, stamina, dano, efeito, cor).
- `data/*.tres`: `spin`, `dash`, `fireball`.
- `skill_set.gd`: componente `SkillSet` (conta as recargas).
- `skill_bar.gd`: `SkillBar` (Control do HUD: ícone, pizza escura da recarga, segundos, tecla).

## Como funciona
1. `try_use(i)` → falha se em recarga ou sem stamina (sinal `failed`).
2. Deu certo → gasta stamina, começa a recarga, sinal `used`.
3. O jogador faz o efeito:
   - **Giro:** liga `SpinHit` (círculo em volta).
   - **Investida:** corre rápido com `DashHit`, sem levar dano e passando por buracos.
   - **Bola de fogo:** cria `projectile/fireball.tscn` com o efeito queimadura.

## Para mudar
Edite os `.tres` (recarga, custo, dano, efeito). Para um tipo novo: adicione em `SkillData.Kind` e trate em `Player._use_skill()`.

## Precisa de
`stamina/`. Ações `skill_1`, `skill_2`, `skill_3`.
