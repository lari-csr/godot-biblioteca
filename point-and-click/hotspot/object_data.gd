class_name ObjectData
extends Resource
## Um objeto do cenário: nome, descrição, cursor e o que acontece.
## Clique direito = olhar. Clique esquerdo = interagir (pegar, usar, falar, sair).

enum Verb { LOOK, TAKE, USE, TALK, EXIT }

@export var display_name: String = "Objeto"
## Texto do olhar quando on_look está vazio.
@export_multiline var description: String = ""
## Cursor que aparece em cima (o clique esquerdo faz on_interact).
@export var verb: Verb = Verb.LOOK
## Ações ao olhar (a primeira que vale). Vazio: mostra description.
@export var on_look: Array[ActionData] = []
## Ações ao clicar (a primeira que vale). Vazio: olha.
@export var on_interact: Array[ActionData] = []
## Itens que funcionam aqui.
@export var item_uses: Array[ItemUseData] = []
## Resposta quando o item não serve.
@export var wrong_item_text: String = "Isso não serve aqui."
## O personagem anda até o objeto antes (desligue para setas de saída na borda, por exemplo).
@export var walk_to: bool = true


## Ação ao usar item aqui (ou null).
func use_for(item: ItemData, flags: Dictionary) -> ActionData:
	for u in item_uses:
		if u and u.item == item and (not u.action or u.action.allowed(flags)):
			return u.action
	return null
