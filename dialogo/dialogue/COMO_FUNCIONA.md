# Diálogo (o núcleo)

**O que faz:** lê as falas do JSON e anda por elas. Não desenha nada.

## Arquivos
- `dialogue_runner.gd` (`DialogueRunner`): anda pelo JSON e avisa por sinais.
- `dialogue_state.gd` (`DialogueState`): variáveis, afinidade, nós visitados, histórico. Salva em arquivo.
- `dialogue_line.gd` (`DialogueLine`): uma fala pronta (nome, cor, expressão, texto).

## Como funciona
1. `runner.start("res://...json", "no")` começa (sem nó: usa `"start"` do arquivo).
2. Fala → sinal `line_started`. Espera `advance()`.
3. Escolha → sinal `choices_started(opções, tempo)`. Espera `choose(i)` ou `choose_timeout()`.
4. `event` → sinal `event_triggered(nome, args)`. **Quem ouve** faz: dar item, tocar som, trocar cena.
5. `skip()` pula falas até a próxima escolha (variáveis e eventos ainda acontecem).
6. Fim → sinal `ended`.

## Formato do JSON
```json
{
  "start": "inicio",
  "nodes": {
    "inicio": [
      {"who": "ana", "mood": "feliz", "text": {"pt": "Oi![wait=0.5] Tudo bem?", "en": "Hi![wait=0.5] All good?"}},
      {"if": "coragem >= 2", "who": "beto", "text": "Só aparece com coragem."},
      {"set": {"coragem": "+1", "viu_gato": true}},
      {"affinity": {"ana": 1}},
      {"event": "give_item", "args": ["chave"]},
      {"choice": [
        {"text": "Opção A", "goto": "a", "affinity": {"ana": 2}},
        {"text": "Opção B", "if": "has(\"chave\")", "set": {"x": 1}, "end": true}
      ], "timeout": 5, "timeout_goto": "demorou"},
      {"goto": "outro_no"}
    ]
  }
}
```

| Campo | O que faz |
|---|---|
| `who` / `mood` | personagem e expressão (normal, feliz, triste, bravo) |
| `text` | texto, ou `{"pt": ..., "en": ...}`. Aceita BBCode, `[wait=0.5]` e `{variavel}` |
| `if` | só vale se a condição for verdadeira |
| `set` | muda variáveis. `"+1"` soma, `"-1"` subtrai |
| `affinity` | soma afinidade com personagens |
| `event` + `args` | dispara um evento |
| `choice` | opções (cada uma aceita `text`, `if`, `set`, `affinity`, `event`, `goto`, `end`) |
| `timeout` | segundos para escolher. Acabou: `timeout_goto` ou `timeout_option` |
| `goto` / `end` | vai para outro nó / termina |

## Condições
- Variáveis pelo nome: `coragem >= 2 and not viu_gato`. Variável que não existe vale 0.
- `affinity("ana") > 1`, `visits("no") > 1` (quantas vezes entrou no nó), `has("chave")`.

## Precisa de
- `characters/`, `text/`, `settings/`.
