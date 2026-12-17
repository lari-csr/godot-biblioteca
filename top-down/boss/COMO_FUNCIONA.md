# Chefe

**O que faz:** inimigo grande com barra de vida no HUD, 3 fases e aviso antes de cada golpe.

## Arquivos
- `boss.gd` + `boss.tscn`: Rei Gosma.

## Estados
dormindo → anda → **avisa** → ataca → recupera → anda...

## Golpes
| Golpe | Aviso | O que faz |
|---|---|---|
| Pisão | círculo vermelho onde vai cair | pula e cai, dano 2 em área |
| Investida | faixa na direção | corre reto; bate na parede = fica atordoado |
| Anel | anel de pontos | solta tiros em círculo (fase 3: dois anéis) |

## Fases
- `phase_at = [0.66, 0.33]`: ao passar de 66% e 33% da vida, muda de fase.
- Cada fase tem seus golpes (`phase_attacks`) e um aviso mais curto (`telegraph_time`).
- Ao mudar: fica invencível 1 s e mostra "Fase N!".

## Sinais
`activated` (a fase mostra a barra), `phase_changed`, `health_changed`, `slammed` (tremor), `died`.

## Para mudar
`display_name`, `phase_at`, `phase_attacks`, `telegraph_time`, velocidades, `ring_count`. Vida no nó `Health`.

## Precisa de
`health/`, `hitbox/`, `hit_flash/`, `status_effects/`, `projectile/`, `fx/`. Jogador no grupo `player`.
