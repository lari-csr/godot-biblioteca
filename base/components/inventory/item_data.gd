class_name ItemData
extends Resource
## Dados de um item. Crie um .tres por item (botão direito > New Resource > ItemData).

@export var id: StringName = &"" ## Identificador único (usado em has_item()).
@export var display_name := "Item"
@export var color := Color.WHITE ## Cor usada quando não há ícone.
@export var icon: Texture2D ## Opcional.
@export var max_stack := 99
