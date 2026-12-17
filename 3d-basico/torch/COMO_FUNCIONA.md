# Tocha

**O que faz:** luz que tremula, com partículas de fogo. E apaga ou acende.

## Nós
- Poste com colisão.
- `OmniLight3D`: energia = `base_energy` × (1 + ruído × `flicker_amount`).
- `CPUParticles3D` de fogo:
  - sobe (gravidade para cima);
  - encolhe (curva de escala);
  - muda de amarelo para vermelho transparente (rampa de cor);
  - quad em billboard, aditivo, com textura radial (`GradientTexture2D`, sem arquivo).
- `Interactable`, opcional.

## Por que CPUParticles3D
Funciona igual em todo renderizador e na web. `GPUParticles3D` também funciona no Compatibility, mas varia mais entre navegadores.

## Precisa de
`interaction/` (só para o E).
