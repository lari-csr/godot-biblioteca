# rig/ (componentes do rig 2D)

**O que faz:** prende partes desenhadas a um `Skeleton2D`, toca poses e animações e liga a IK por membro.

## As peças
| Script | Tipo | Papel |
|---|---|---|
| `RigSkeleton` | `Skeleton2D` | acha os ossos pelo nome, lê e escreve o ângulo **relativo ao descanso** (`Bone2D.rest`), aplica `joint_limits` e guarda a pilha de IK |
| `LimbIK` | `Node2D` | o nó **é** o alvo; cria um `SkeletonModification2DTwoBoneIK` para dois ossos |
| `RigAnimator` | `Node` | mistura pose + animação + ajuste manual e escreve no esqueleto |
| `CharacterRig` | `Node2D` | raiz do personagem: junta os `LimbIK` filhos, liga a IK por grupo (`arms`, `legs`) |
| `RigPose` | Resource | ângulos por osso, deslocamento do quadril, alvos de IK |
| `RigMotion` | Resource | `sample(t) -> RigPose`; `uses_ik` liga a IK desses membros enquanto toca |
| `BoneShape` | `Polygon2D` (`@tool`) | cápsula, elipse, caixa ou pé, ao longo do +x do osso |
| `RigDebugView` | `Node2D` | desenha ossos, articulações, seleção, alvos e linhas da IK |
| `RigController` | `Node` | seleção, girar com teclado, arrastar alvos com o mouse |

## Convenções
- Todo osso aponta para o seu +x local. O comprimento é fixo (`set_length`), sem cálculo automático.
- Ângulos em graus a partir do descanso; positivo = sentido horário na tela.

## A cada frame (ordem pelo `process_priority`)
1. `RigAnimator` (-1):
   - transição entre a pose antiga e a nova (`RigPose.blend` com ease-in-out);
   - animação por cima, com peso de fade;
   - soma os ajustes manuais;
   - limita e escreve. Pula os ossos que a IK controla.
2. `Skeleton2D` (0): roda a pilha de IK nativa.
3. `LimbIK` (1): com `keep_end_angle`, devolve à mão/pé o ângulo de tela que tinha ao ligar.

## Ligar e desligar a IK
- **Ligar:** o alvo vai para a ponta do membro (sem salto) e os dois ossos são marcados como da IK.
- **Desligar:** `toggled` avisa o animador, que começa uma transição a partir dos ângulos deixados pela IK.

## Sinais
- `RigAnimator`: `pose_changed`, `transition_finished`, `motion_started`, `motion_stopped`.
- `LimbIK`: `toggled`.
- `RigSkeleton`: `bone_rotated`.
- `RigController`: `selection_changed`, `manual_offset_changed`, `ik_group_toggled`, `skeleton_visibility_changed`, `target_drag_started`, `target_drag_ended`.

## Para usar
Copie a pasta. Monte: `CharacterRig` → `RigSkeleton` (com os `Bone2D`) + `LimbIK` (filhos do rig, com os ossos no inspetor) + `RigAnimator` (com `skeleton`, `limbs`, `poses`, `motions`). Exemplo pronto: `characters/humanoid/humanoid.tscn`.

## Precisa de
Nada. Só o `RigController` usa as ações `rig_*` do Input Map.
