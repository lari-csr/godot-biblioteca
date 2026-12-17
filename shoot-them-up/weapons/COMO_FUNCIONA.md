# Armas da nave (ShipWeapon + ShipGun)

**O que faz:** o tiro da nave e dos ajudantes, com 3 níveis.

## ShipWeapon (Resource)
- Listas por nível (índice = nível - 1):
  - `shots_per_level`, `spread_per_level`, `spacing_per_level`;
  - laser: `laser_width_per_level`, `laser_damage_per_level`.
- **Espalhado** (`spread.tres`): 1 tiro → 3 tiros paralelos → leque de 5.
- **Míssil** (`missile.tres`): sai em leque, acelera e persegue o inimigo mais perto (`homing_deg`).
- **Laser** (`laser.tres`): raio contínuo que para no primeiro inimigo.
- No modo foco, o leque fecha (`focus_spread_scale`).

## ShipGun (nó)
1. Quem usa liga `firing` (botão apertado) e `focused`.
2. A cada `interval`:
   - **tiros:** calcula as posições e ângulos e chama `pool.fire()`;
   - **laser:** acha o alvo mais perto na faixa do raio e tira vida dele.
3. Emite `fired` (som) e `laser_hit` (faíscas).

## Criar uma arma
Duplique um `.tres` e ponha na lista `weapons` de `items/weapon.tres`.

## Precisa de
`bullets/`. O laser procura alvos no grupo `target_group`.
