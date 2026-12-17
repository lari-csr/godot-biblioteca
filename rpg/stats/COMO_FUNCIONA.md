# stats — atributos, nível e efeitos de status

## O que faz
- Atributos (força, defesa, agilidade, vida, mana), XP, nível e pontos para distribuir.
- Efeitos de status com duração (veneno, queimadura, lentidão, força temporária).

## Arquivos
- `stat.gd` — nomes dos atributos (`Stat.FORCA`...).
- `stats_data.gd` — Resource com os valores base e o crescimento por nível.
- `level_curve.gd` — Resource da curva de XP e do valor de cada ponto.
- `character_stats.gd` — nó `CharacterStats` (jogador e inimigos).
- `status_effect_data.gd` — Resource de um efeito.
- `status_effects.gd` — nó que conta o tempo dos efeitos ativos.

## Como funciona
1. Valor final = base (com nível) + pontos distribuídos + modificadores.
2. Cada fonte de bônus chama `set_modifier(fonte, {atributo: valor})`.
   - Fontes: `equip`, `passives`, `status`.
3. `add_xp()` sobe quantos níveis couber e dá `points_per_level` pontos.
4. `take_hit()`: chance de desviar pela agilidade, depois tira `defesa × defense_factor`.
5. `StatusEffects` aplica dano por tempo e manda os bônus como fonte `status`.

## Para mudar
- Curva de XP e pontos: `data/level_curve.tres`.
- Atributos do jogador: `data/player_stats.tres`.

## Precisa de
- Nada.
