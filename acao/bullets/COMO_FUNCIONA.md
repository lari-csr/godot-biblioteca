# BulletPool (tiros reaproveitados)

**O que faz:** controla todos os tiros do jogo sem criar um nó por tiro. Aguenta centenas na tela.

## Arquivo
- `bullet_pool.gd`: um `Node2D`.

## A ideia
Criar e apagar um nó para cada tiro é lento. Aqui, cada tiro é só um **dado** (posição, velocidade, dano...).

## Como funciona
1. No começo, cria `capacity` tiros "vazios" na lista `_free`.
2. `fire(...)` → pega um da `_free`, preenche e põe na `_active`.
   Se acabaram os livres, reaproveita o mais velho.
3. A cada frame, para cada tiro ativo (`_step()`):
   - lança um **raio** do ponto atual até o próximo;
   - não bateu em nada → anda;
   - bateu em algo com `take_hit` → causa dano e emite `impact`;
   - bateu na parede → emite `impact` e some.
4. Tiro que acabou → volta para a `_free`.
5. Um único `_draw()` desenha todos.

## Tiro que atravessa
Com `pierce > 0`, o tiro passa a ignorar quem acertou e segue em frente.

## Para usar
```gdscript
pool.fire(posição, direção * 450, dano, máscara, cor)
pool.impact.connect(_faiscas)
```

## Precisa de
Quem leva tiro precisa ter `take_hit(dano, empurrão, ponto)`.
