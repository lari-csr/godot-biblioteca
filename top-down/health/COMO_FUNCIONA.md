# Health (vida)

**O que faz:** guarda os pontos de vida e avisa quando mudam ou acabam.

## Arquivo
- `health.gd`: um `Node`. Ponha como filho de quem tem vida.

## Como funciona
1. Começa com `max_health`.
2. `damage(1)` → tira vida e emite `changed`. Chegou a 0 → emite `died`.
3. `heal(1)` → devolve vida (até o máximo).
4. `reset()` → vida cheia de novo.

## Para usar
```gdscript
$Health.changed.connect(hud.set_health)
$Health.died.connect(_morrer)
$Health.damage(1)
```

## Precisa de
Nada.
