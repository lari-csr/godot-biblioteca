# Sfx (sons gerados por código)

**O que faz:** autoload com sons montados em código (sem arquivos). `Sfx.play("shot")`.

## Como os sons são feitos
- Cada id tem notas `[frequência, duração, frequência final]`, uma onda (quadrada, triângulo, seno) e um volume.
- Frequência 0 = ruído.

## Tiro que não cansa
O tiro toca ~12 vezes por segundo. Para não irritar:
1. **Som curto e macio:** triângulo de 30 ms, caindo de tom, sem ruído agudo.
2. **3 variações sorteadas** (`VARIANTS`), com o tom mudando ±4%: não é o mesmo som repetido.
3. **Intervalo mínimo** (`min_gap_ms`) entre dois iguais.
4. **Cansaço:** cada repetição seguida baixa `fatigue_step_db`, até `fatigue_max_db`. Parou de atirar por `fatigue_reset_ms` → volta ao normal. Vale para `fatigue_ids` (tiro, laser, acerto).

## Precisa de
Ser autoload com o nome `Sfx`. Só a fase chama; os componentes não.
