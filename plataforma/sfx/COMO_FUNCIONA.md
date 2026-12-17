# Sons (Sfx)

**O que faz:** sons gerados por código, sem arquivos: pulo (normal, duplo, parede), pouso, dash, morte, renascer, moeda, checkpoint, mola, pisão, plataforma que cai, tiro inimigo, chefe (rugido, dano, derrota) e vitória.

## Arquivo
- `sfx.gd`: autoload `Sfx`. Uso: `Sfx.play("hit")`.

## Como funciona
1. Ao abrir o jogo, monta cada som da lista `SOUNDS`:
   - cada nota tem frequência, duração e, se quiser, uma frequência final (deslize);
   - frequência 0 = ruído;
   - ondas: quadrada, triângulo ou seno.
2. Toca num de 12 players, em rodízio.
3. O mesmo som não repete em menos de `min_gap_ms` (muitos tiros juntos).
4. `random_pitch` varia o tom um pouco, para não cansar.
5. Sinal `played(id)`: o teste automático usa para conferir o que tocou.

## Para mudar
- Volume: `volume_db`. Desligar tudo: `enabled = false`.
- Sons: edite `SOUNDS` no topo do arquivo.

## Precisa de
- Autoload `Sfx` (Projeto > Configurações > Autoload).
- Só `level/level.gd` chama; os componentes não dependem dele, só emitem sinais.
