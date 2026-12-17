class_name DayNight
extends Node
## Ciclo dia e noite: gira o sol (e a lua) e muda céu, névoa e luz ambiente.
## Com `enabled` desligado, fica parado na hora `hour`.

signal night_changed(is_night: bool)

@export var enabled := true
@export var sun: DirectionalLight3D
@export var moon: DirectionalLight3D  ## opcional, luz fraca azulada à noite
@export var world_environment: WorldEnvironment
@export var day_length := 120.0  ## segundos para um dia inteiro
@export_range(0.0, 24.0) var hour := 9.0
@export var sun_yaw_deg := -35.0

@export_group("Cores")
@export var sun_energy := 1.0
@export var moon_energy := 0.4
@export var sun_day := Color(1.0, 0.96, 0.88)
@export var sun_low := Color(1.0, 0.55, 0.3)
@export var sky_day := Color(0.32, 0.55, 0.9)
@export var sky_night := Color(0.02, 0.03, 0.08)
@export var horizon_day := Color(0.72, 0.8, 0.9)
@export var horizon_sunset := Color(0.95, 0.55, 0.35)
@export var horizon_night := Color(0.12, 0.14, 0.25)
@export var ambient_day := 0.45
@export var ambient_night := 0.35

var is_night := false


func _ready() -> void:
	apply()


func _process(delta: float) -> void:
	if enabled:
		hour = fmod(hour + 24.0 * delta / day_length, 24.0)
		apply()


func skip_hours(h: float) -> void:
	hour = fmod(hour + h, 24.0)
	apply()


func apply() -> void:
	# 6h nasce, 12h topo, 18h põe
	var angle := (hour - 6.0) / 12.0 * PI
	var elev := sin(angle)
	var day := smoothstep(-0.1, 0.25, elev)
	var low := 1.0 - smoothstep(0.0, 0.35, absf(elev))  # perto do horizonte
	if sun:
		sun.rotation = Vector3(-angle, deg_to_rad(sun_yaw_deg), 0)
		sun.light_energy = sun_energy * smoothstep(-0.05, 0.12, elev)
		sun.light_color = sun_day.lerp(sun_low, low)
		sun.visible = sun.light_energy > 0.01
	if moon:
		moon.rotation = Vector3(-angle + PI, deg_to_rad(sun_yaw_deg), 0)
		moon.light_energy = moon_energy * (1.0 - day)
		moon.visible = moon.light_energy > 0.01
	if world_environment and world_environment.environment:
		var env := world_environment.environment
		env.ambient_light_energy = lerpf(ambient_night, ambient_day, day)
		var horizon := horizon_night.lerp(horizon_day.lerp(horizon_sunset, low), day)
		env.fog_light_color = horizon
		env.ambient_light_color = horizon_night.lerp(horizon_day, day)
		var sky_mat := env.sky.sky_material as ProceduralSkyMaterial if env.sky else null
		if sky_mat:
			sky_mat.sky_top_color = sky_night.lerp(sky_day, day)
			sky_mat.sky_horizon_color = horizon
			sky_mat.ground_horizon_color = horizon
			sky_mat.ground_bottom_color = horizon.darkened(0.5)
	var night := day < 0.5
	if night != is_night:
		is_night = night
		night_changed.emit(night)


## Hora em texto, ex.: "14:30".
func clock_text() -> String:
	return "%02d:%02d" % [int(hour), int(fmod(hour, 1.0) * 60.0)]


# --- Save (a fase chama; o objeto só diz o que guardar) ---

func save_state() -> Dictionary:
	return {"hour": hour}


func load_state(d: Dictionary) -> void:
	hour = d.get("hour", hour)
	apply()
