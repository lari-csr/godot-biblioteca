# SignPost (placa)

**O que faz:** ao interagir, avisa o texto da placa.

## Arquivos
- `sign_post.gd` + `.tscn`: `StaticBody2D` + `Interactable`.

## Como funciona
1. O jogador interage → emite `read(text)`.
2. **A placa não mostra nada sozinha.** Quem mostra é quem ouve o sinal (na fase de teste, o HUD abre a caixa de diálogo).

## Para usar
```gdscript
$Placa.read.connect(hud.show_dialog)
```

## Para mudar
- `text`: o texto (aceita várias linhas).

## Precisa de
A pasta `interactable/`.
