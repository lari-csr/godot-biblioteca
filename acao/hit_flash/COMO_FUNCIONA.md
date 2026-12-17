# HitFlash (piscar branco)

**O que faz:** faz o inimigo piscar branco ao levar tiro.

## Arquivos
- `hit_flash.gd`: o nó que controla.
- `hit_flash.gdshader`: o shader que mistura a cor com branco.

## Como funciona
1. Põe o shader no `target` (os filhos usam o mesmo material).
2. `flash()` → todo branco.
3. Um Tween volta ao normal em `duration`.

## Para usar
```gdscript
$HitFlash.flash()
```

## Para mudar
- `duration`, `color`.

## Precisa de
Nada.
