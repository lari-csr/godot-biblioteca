# towers — torres e projéteis

## O que faz
- 5 tipos:
  - rápida;
  - canhão (dano em área);
  - gelo (deixa lento);
  - laser (contínuo, queima);
  - suporte (fortalece as vizinhas).
- Escolha de alvo: primeiro, último, mais forte, mais perto.
- Gira a cabeça para mirar.
- Níveis e venda.

## Arquivos
- `tower_data.gd` — `TowerData` (Resource): números, efeitos e como cresce por nível.
- `tower.gd` — `Tower`: escolhe o alvo, gira, atira, desenha.
- `projectile.gd` — `Projectile`: persegue o alvo e aplica dano e efeitos.

## Como funciona
1. A cada quadro, `Tower` procura no grupo `enemies` quem está no alcance e escolhe pelo modo de alvo.
2. Gira até `turn_speed`. Só atira quando está quase mirando.
3. Atirar:
   - laser: dano por segundo direto no alvo;
   - outras: cria um `Projectile`.
4. `Projectile` persegue. Ao chegar:
   - dano no alvo, ou em área (`splash_radius`);
   - lentidão e queimadura, se tiver;
   - sinal `impact` (para a explosão).
5. Suporte: `Tower.refresh_support(torres)` dá o bônus do melhor suporte no alcance. Não soma.
6. Nível:
   - dano × `damage_per_level`;
   - alcance + `range_per_level`;
   - tiros × `rate_per_level`.
7. Venda: `sell_value(0.7)` devolve 70% de tudo que foi gasto.

## Para mudar
- Torres: `data/towers/*.tres`. Preço e níveis: `cost` e `upgrade_costs`.
- O tamanho de `upgrade_costs` define o nível máximo.

## Precisa de
- `enemies/`.
