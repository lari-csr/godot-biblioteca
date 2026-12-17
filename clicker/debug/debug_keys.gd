class_name DebugKeys
extends Node
## Teclas de debug: F1 acelera o tempo (×1, ×10, ×100), F2 dá pontos,
## F3 simula 1 hora fora, F4 faz aparecer um bônus.

signal message(text: String)

@export var economy: Economy
@export var save_system: SaveSystem
@export var bonus_spawner: BonusSpawner
@export var speeds: Array[float] = [1.0, 10.0, 100.0]
@export var offline_seconds: float = 3600.0
## F2 dá o maior entre: isto, 1 hora de produção, 9× os pontos atuais.
@export var min_points: float = 1000.0

var speed_index: int = 0


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_speed"):
		speed_index = (speed_index + 1) % speeds.size()
		Engine.time_scale = speeds[speed_index]
		message.emit("Tempo ×%s" % NumberFormat.small(speeds[speed_index]))
	elif event.is_action_pressed("debug_points"):
		var gain := Big.max_of(Big.of(min_points), Big.max_of(economy.pps().mul_f(3600.0), economy.points.mul_f(9.0)))
		economy.earn(gain)
		message.emit("+%s pontos" % NumberFormat.big(gain))
	elif event.is_action_pressed("debug_offline") and save_system:
		save_system.give_offline(offline_seconds)
		message.emit("Simulou %s fora" % NumberFormat.time(offline_seconds))
	elif event.is_action_pressed("debug_bonus") and bonus_spawner:
		bonus_spawner.spawn_now()
		message.emit("Bônus!")


func speed() -> float:
	return speeds[speed_index]


func _exit_tree() -> void:
	Engine.time_scale = 1.0
