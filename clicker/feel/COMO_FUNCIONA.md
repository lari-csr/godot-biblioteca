# feel — sensação (game feel)

## O que faz
- Objeto clicável que afunda e solta ondas.
- Números que sobem e somem.
- Partículas.
- Tremor da tela.

## Arquivos
- `click_target.gd` — o cristal clicável (`ClickTarget`).
- `floating_text.gd` — textos flutuantes (`FloatingText`).
- `burst_particles.gd` — partículas desenhadas em código (`BurstParticles`).
- `screen_shake.gd` — tremor (`ScreenShake`).

## Como funciona
1. `ClickTarget`: clique dentro do raio → encolhe, volta com efeito elástico, sinal `pressed_at(posição)`.
2. `FloatingText.spawn(pos, texto, cor)`: cria um Label que sobe e some.
3. `BurstParticles.burst(pos, quantidade, cor)`: um único nó desenha todas (barato).
4. `ScreenShake.shake(força)`: mexe a posição do `target` e vai acalmando.

## Para mudar
- Tudo no Inspector (raio, cor, força, duração).
- O som do clique com variação de tom fica na cena (`game/main.gd`).

## Precisa de
- Nada. Cada um funciona sozinho.
