# Fase de teste (level/)

**O que faz:** 11 salas, uma por grupo de mecânicas, cada uma com o nome na tela e uma placa explicando.

## Arquivos
- `level.gd`: troca de sala, luz, hit stop, tremor e atalhos.
- `hud.gd`: corações, moedas, chaves, stamina, status, habilidades, barra do chefe, nome da sala e caixa de diálogo. `side_slot` é um espaço livre (a masmorra põe o minimapa).
- A cena é gerada por `tools/build_level.gd`.

## Troca de sala (`_change_room()`)
1. O jogador saiu do retângulo da sala atual.
2. Pausa o jogo.
3. A câmera desliza até a sala nova.
4. O jogador anda `enter_push` px para dentro (14; a masmorra usa 30 para passar da porta). Esse ponto vira o ponto de volta do buraco.
5. Despausa, traz o aliado e emite `room_entered(sala)`.

## Outras ligações
- Sala com `dark` → `CanvasModulate` escurece e a luz do jogador acende.
- Golpe acertou → `HitStop.stop()` + tremor.
- Jogador levou dano → parada maior + tremor maior.
- Jogador morreu → `respawn()`.
- Cada inimigo recebe como `territory` a sala onde começa (`_hook_actors()`).
- Guardas (`Awareness`) em sala escura enxergam menos.
- Chefe acordou → barra de vida no HUD. Pisão → tremor.
- Combo, bloqueio, parry e "sem stamina" → texto flutuante.
- **Esc** volta ao menu (`menu_scene`).

## Caixa de diálogo
`hud.show_dialog(texto)` pausa o jogo até apertar interagir ou atacar.

## Atalhos de teste
Teclas **1 a 0** ligam e desligam: ataque, esquiva, interagir, seta de direção, dano, iluminação, sombras, hit stop, pisca branco e tremor.

## Atenção
Se editar a fase no editor, **não rode** `tools/build_level.gd` de novo: ele sobrescreve a cena.
