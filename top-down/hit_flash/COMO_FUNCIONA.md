# HitFlash (piscar branco)

**O que faz:** faz um desenho piscar branco ao levar golpe.

## Arquivos
- `hit_flash.gd`: o nó que controla.
- `hit_flash.gdshader`: o shader que mistura a cor do desenho com branco.

## Como funciona
1. No `_ready`, põe o shader no `target`. Os filhos do target usam o mesmo material.
2. `flash()` → `flash = 1` (todo branco).
3. Um Tween volta `flash` para 0 em `duration`.

## Para usar
```gdscript
$HitFlash.target = $Body
$HitFlash.flash()
```

## Para mudar
- `duration`: tempo do piscar.
- `color`: outra cor (ex.: vermelho).

## Precisa de
Nada.
