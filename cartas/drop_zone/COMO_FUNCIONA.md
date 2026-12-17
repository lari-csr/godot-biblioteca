# Área de soltar

**O que faz:** lugar onde a carta pode ser solta. Destaca quando aceita a carta.

## Arquivos
- `drop_zone.gd` (`DropZone`).

## Como funciona
1. `kind = AREA`: aceita cartas sem alvo (a mesa).
2. `kind = TARGET`: aceita cartas com alvo (ponha como filho do inimigo).
3. Segurando uma carta aceita → a área aparece fraca (`active`).
4. Carta em cima → brilha (`highlighted`).
5. `filter` (opcional): função extra, ex.: "só ataques".

## Precisa de
- `card/` (`CardData`).
