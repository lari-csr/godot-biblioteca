# demo/ (cena de demonstração)

**O que tem:** o boneco no chão, o `RigDebugView`, o `RigController` e um painel à direita (`rig_demo_ui.gd`).

## O painel
- Não guarda estado: lê do rig e do controlador a cada frame e chama a API deles.
- Os botões de pose e de animação são criados a partir das listas do `RigAnimator`.
- Os nós do painel são achados por nome único (`%JointSelect`, `%IKArms`...).
- Todos os botões usam `FOCUS_NONE`, para as setas e o Tab não mexerem na interface.

## Cenário
Fica num `Node2D` com `z_index = -10`, porque as partes de trás do boneco usam z negativo. É mais largo que a tela por causa do `aspect = expand`.

## Precisa de
`rig/`, `characters/humanoid/`, ações `rig_*` do Input Map.
