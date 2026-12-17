class_name WeaponData
extends Resource
## Dados de uma arma. Para criar uma arma nova: duplique um .tres e mude os valores.

@export var display_name: String = "Pistola"
@export var damage: int = 10
## Segundos entre tiros (segurando o botão).
@export var fire_interval: float = 0.25
@export var bullet_speed: float = 450.0
## Quantos tiros saem de uma vez (espingarda: vários).
@export var bullets_per_shot: int = 1
## Abertura total, em graus, entre o primeiro e o último tiro de uma vez.
@export var spread_degrees: float = 0.0
## Desvio aleatório de cada tiro, em graus.
@export var random_spread_degrees: float = 2.0
## Quantos inimigos o tiro atravessa antes de sumir.
@export var pierce: int = 0
## Distância máxima do tiro.
@export var max_range: float = 400.0
@export var knockback: float = 80.0

@export_group("Munição")
@export var magazine: int = 12
@export var reload_time: float = 1.0

@export_group("Visual")
@export var color: Color = Color(1, 0.9, 0.4)
@export var bullet_radius: float = 2.5
## Tremor da câmera a cada disparo.
@export var shake: float = 0.6
## Empurrão para trás em quem atira.
@export var recoil: float = 0.0

@export_group("Som")
## Id do som no autoload Sfx (a fase toca; a arma não depende dele).
@export var sound: StringName = &"shoot"
@export var sound_pitch: float = 1.0
