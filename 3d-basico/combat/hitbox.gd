class_name Hitbox
extends Area3D
## Área de golpe. Chame activate(): acerta cada Hurtbox uma vez por golpe.

signal hit(hurtbox: Hurtbox)

@export var damage := 1
@export var knockback := 6.0  ## velocidade do empurrão em quem apanha
@export var active_time := 0.15
@export var ignore: Hurtbox  ## a hurtbox de quem bate

var _already: Array[Hurtbox] = []


func _ready() -> void:
	monitoring = false
	monitorable = false
	area_entered.connect(_on_area_entered)


func activate() -> void:
	_already.clear()
	set_deferred("monitoring", true)
	get_tree().create_timer(active_time, false, true).timeout.connect(
		func() -> void: set_deferred("monitoring", false))


## Direção do empurrão para quem está em `pos`.
func push_direction(pos: Vector3) -> Vector3:
	var d := pos - global_position
	d.y = 0.0
	return d.normalized() if d.length() > 0.01 else -global_basis.z


func _on_area_entered(area: Area3D) -> void:
	var hb := area as Hurtbox
	if hb == null or hb == ignore or hb in _already:
		return
	_already.append(hb)
	hb.receive(self)
	hit.emit(hb)
