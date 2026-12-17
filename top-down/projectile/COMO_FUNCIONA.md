# Projectile (tiro)

**O que faz:** um tiro que anda em linha reta.

## Arquivos
- `projectile.gd` + `.tscn`: uma `Area2D` com uma `Hitbox` (machuca) e uma `Hurtbox` (pode ser rebatido).
- `fireball.tscn`: bola de fogo do jogador (mesmo script; Hitbox na camada 5, queima, não é rebatida).

## Como funciona
1. Anda `direction × speed` a cada frame.
2. Some quando:
   - bate na parede (camada 1);
   - acerta alguém (a Hitbox avisa);
   - leva um golpe da espada (a Hurtbox avisa);
   - passa `lifetime` segundos;
   - alguém chama `destroy()` (o parry faz isso).

## Para usar
```gdscript
var p = cena_do_tiro.instantiate()
p.direction = Vector2.RIGHT
p.speed = 120
get_parent().add_child(p)
```

## Precisa de
As pastas `hitbox/` e `fx/`.
