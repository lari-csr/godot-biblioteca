# Caixa de texto e balão

**O que faz:** mostra as falas e as escolhas do `DialogueRunner`.

## Arquivos
- `dialogue_view.gd` (`DialogueView`): a base (lógica comum).
- `dialogue_box.gd` (`DialogueBox`): caixa embaixo com retrato, nome e botões.
- `speech_bubble.gd` (`SpeechBubble`): balão sobre a cabeça de quem fala.

## Como funciona
1. Ligue o `runner` (no Inspector ou `set_runner`).
2. Fala chegou → digita com a voz do personagem.
3. Clique / Enter: se está digitando, completa. Se não, avança.
4. Escolhas viram botões. Mouse, ↑/↓ + Enter, ou teclas 1-9.
5. Escolha com tempo → barra que diminui. Acabou → escolhe sozinha.
6. Q: automático (avança depois de `Settings.auto_delay`). Tab: pular. H: pede o histórico.
7. Balão: `speakers` diz qual Node2D é cada personagem. Sem par → `default_target`.

## Precisa de
- `dialogue/`, `text/`, `voice/`, `characters/`, `settings/`.
- Input Map: `confirm`, `interact`, `nav_up`, `nav_down`, `auto_advance`, `skip`, `history`.
