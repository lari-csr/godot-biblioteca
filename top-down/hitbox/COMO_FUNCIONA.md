# Hitbox e Hurtbox (dar e levar dano)

**O que faz:** separa "o que machuca" (Hitbox) de "o que pode ser machucado" (Hurtbox).

## Arquivos
- `hitbox.gd`: área que **causa** dano (espada, corpo do inimigo, tiro).
- `hurtbox.gd`: área que **recebe** dano.

## Como funciona
1. A cada frame, a Hurtbox olha as Hitbox encostadas nela.
2. Para cada uma, pergunta `can_hit()`: ela está ativa? Já acertou este alvo neste golpe?
3. Pode → a Hitbox registra o acerto (sinal `hit_landed`) e a Hurtbox emite `hurt(hitbox)`.
4. Quem é dono da Hurtbox decide o que fazer (tirar vida, empurrar).

## Detalhes
- `invincible = true` na Hurtbox → ignora tudo (esquiva, piscando).
- `once_per_attack` na Hitbox → acerta cada alvo só uma vez por golpe. Chame `start()` a cada golpe.
- `knockback` e `origin` → a força e o ponto de onde vem o empurrão.
- `effect` → efeito de status aplicado em quem leva o golpe (ex.: veneno).
- `attacker` → quem atacou (o parry atordoa ele; o ataque pelas costas confere se foi o jogador). `source()` devolve `attacker` ou `origin`.

## Camadas
| Camada | Quem |
|---|---|
| 5 | ataque do jogador (a espada) |
| 6 | ataque do inimigo (corpo e tiro) |

- A Hitbox fica na camada do ataque.
- A Hurtbox tem na máscara a camada de quem pode machucá-la.

## Precisa de
As camadas 5 e 6.
