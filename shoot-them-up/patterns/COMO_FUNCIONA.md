# Padrões de tiro (BulletPattern + PatternEmitter)

**O que faz:** descreve os tiros dos inimigos em Resource (`.tres`) e os dispara no ritmo certo.

## BulletPattern (Resource)
- **Tipo (`kind`):** reto, mirado, leque, círculo, espiral, onda.
- **Forma:** `count`, `spread_deg`, `spacing`, `angle_deg` (90 = para baixo), `aim`, `spin_deg`.
- **Ritmo:** `interval`, `burst` (disparos seguidos), `burst_gap`, `start_delay`.
- **Tiro:** `speed`, `speed_step` (cada disparo da rajada mais rápido), `accel`, `turn_deg` (curva), `wave_amp`/`wave_freq`, `radius`, `shape`, `color`.

## PatternEmitter (nó)
1. Guarda uma lista de padrões. **Todos rodam ao mesmo tempo** = padrões combinados.
2. Cada padrão tem o próprio relógio.
3. Na hora → `fire_pattern()`:
   - calcula a direção base (fixa ou mirada);
   - soma o giro acumulado (espiral);
   - pede ao padrão os ângulos e solta os tiros no `ShotPool`.

## Criar um padrão
Duplique um `.tres` desta pasta e mude os valores. Para combinar, ponha dois ou mais na lista `patterns` do inimigo ou da fase do chefe.

## Precisa de
`bullets/`.
