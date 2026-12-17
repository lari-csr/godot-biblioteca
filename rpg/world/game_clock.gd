class_name GameClock
extends Node
## Relógio do jogo. Por padrão 1 segundo real = 2 minutos no jogo (1 dia = 12 min).

signal minute_changed(hour: int, minute: int)
signal hour_changed(hour: int)
signal day_changed(day: int)

@export var minutes_per_second: float = 2.0
@export var start_hour: float = 8.0
@export var running: bool = true

## Minutos desde o dia 1, 00:00.
var time_minutes: float = 0.0
var _last_minute: int = -1


func _ready() -> void:
	if time_minutes == 0.0:
		time_minutes = start_hour * 60.0
	_emit_all()


func _process(delta: float) -> void:
	if running:
		advance(delta * minutes_per_second)


func advance(minutes: float) -> void:
	var old_hour := hour()
	var old_day := day()
	time_minutes += minutes
	var m := int(time_minutes)
	if m != _last_minute:
		_last_minute = m
		minute_changed.emit(hour(), minute())
	if hour() != old_hour:
		hour_changed.emit(hour())
	if day() != old_day:
		day_changed.emit(day())


func hour() -> int:
	return int(time_minutes / 60.0) % 24


func minute() -> int:
	return int(time_minutes) % 60


func day() -> int:
	return int(time_minutes / 1440.0) + 1


## Hora com fração (ex.: 18,5 = 18h30).
func hour_f() -> float:
	return fmod(time_minutes / 60.0, 24.0)


func time_text() -> String:
	return "Dia %d · %02d:%02d" % [day(), hour(), minute()]


func is_night() -> bool:
	return hour() >= 20 or hour() < 6


func _emit_all() -> void:
	minute_changed.emit(hour(), minute())
	hour_changed.emit(hour())


func to_dict() -> Dictionary:
	return {"time": time_minutes}


func from_dict(d: Dictionary) -> void:
	time_minutes = float(d.get("time", start_hour * 60.0))
	_emit_all()
