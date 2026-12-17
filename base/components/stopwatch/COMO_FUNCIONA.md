# Stopwatch (cronômetro)

**O que faz:** conta o tempo para cima, ou para baixo até zero.

## Arquivo
- `stopwatch.gd`: um `Node` com o script.

## Como funciona
1. A cada frame, se `running` → soma (ou subtrai) o tempo em `elapsed`.
2. Emite `tick(elapsed)` todo frame (bom para o HUD).
3. No modo regressivo, ao chegar a 0 → emite `timeout` e para.
4. Para quando o jogo pausa (respeita a pausa da árvore).

## Para usar
```gdscript
$Stopwatch.tick.connect(func(t): label.text = Stopwatch.format_time(t))
$Stopwatch.stop()
$Stopwatch.reset()
```
- `Stopwatch.format_time(75.5)` → `"01:15.50"`.

## Para mudar
- `count_down = true` + `start_time = 60`: contagem regressiva de 60 s.
- `autostart = false`: só começa com `start()`.

## Precisa de
Nada.
