# Interactable (interagir)

**O que faz:** marca algo com que o jogador pode interagir e mostra o aviso da tecla em cima.

## Arquivo
- `interactable.gd`: uma `Area2D`. Ponha como filho de placa, baú, porta...

## Como funciona
1. O jogador tem uma `InteractArea` que procura `Interactable` por perto.
2. Escolhe o mais perto da frente dele → chama `set_focused(true)` → aparece o aviso "E".
3. Apertou interagir → chama `interact(jogador)` → emite `interacted(jogador)`.
4. O objeto dono ouve o sinal e faz a sua parte (abrir, mostrar texto...).

## Para usar
```gdscript
$Interactable.interacted.connect(func(by): print("interagiu"))
```

## Para mudar
- `prompt_text`: texto do aviso.
- `prompt_offset`: posição do aviso.
- `enabled = false`: desliga (ex.: baú já aberto).

## Precisa de
Camada 7.
