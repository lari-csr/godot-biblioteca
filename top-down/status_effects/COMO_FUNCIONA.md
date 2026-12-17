# Efeitos de status

**O que faz:** veneno, queimadura, lentidão e congelamento no jogador, inimigos, chefe e aliado.

## Arquivos
- `status_effect_data.gd`: Resource `StatusEffectData` (dados de um efeito).
- `effects/*.tres`: `poison`, `burn`, `slow`, `freeze`.
- `status_effects.gd`: componente `StatusEffects` (fica acima da cabeça e desenha os ícones).
- `status_zone.gd` + `status_zone.tscn`: poça no chão que aplica um efeito.

## Como funciona
1. `apply(efeito)` → entra na lista (ou renova o tempo).
2. A cada `tick_interval` tira `damage` direto da `Health` (passa por cima da invencibilidade).
3. O dono lê `speed_mult()` (lentidão) e `is_frozen()` (não anda nem ataca).
4. Pinta o `tint_target` (o corpo) com a cor do efeito.
5. Acabou → não pega de novo por `reapply_delay` (assim a poça de gelo não prende para sempre).

## Como aplicar
- Golpe: ponha um efeito em `Hitbox.effect` (ex.: inimigo verde, bola de fogo).
- Chão: `StatusZone` chama `apply_status(efeito)` em quem pisa.
- Código: `alvo.apply_status(efeito)`.

## Para mudar
Crie outro `.tres` (duração, dano, lentidão, congela, cor). `immune` no componente ignora ids (o chefe não congela).

## Precisa de
- `health/`. Quem recebe precisa de `apply_status(efeito)`.
- `StatusZone`: máscara 2, 3 e 8 (jogador, inimigo, aliado).
