# rigging-2d

Rig 2D procedural (Godot 4.7, GDScript tipado). Um boneco humanoide feito de formas simples, preso a um `Skeleton2D` com `Bone2D`. Tem poses com transição suave, animações por código e IK nativa (`SkeletonModification2DTwoBoneIK`) em braços e pernas. Rode com F5.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `rig/`.

## O que tem

- **Boneco:** cabeça, pescoço, tronco (quadril, coluna, peito), braços, antebraços, mãos, coxas, canelas e pés, com uma cor por parte e um ponto vermelho em cada articulação. Fica de perfil. O lado de trás é mais escuro e é desenhado atrás do corpo.
- **Esqueleto:** 17 ossos em hierarquia (quadril → coluna → peito → pescoço → cabeça; braços no peito; pernas no quadril). Cada articulação tem limite de ângulo.
- **Poses** (Resource): Neutra, Agachar e Braço levantado. A troca é suave, com tempo ajustável e ease-in-out.
- **Animações** (Resource com `sample(t)`):
  - Caminhada: pernas, braços, sobe e desce do quadril;
  - Aceno;
  - Braço com IK: a mão segue um alvo que anda em elipse;
  - Perna com IK: o mesmo, com o pé.
- **IK:** dois ossos por membro. Ao ligar, o alvo vai para a ponta do membro, então nada salta. O pé fica reto enquanto a IK da perna está ligada. Ao desligar, o membro volta à pose aos poucos.
- **Camadas:** pose base → animação por cima (entra e sai com fade) → ajuste manual de cada articulação → IK.

## Controles

| Ação | Teclado / mouse |
|---|---|
| Selecionar articulação | clique nela, W/S, ↑/↓ ou Tab, ou a lista do painel |
| Girar a selecionada | Q/E, A/D ou ←/→, ou o slider do painel |
| Arrastar um alvo de IK | clique e arraste a cruz vermelha (com a IK ligada) |
| Mostrar/esconder ossos | H |
| Tela cheia | F11 |

No painel: IK dos braços e das pernas, botões das poses, tempo da transição, botões das animações (Parar, Reiniciar, Pausar) e o estado de cada parte.

Dica: com a IK das pernas ligada, toque "Agachar". O quadril desce e os pés ficam no chão.

## Pastas

Para usar em outro jogo, copie `rig/` e a pasta do personagem.

| Pasta | O que é | Precisa de |
|---|---|---|
| `rig/` | Componentes: `RigSkeleton`, `LimbIK`, `RigAnimator`, `CharacterRig`, `RigPose`, `RigMotion`, `BoneShape`, `RigDebugView`, `RigController`; `motions/` com `WalkMotion`, `WaveMotion`, `ReachMotion` | nada (só `RigController` usa ações do Input Map) |
| `characters/humanoid/` | `humanoid.tscn` (o boneco), `poses/*.tres`, `motions/*.tres` | `rig/` |
| `demo/` | `rig_demo.tscn` e o painel (`rig_demo_ui.gd`) | `rig/`, `characters/humanoid/`, ações `rig_*` |
| `screen_mode/` | autoload `ScreenMode` (F11) | nada |

### Criar sem mexer no código

- **Pose:** duplique um `.tres` de `characters/humanoid/poses/`, mude os ângulos (graus a partir do descanso; positivo = horário na tela) e ponha na lista `poses` do `RigAnimator`.
- **Animação:** duplique um `.tres` de `motions/` (velocidade, amplitude, alvo e raio da IK) e ponha na lista `motions`.
- **Limites:** `joint_limits` no `RigSkeleton` (mínimo, máximo em graus).

## Input Map

`rig_next_joint`, `rig_prev_joint`, `rig_rotate_ccw`, `rig_rotate_cw`, `rig_toggle_skeleton`, `toggle_fullscreen`.
Só `RigController` e o autoload usam essas ações. `RigSkeleton`, `LimbIK`, `RigAnimator` e `CharacterRig` funcionam sem elas.

## Camadas de colisão e autoloads

Não há física nem camadas de colisão. O único autoload é `ScreenMode` (F11), e nenhum componente depende dele.

## Ferramentas (`tools/`)

```
godot --headless --path . -s res://tools/setup_input.gd   # ações do Input Map e opções da janela
godot --headless --path . -s res://tools/build_scenes.gd  # poses, animações, humanoid.tscn e a demo
godot --headless --path . -s res://tools/smoke_test.gd    # testa o rig (76 testes)
```

Atenção: `build_scenes.gd` sobrescreve as cenas e os `.tres`. Se você editar algo no editor, não rode o gerador depois.

## Janela e tela cheia

- Abre maximizada. **F11** liga e desliga a tela cheia (autoload `ScreenMode`, ação `toggle_fullscreen`).
- O desenho usa a resolução da janela (`canvas_items`, `aspect = expand`): o painel fica preso à direita e o cenário tem folga para os lados.

## Limitações

- A IK nativa (`TwoBoneIK`) não respeita `joint_limits`: com o alvo fora do alcance, o membro estica reto.
- Enquanto a IK de um membro está ligada, as poses e o slider não mexem nos dois ossos dele (a mão e o pé continuam livres).
- As animações que usam IK movem o alvo sozinhas: arrastar o alvo durante elas não tem efeito.
- O boneco é só de perfil. Não há malha (`Polygon2D` com pesos), só partes rígidas presas aos ossos.
- A caminhada é no lugar: o boneco não anda pela tela, e os pés não ficam presos no chão (a caminhada não usa IK).
