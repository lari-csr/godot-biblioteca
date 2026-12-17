# Inimigos (EnemyShipData + EnemyShip)

**O que faz:** um script para todos os tipos. O comportamento vem dos dados.

## EnemyShipData (Resource)
- `behavior`:
  - `PATH`: segue o caminho e continua reto até sair;
  - `STOP`: segue o caminho, para `stop_time` atirando e sai por `exit_angle_deg`;
  - `TURRET`: presa ao cenário, desce com o chão e o canhão vira para o jogador.
- Vida, pontos, velocidade, cor, lados do polígono, `hit_radius`.
- `patterns` (lista = combinados), `fire_from`/`fire_until` (só atira nesse trecho da tela), `drop` (item).

## Os tipos da demo
| Arquivo | Tipo |
|---|---|
| `zako.tres` | passa reto (sem tiro) |
| `aimer.tres` | mira no jogador (vira e atira mirado) |
| `waver.tres` | tiros em onda |
| `stopper*.tres` | para e atira (leque; círculo + mira; espiral + acelerando) |
| `turret.tres` | torreta presa ao cenário |
| `carrier.tres` | solta item |

## EnemyShip (nó)
1. No `_ready`, monta o polígono com os dados e passa os padrões ao `PatternEmitter`.
2. A cada frame:
   - anda pela curva do `path` (`curve.sample_baked(distância)`, levando em conta o espelhamento do Path2D);
   - liga o emissor só no trecho permitido;
   - encostou na nave → `take_hit()` nela.
3. Levou tiro → pisca (`FlashOnHit`) → `damaged` → sem vida: `killed` e some.

## Precisa de
`patterns/`, `bullets/`, `fx/` (FlashOnHit), `items/` (para `drop`).
