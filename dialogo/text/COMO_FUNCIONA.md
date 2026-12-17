# Texto com digitação

**O que faz:** texto letra por letra, com pausas e efeitos.

## Arquivos
- `text_parser.gd` (`TextParser`): tira as pausas do texto e troca `{variavel}` pelo valor.
- `typewriter_label.gd` (`TypewriterLabel`): `RichTextLabel` que digita.

## Como funciona
1. `show_text(texto)`: separa as pausas `[wait=0.5]` (ou `[pausa=0.5]`) e guarda onde ficam.
2. A cada frame mostra mais letras (`chars_per_second` × `speed_scale`).
3. Chegou numa pausa, ou em `. ! ?` → espera um pouco.
4. Cada letra emite `character_typed` (a voz usa).
5. `complete()` mostra tudo na hora.

## Efeitos no texto (BBCode do Godot)
- `[color=#ff8080]vermelho[/color]`, `[b]negrito[/b]`
- `[shake rate=20 level=8]tremendo[/shake]`, `[wave amp=30 freq=3]ondulando[/wave]`

## Precisa de
Nada.
