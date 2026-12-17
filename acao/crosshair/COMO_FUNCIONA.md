# Crosshair (cursor de mira)

**O que faz:** troca a setinha do mouse por uma mira, que mostra a recarga em volta.

## Arquivo
- `crosshair.gd`: um `Node2D`.

## Como funciona
1. Esconde o cursor do sistema.
2. Vai para o `aim_point` do `source`. Sem `source`, segue o mouse.
3. `reload_progress` de 0 a 1 → desenha um arco amarelo em volta.
4. Ao sair da cena, mostra o cursor do sistema de novo.

## Para usar
```gdscript
$Crosshair.source = $Player
$Crosshair.reload_progress = gun.reload_progress()
```

## Para mudar
- `color`, `size`.

## Precisa de
Nada (com `source`, ele precisa ter `aim_point`).
