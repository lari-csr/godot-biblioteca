# Área de evento (TriggerArea)

**O que faz:** emite `triggered(body)` quando entra um corpo do grupo `group` (padrão: `player`), e `left(body)` quando sai.

## Para usar
1. Coloque `trigger_area.tscn` na fase.
2. Mude o tamanho da forma (já é única por instância).
3. Ligue `triggered` no que quiser.
- `once`: dispara só na primeira vez.
- Na fase: chuva de caixas (área 8) e terremoto (área 11).

## Precisa de
- máscara 2 (jogador);
- o jogador no grupo `player`.
