# characters/humanoid/ (o boneco)

**O que é:** um humanoide de perfil, virado para a direita, feito de `BoneShape` presos a 17 `Bone2D`.

## Hierarquia
```
Hip ─ Spine ─ Chest ─ Neck ─ Head
             ├ UpperArmL/R ─ ForearmL/R ─ HandL/R
Hip ─ ThighL/R ─ ShinL/R ─ FootL/R
```
- L = lado de trás: mais escuro, z negativo, desenhado atrás do tronco. R = frente, z positivo.
- Joelho dobra com ângulo positivo; cotovelo, com negativo. Os limites ficam em `joint_limits` no `Skeleton`.

## IK
| Membro | Grupo | Ossos | Detalhe |
|---|---|---|---|
| `ArmR`, `ArmL` | `arms` | braço + antebraço | `flip_bend`: cotovelo para baixo |
| `LegR`, `LegL` | `legs` | coxa + canela | `keep_end_angle`: pé reto |

## Dados
- `poses/`: `idle` (Neutra), `crouch` (Agachar), `raise_arm` (Braço levantado).
- `motions/`: `walk`, `wave`, `reach_arm`, `reach_leg`.

## Para mudar
- **Pose ou animação nova:** duplique um `.tres` e ponha na lista do `Animator`.
- **Proporções:** em `tools/build_scenes.gd` (comprimentos e larguras), depois rode o gerador. Ele sobrescreve a cena.

## Precisa de
`rig/`.
