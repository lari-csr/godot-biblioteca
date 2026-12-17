# ShotPool (tiros reaproveitados)

**O que faz:** controla milhares de tiros sem criar um nó por tiro.

## A ideia
Criar e apagar nós é lento. Aqui cada tiro é um objeto leve (`Shot`) numa lista.
- No começo, cria `capacity` tiros na lista de livres.
- `fire()` pega um livre; o tiro que acaba volta para lá.
- Nada é criado nem apagado durante o jogo.

## Como funciona (a cada frame)
1. Pega os alvos do grupo `target_group` uma vez.
2. Para cada tiro:
   - acelera (`accel`, com `min_speed`/`max_speed`), faz curva (`turn`) ou persegue o alvo mais perto (`homing`);
   - balança de lado (`wave_amp`, `wave_freq`);
   - saiu da área (`bounds` + `margin`) ou acabou a vida → volta para os livres;
   - perto do alvo (soma dos raios) → `take_hit()` e some;
   - perto, mas sem acertar (`graze_radius`) → `graze()`, uma vez por tiro.
3. Um `_draw` desenha todos.

## Cores que contrastam
Tiro redondo = borda escura + cor viva + miolo branco. Aparece em fundo claro ou escuro.
O tiro do jogador (`BOLT`) é fino e meio transparente, para não esconder os inimigos.

## Para usar
```gdscript
var b := pool.fire(pos, angulo, velocidade, cor)
b.accel = 80.0  # opcional: acelera, curva, onda...
pool.clear(true)  # bomba: apaga tudo e emite `cleared(posições)`
```

## Precisa de
Alvos (num grupo) com `hit_radius`, `can_be_hit()` e `take_hit(dano, ponto)`.
Raspão: `graze_radius` e `graze(ponto)`.
