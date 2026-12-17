class_name EnemyData
extends Resource
## Dados de um tipo de inimigo. Para criar um novo: duplique um .tres.

enum Behavior {
	CHASE,          ## vai direto no jogador (corredor, tanque)
	KEEP_DISTANCE,  ## fica longe e atira (atirador)
	KAMIKAZE,       ## corre, para perto do jogador e explode
}

@export var display_name: String = "Corredor"
@export var behavior: Behavior = Behavior.CHASE
@export var max_health: int = 20
@export var speed: float = 80.0
@export var acceleration: float = 600.0
## Dano ao encostar no jogador (0 = nenhum).
@export var contact_damage: int = 1
## 0 = recebe todo o empurrão do tiro, 1 = não sai do lugar.
@export_range(0.0, 1.0) var knockback_resistance: float = 0.0

@export_group("Visual")
@export var radius: float = 7.0
## Lados do polígono (0 = círculo).
@export var sides: int = 0
@export var color: Color = Color(0.9, 0.3, 0.35)

@export_group("Distância e tiro")
@export var preferred_distance: float = 140.0
@export var weapon: WeaponData

@export_group("Explosão")
## Distância do jogador em que começa a explodir.
@export var trigger_distance: float = 28.0
## Tempo piscando antes de explodir.
@export var fuse_time: float = 0.5
@export var explosion_radius: float = 42.0
@export var explosion_damage: int = 2

@export_group("Recompensa")
@export var coins_min: int = 1
@export var coins_max: int = 2
@export_range(0.0, 1.0) var powerup_chance: float = 0.05
