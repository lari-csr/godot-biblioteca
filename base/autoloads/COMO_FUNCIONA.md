# Autoloads

Autoloads são scripts que ficam ligados o jogo todo; qualquer cena pode chamá-los pelo nome.
Aqui ficam só as coisas globais: som, save, opções e troca de tela.

## Audio (`audio/`)
**O que faz:** toca música e efeitos, e controla o volume de cada um.
- `Audio.play_music(stream)`: troca a música (não reinicia se for a mesma).
- `Audio.play_sfx(stream, pitch)`: toca um efeito. São 8 vozes; se todas estiverem ocupadas, reaproveita a primeira.
- `Audio.set_volume(bus, 0.0 a 1.0)`: volume do bus `Music` ou `SFX`.
- **Sozinho:** cria os buses `Music` e `SFX` se não existirem e toca som em todo botão que aparece (clique, foco e hover).
- **Para mudar:** os sons dos botões ficam em `audio.tscn` (`ui_click`, `ui_move`, `ui_hover`).

## Settings (`settings/`)
**O que faz:** guarda os volumes e a tela cheia em `user://settings.cfg`.
- `set_music_volume(v)`, `set_sfx_volume(v)`, `set_fullscreen(sim)`: aplica e salva na hora.
- Usa o `Audio`, então precisa vir **depois** dele na lista de autoloads.

## Save (`save/`)
**O que faz:** salva e carrega o jogo e guarda os recordes.
- `save_game(dicionário)` / `load_game()`: salva qualquer Dictionary em `user://save.dat`.
- `has_save()`: diz se existe save (o menu usa para ativar "Continuar").
- `get_record(chave)` / `set_record(chave, valor)`: recordes em `user://records.cfg`.
- `load_requested`: o menu marca `true` antes de abrir a fase; a fase lê com `consume_load_request()` e carrega.

## Transition (`transition/`)
**O que faz:** troca de cena com fade para preto.
- `Transition.change_scene("res://...tscn")`: escurece, troca e clareia.
- `Transition.reload_scene()`: recomeça a cena atual.
- Bloqueia cliques durante o fade.
- **Para mudar:** `@export fade_time` e `color`.

## ButtonFx (`button_fx/`)
**O que faz:** aumenta um pouco qualquer botão quando o mouse passa por cima.
- Funciona sozinho em todos os botões, sem configurar nada (menos CheckBox e CheckButton).
- **Para mudar:** `@export hover_scale` e `duration`.

## Para copiar
Copie a pasta do autoload e adicione-o em Projeto > Configurações > Autoload, com o mesmo nome.
