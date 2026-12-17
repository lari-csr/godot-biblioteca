# ScrollLayer (fundo com paralaxe)

**O que faz:** uma camada do fundo que rola sem parar. Várias, com velocidades diferentes, dão a paralaxe.

## Como funciona
1. `setup(tamanho)` sorteia as peças (com `seed_value`, sempre iguais) numa faixa um pouco maior que a tela.
2. A cada frame, `offset` anda `speed` px/s e volta ao começo quando passa da faixa.
3. O `_draw` desenha a faixa duas vezes (uma em cima da outra), então nunca aparece buraco.

## Tipos (`kind`)
- `STARS`: pontinhos. `NEBULA`: manchas grandes e fracas. `HULL`: placas de metal (o "chão"). `STREAKS`: riscos rápidos.

## Na demo
Estrelas longe (10) → nebulosa (18) → estrelas (30) → chão (45) → riscos (160).
As torretas descem na velocidade do chão (`StageDirector.ground_speed`).

## Precisa de
Nada.
