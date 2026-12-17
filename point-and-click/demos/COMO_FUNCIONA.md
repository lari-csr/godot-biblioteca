# Demos

**O que tem:** a sala de fuga e a cena de objetos escondidos. O menu fica em `menu/`.

## Sala de fuga (`escape_room/`)
- `escape_room.tscn`: o `Adventure`, com as 2 combinações.
- `rooms/`: Escritório (começo), Biblioteca, Depósito.
- `closeups/`: gaveta, caixa de ferramentas, relógio, cadeado.
- `items/`: os `.tres` dos itens.

### Solução
1. Biblioteca: pegue a chave no vaso. Veja o relógio (8:25).
2. Escritório: use a chave na gaveta. Pegue a lanterna e meio bilhete.
3. Depósito: pegue as pilhas na caixa de ferramentas.
4. Junte lanterna + pilhas. Use a lanterna acesa no canto escuro → outra metade.
5. Junte as metades e olhe o bilhete: "a senha é a hora em que o relógio parou".
6. Porta do escritório: senha 0825. Clique na porta de novo.

O gato dá dicas conforme o progresso.

## Objetos escondidos (`hidden_objects/`)
- `hidden_objects.tscn`: 10 objetos, 3 lugares possíveis cada, e formas soltas para atrapalhar.
- `items/`: os `.tres` dos objetos.

## Gerado por script
`tools/build_demos.gd` cria tudo isso. Rodar de novo **sobrescreve** o que foi editado no editor.
