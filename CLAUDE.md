# Biblioteca de mecânicas em Godot

Cada subpasta é um projeto Godot independente, para consulta e cópia em game jams.

Regras:
- Godot 4 e GDScript tipado. Confira a versão instalada antes de começar.
- Visual só com formas simples (ColorRect, Polygon2D). Sem assets externos. Se precisar de textura, gere um PNG simples no próprio projeto.
- Valores ajustáveis com @export.
- Comentários curtos em português.
- Uma cena de demonstração que mostra os controles na tela.
- README.md curto: o que tem, controles, como copiar cada mecânica.
- Faça uma mecânica por vez. Rode o Godot em modo headless para checar erros.
- No final, me diga em poucas linhas o que testar.

Arquitetura (sem exagerar):
- Composição: vira componente (nó filho) só o que mais de um objeto ou jogo vai usar. O resto fica no script do próprio objeto.
- Cada mecânica reutilizável em uma pasta própria, com cena, script e imagens juntos, para copiar a pasta e usar.
- Componentes não usam caminhos fixos para outros nós (use @export) e avisam por sinais.
- Autoload só para o que é global (áudio, save, troca de cena). Componentes não dependem deles.
- Dados (itens, cartas, inimigos) em Resource, salvo quando o prompt pedir JSON.
- Máquina de estados só quando o personagem tiver vários estados.
- No README, liste o que cada pasta precisa para funcionar (ações do Input Map, camadas de colisão, autoloads).