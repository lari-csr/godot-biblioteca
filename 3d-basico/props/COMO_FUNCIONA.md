# Objetos físicos

Cenas `RigidBody3D` na camada 4 (objetos).

| Cena | Massa | Carregável | Uso |
|---|---|---|---|
| `crate.tscn` | 3 kg | sim (grupo `carregavel`) | pegar, arremessar, empilhar |
| `heavy_box.tscn` | 40 kg | não | empurrar até a placa |
| `ball.tscn` | 1,5 kg | sim | quica (bounce 0,4) |

- **Empurrar:** o código está no jogador (`_push_bodies`).
- **Velocidade da caixa:** a que o jogador quer, × `push_mass / massa` (máximo 1). Por isso a caixa pesada vai mais devagar.

## Precisa de
Nada.
