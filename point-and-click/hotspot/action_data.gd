class_name ActionData
extends Resource
## O que acontece numa interação (olhar, interagir, usar item).
## Tudo é opcional: preencha só o que precisa. Com condições (if_flags /
## unless_flags), o objeto escolhe a primeira ação da lista que vale agora.

@export_group("Condição")
## Só vale se TODAS estas variáveis estiverem ligadas.
@export var if_flags: PackedStringArray = PackedStringArray()
## Só vale se NENHUMA destas estiver ligada.
@export var unless_flags: PackedStringArray = PackedStringArray()

@export_group("Resultado")
## Texto mostrado na tela (descrição ou fala).
@export_multiline var text: String = ""
## Liga variáveis de progresso (ex.: "gaveta_aberta").
@export var set_flags: PackedStringArray = PackedStringArray()
@export var clear_flags: PackedStringArray = PackedStringArray()
## Item que vai para o inventário (voa até a barra).
@export var give_item: ItemData
## Ao usar um item: ele some do inventário.
@export var consume_item: bool = false
## Pista para o diário.
@export_multiline var journal: String = ""
## Abre um close (cena .tscn com script Room e closeup = true).
@export_file("*.tscn") var closeup: String = ""
## Fecha o close aberto.
@export var close_closeup: bool = false
## Vai para outra sala (.tscn) e entra pelo Marker2D com este nome.
@export_file("*.tscn") var go_to_room: String = ""
@export var entry: String = ""
## Termina a aventura com este texto (tela final).
@export_multiline var ending: String = ""


## Vale agora? flags: variáveis ligadas.
func allowed(flags: Dictionary) -> bool:
	for f in if_flags:
		if not flags.has(f):
			return false
	for f in unless_flags:
		if flags.has(f):
			return false
	return true


## Primeira ação da lista que vale agora (ou null).
static func pick(list: Array[ActionData], flags: Dictionary) -> ActionData:
	for a in list:
		if a and a.allowed(flags):
			return a
	return null
