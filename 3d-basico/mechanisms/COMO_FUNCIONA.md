# Mecanismos: porta, alavanca, botão, placa

Todos avisam por sinal; ligue no que quiser. A fase liga a placa e a alavanca no `set_open` da porta.

## Porta (`door.gd`, `Door3D`)
- A folha é um `AnimatableBody3D`; a origem dela é a dobradiça.
- `set_open(bool)`, `toggle()`, `open()`, `close()`; sinais `opened` e `closed`.
- Gira `open_angle_deg`, ou desliza `slide` se for diferente de zero.
- Usa tween em modo física: quem estiver na frente é empurrado de verdade.
- `locked`: o E não abre, só sinais.

## Alavanca (`lever.gd`, `Lever`)
- E liga e desliga; a alça gira com tween. Sinal `toggled(on)`.

## Botão (`wall_button.gd`, `WallButton`)
- E aperta; a peça afunda e volta. Sinal `pressed`, com `cooldown`.

## Placa de pressão (`pressure_plate.gd`, `PressurePlate`)
- `Area3D` com máscara 2 (jogador) e 4 (objetos).
- Apertada se houver em cima um `CharacterBody3D` ou um `RigidBody3D` com massa ≥ `min_mass`.
- Sinal `changed(is_pressed)`.

## Precisa de
`interaction/`.
