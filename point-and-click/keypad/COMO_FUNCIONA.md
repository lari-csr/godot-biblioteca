# Cadeado com senha

**O que faz:** close com rodinhas de números. Senha certa roda uma ação.

## Arquivos
- `keypad.gd` (`Keypad`): é uma `Room` (close) que desenha o cadeado.

## Como funciona
1. Clique na metade de cima de uma rodinha → +1. Metade de baixo → −1.
2. "Abrir" compara os números com `code`.
3. Certo → emite `action_requested(open_action)` (ex.: liga `porta_destrancada` e fecha o close).
4. Errado → treme e mostra `wrong_text`.

## Para mudar
- `code`: a senha (o número de dígitos sai daqui).
- `open_action`, `wrong_text`, `center`, `body_color`.

## Precisa de
- `room/`, `hotspot/` (`ActionData`).
