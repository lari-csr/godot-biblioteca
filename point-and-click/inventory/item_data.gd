class_name ItemData
extends Resource
## Um item do inventário. O ícone é desenhado com polígonos (sem imagem),
## que também servem de silhueta nos objetos escondidos.

@export var id: StringName = &""
@export var display_name: String = "Item"
@export_multiline var description: String = ""
## Ao olhar o item (clique direito na barra). Vazio: mostra description.
@export var on_look: ActionData
## Polígonos do ícone, em coordenadas de -1 a 1.
@export var icon_polygons: Array[PackedVector2Array] = []
## Cor de cada polígono (a última se repete).
@export var icon_colors: PackedColorArray = PackedColorArray([Color.WHITE])
## Opcional: imagem no lugar dos polígonos.
@export var icon_texture: Texture2D
