# Jogador (visto de cima)

**O que faz:** anda em 8 direções, combo de 3 golpes, bloqueio e parry, esquiva, habilidades, corre e agacha, se esconde, joga pedra, interage, empurra caixas, pega itens e cai em buracos.

## Arquivos
- `player.gd` + `player.tscn`: corpo, espada (`Sword`), `SpinHit` e `DashHit` (Hitbox das habilidades), `Hurtbox`, `InteractArea`, luz, `Health`, `Stamina`, `StatusEffects` e `SkillSet`.

## Máquina de estados
| Estado | O que faz |
|---|---|
| parado / andando | anda, e pode atacar, esquivar ou interagir |
| atacando | liga a espada; apertar de novo encadeia o combo |
| bloqueando | segura Q: anda devagar, segura golpes da frente |
| habilidade | giro, investida ou bola de fogo |
| escondido | dentro do armário |
| esquivando | corre rápido numa direção, sem levar dano |
| levando dano | é empurrado para trás e fica um instante sem controle |
| caindo | encolhe girando no buraco |

## Como funciona
1. **Andar:** `Input.get_vector()` já limita o tamanho a 1, então a diagonal não fica mais rápida. A velocidade acelera e freia com `move_toward`.
2. **Direção:** `facing` é arredondado para 8 direções. A espada gira para lá.
3. **Ataque e combo:** `_sword.start()` liga a Hitbox. Apertar durante o golpe ou até `combo_window` depois → próximo golpe. O 3º usa `combo_damage[2]` (mais forte), é maior e dura mais.
4. **Bloqueio:** golpe vindo da frente (`block_angle`) perde `block_reduction` de dano e gasta stamina. Sem stamina → a guarda quebra.
5. **Parry:** golpe chega até `parry_window` depois de apertar Q → sem dano; inimigo fica atordoado (`stun()`), tiro some (`destroy()`).
6. **Stamina:** ataque, esquiva, bloqueio e habilidades gastam. Sem stamina, a ação não sai.
7. **Correr/agachar:** Shift corre e faz barulho; Ctrl/V agacha (lento, silencioso).
8. **Esquiva:** começa rápida e freia no fim. Durante ela o jogador fica invencível e passa por cima de buracos.
9. **Dano:** a `Hurtbox` avisa → `take_damage()` tira vida, empurra e pisca invencível por `invincible_time`.
10. **Interagir:** entre os `Interactable` por perto, escolhe o mais perto da frente do jogador e mostra o aviso.
11. **Empurrar:** encostado numa caixa e andando contra ela por `push_delay` → chama `push()` na caixa.

## Métodos que os objetos chamam
| Método | Quem chama |
|---|---|
| `collect(item)` | itens no chão e baú |
| `use_key()` | porta trancada |
| `fall_into_pit()` | buraco |
| `respawn()` | a fase, quando o jogador morre |
| `apply_status(efeito)` | poças e golpes com efeito |
| `set_cover(moita, dentro)` | moita |
| `toggle_hide(armário)` | armário |
| `is_hidden()` / `is_crouching()` | `Awareness` dos guardas |

## Para mudar
Cada habilidade liga e desliga no Inspetor (`can_attack`, `can_dodge`, `can_block`, `can_use_skills`, `can_throw`, `can_interact`, `can_push`, `can_take_damage`...). Custos e tempos ficam nos grupos Combo, Bloqueio, Habilidades e Furtividade.

## Precisa de
- Pastas `health/`, `hitbox/`, `interactable/`, `pickup/`, `stamina/`, `status_effects/`, `skills/`, `stealth/`, `fx/`.
- Ações `move_*`, `attack`, `dodge`, `interact`, `block`, `skill_1..3`, `run`, `crouch`, `throw`.
- Camada 2; colide com 1 (mundo) e 4 (caixa).
