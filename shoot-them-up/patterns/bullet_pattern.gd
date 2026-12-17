class_name BulletPattern
extends Resource
## Um padrão de tiro. Vários padrões numa lista = padrões combinados
## (o PatternEmitter roda todos ao mesmo tempo, cada um no seu ritmo).
## Ângulos em graus: 90 = para baixo (na direção do jogador, no jogo).

enum Kind {
	STRAIGHT,  ## reto: `count` tiros lado a lado, separados por `spacing`
	AIMED,  ## mirado no jogador (com `count` > 1 vira um leque estreito)
	FAN,  ## leque: `count` tiros abertos em `spread_deg`
	CIRCLE,  ## círculo: `count` tiros em volta, igualmente espaçados
	SPIRAL,  ## espiral: círculo que gira `spin_deg` a cada rajada
	WAVE,  ## onda: tiros retos que balançam de lado (`wave_amp`, `wave_freq`)
}

@export var kind: Kind = Kind.STRAIGHT
@export var count := 1
## Direção base quando não mira (90 = para baixo).
@export var angle_deg := 90.0
## Mira no jogador (AIMED sempre mira; FAN, CIRCLE, SPIRAL e WAVE podem mirar).
@export var aim := false
## Abertura total do leque (FAN e AIMED).
@export var spread_deg := 40.0
## Distância entre tiros lado a lado (STRAIGHT e WAVE).
@export var spacing := 10.0
## Giro por rajada (SPIRAL; funciona nos outros também).
@export var spin_deg := 0.0

@export_group("Ritmo")
## Segundos entre rajadas.
@export var interval := 1.0
## Disparos por rajada e o tempo entre eles.
@export var burst := 1
@export var burst_gap := 0.1
@export var start_delay := 0.0

@export_group("Tiro")
@export var speed := 110.0
## Cada disparo da rajada sai mais rápido (rajada em camadas).
@export var speed_step := 0.0
## Aceleração (px/s²); negativa = freia. Limites de velocidade.
@export var accel := 0.0
@export var min_speed := 30.0
@export var max_speed := 400.0
## Curva (graus por segundo).
@export var turn_deg := 0.0
@export var wave_amp := 0.0
## Balanços por segundo.
@export var wave_freq := 1.5
@export var radius := 3.5
@export var shape: ShotPool.Shape = ShotPool.Shape.ROUND
## Cores vivas: o fundo é escuro e dessaturado.
@export var color := Color(1.0, 0.3, 0.6)


## Ângulos (rad) de uma rajada. base: direção base já calculada (rad).
func angles(base: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := maxi(count, 1)
	match kind:
		Kind.CIRCLE, Kind.SPIRAL:
			for i in n:
				out.append(base + TAU * i / n)
		Kind.FAN, Kind.AIMED:
			var spread := deg_to_rad(spread_deg) if n > 1 else 0.0
			for i in n:
				var t := 0.5 if n == 1 else float(i) / (n - 1)
				out.append(base - spread / 2.0 + spread * t)
		_:
			for i in n:
				out.append(base)
	return out


## Deslocamento lateral de cada tiro (STRAIGHT e WAVE, tiros lado a lado).
func side_offset(i: int) -> float:
	if kind != Kind.STRAIGHT and kind != Kind.WAVE:
		return 0.0
	return (i - (count - 1) / 2.0) * spacing


func aims() -> bool:
	return aim or kind == Kind.AIMED
