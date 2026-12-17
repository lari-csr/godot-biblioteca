# Ambiente: céu, névoa, sol, dia e noite, poeira

## O que já vem na fase
- `WorldEnvironment` com:
  - `ProceduralSkyMaterial` (céu);
  - névoa de profundidade (`fog_density` baixa);
  - tonemap Filmic;
  - luz ambiente por cor (barata no Compatibility).
- Sol: `DirectionalLight3D` com sombra. Lua: outra `DirectionalLight3D`, fraca e sem sombra.

## `DayNight` (`day_night.gd`)
- `enabled`: liga e desliga o ciclo. Desligado, fica na hora `hour`.
- **Hora → ângulo:** 6h nasce, 12h topo, 18h põe. O sol gira em X (`rotation.x = -ângulo`); a lua fica do lado oposto.
- **Cores:**
  - a altura do sol dá o quanto é dia (0..1);
  - esse valor mistura as cores do céu, horizonte, névoa e luz ambiente;
  - perto do horizonte, as cores ficam alaranjadas.
- `skip_hours(h)`, `clock_text()`; sinal `night_changed(is_night)`.

## Poeira (`dust.tscn`)
- `CPUParticles3D` numa caixa grande: pontinhos que flutuam, aparecem e somem (rampa de cor).

## Precisa de
Nada.
