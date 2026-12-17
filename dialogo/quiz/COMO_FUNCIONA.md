# Quiz

**O que faz:** perguntas de múltipla escolha a partir de um JSON.

## Arquivos
- `quiz.gd` (`Quiz`): a lógica (sem visual).
- `quiz_view.gd` (`QuizView`): a tela.

## Como funciona
1. `quiz.start(json)` embaralha as alternativas (e as perguntas, com `shuffle_questions`).
2. `answer(i)` confere e soma ponto. `-1` = acabou o tempo.
3. A tela pinta a certa de verde e a escolhida de vermelho, com a explicação.
4. No fim: pontos e revisão das erradas.

## Formato do JSON
```json
{
  "title": {"pt": "Quiz", "en": "Quiz"},
  "time_per_question": 20,
  "shuffle_questions": true,
  "questions": [
    {"q": "Pergunta?", "options": ["certa", "b", "c", "d"], "answer": 0, "explain": "Por quê."}
  ]
}
```
- `answer`: índice da certa na lista **original** (antes de embaralhar).
- Textos aceitam `{"pt": ..., "en": ...}`. `time_per_question: 0` = sem tempo.

## Precisa de
- `settings/`. Input Map: `cancel`.
