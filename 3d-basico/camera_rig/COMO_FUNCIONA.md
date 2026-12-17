# Câmera (CameraRig)

**O que faz:** orbita o alvo sem atravessar paredes e troca entre 3ª e 1ª pessoa. Também treme e balança a cabeça.

## Nós
`CameraRig` (top_level) → `Yaw` → `Pitch` → `SpringArm3D` → `Camera3D`

## Como funciona
- **Segue o alvo:** `target` é um `Marker3D` nos olhos. X e Z seguem direto; Y é suavizado (degraus e agachar ficam macios).
- **Girar:**
  - o mouse (`screen_relative`) e o analógico (`look_*`) chamam `rotate_view()`;
  - o yaw gira na horizontal e o pitch na vertical, limitado.
- **Paredes:** o `SpringArm3D` lança uma esfera para trás e encurta se bater em algo da camada 1.
- **1ª pessoa (V):**
  - um tween leva `spring_length` a 0;
  - o mouse fica preso (`MOUSE_MODE_CAPTURED`);
  - o limite do pitch aumenta.
- **Esconder o corpo:** câmera a menos de `hide_body_distance` → tira a camada visual 2 do `cull_mask`.
- **Mouse:**
  - na 3ª pessoa, gira segurando o botão direito;
  - Esc solta o mouse e um clique prende de novo (esse clique não ataca).
- **Tremor (`shake(0..1)`):**
  - soma "trauma", que cai sozinho;
  - o deslocamento é ruído × trauma², em `h_offset`, `v_offset` e um pouco de roll.
- **Balanço da cabeça:**
  - só na 1ª pessoa, andando no chão;
  - seno no `v_offset` (2 batidas por passo) e no `h_offset`;
  - a velocidade vem do movimento do alvo, então não depende do jogador;
  - B liga e desliga (`head_bob`).

## Precisa de
Ações `look_*`, `toggle_view`, `toggle_bob`, `release_mouse`.
