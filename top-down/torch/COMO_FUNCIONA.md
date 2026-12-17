# Torch (tocha)

**O que faz:** uma tocha com luz que treme.

## Arquivos
- `torch.gd` + `.tscn`: `PointLight2D` + desenho da chama.

## Como funciona
1. Soma duas ondas (`sin`) e um pouco de ruído ao acaso.
2. Usa esse valor para mexer na força da luz, no tamanho dela e na chama.
3. Cada tocha começa num ponto diferente, para não tremerem todas iguais.

## Atenção
Não ponha a tocha dentro de uma parede: luz dentro de um oclusor fica toda na sombra.

## Para mudar
- `flicker`: quanto treme.
- `flicker_speed`, `energy`, `light_color`.

## Precisa de
Nada.
