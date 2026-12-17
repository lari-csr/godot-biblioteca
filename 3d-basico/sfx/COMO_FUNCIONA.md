# Sons (Sfx)

**O que faz:** sons gerados por código, sem arquivos: passos, pulo, golpe, dano, inimigos, pegar e arremessar, portas, alavanca, botão, placa, armadilha, menu e save.

## Arquivo
- `sfx.gd`: autoload `Sfx`. Uso: `Sfx.play("hit")`, ou `Sfx.play_at("hit", posição)` para som 3D (mais baixo longe da câmera).

## Como funciona
1. Ao abrir o jogo, monta cada som da lista `SOUNDS`:
   - cada nota tem frequência, duração e, se quiser, uma frequência final (deslize);
   - frequência 0 = ruído;
   - ondas: quadrada, triângulo ou seno.
2. Toca num de 12 players, em rodízio (mais 8 players 3D para `play_at`).
3. O mesmo som não repete em menos de `min_gap_ms` (muitos tiros juntos).
4. `random_pitch` varia o tom um pouco, para não cansar.
5. Sinal `played(id)`: o teste automático usa para conferir o que tocou.

## Para mudar
- Volume: `volume_db`. Desligar tudo: `enabled = false`.
- Sons: edite `SOUNDS` no topo do arquivo.

## Precisa de
- Autoload `Sfx` (Projeto > Configurações > Autoload).
- Só a fase e o menu chama; os componentes não dependem dele, só emitem sinais.
