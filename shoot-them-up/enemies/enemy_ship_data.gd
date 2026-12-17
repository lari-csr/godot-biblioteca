class_name EnemyShipData
extends Resource
## Um tipo de inimigo. O que ele faz vem de `behavior` + `patterns`:
## - passa reto: PATH num caminho reto, sem tiro ou com tiro reto;
## - mira no jogador: PATH + `face_player` + padrão AIMED;
## - para e atira: STOP;
## - torreta: TURRET (anda com o chão);
## - solta item: qualquer um com `drop`.

enum Behavior {
	PATH,  ## segue o caminho e, no fim, continua reto até sair
	STOP,  ## segue o caminho, para `stop_time` atirando e vai embora
	TURRET,  ## presa ao cenário: desce junto com o chão, canhão vira para o jogador
}

@export var name := "Inimigo"
@export var behavior: Behavior = Behavior.PATH
@export var hp := 3
@export var score := 100
## Velocidade ao longo do caminho (px/s).
@export var speed := 90.0

@export_group("Visual")
@export var color := Color(0.75, 0.3, 0.9)
## Lados do polígono (3 = triângulo).
@export var sides := 3
@export var size := 10.0
## Gira o desenho para o jogador (o canhão da torreta sempre gira).
@export var face_player := false

@export_group("Colisão")
## Raio que leva tiro.
@export var hit_radius := 9.0
## Encostar na nave mata o jogador.
@export var contact_kills := true

@export_group("Tiro")
@export var patterns: Array[BulletPattern] = []
## Só atira entre estas partes da tela (0 = topo, 1 = embaixo), para ser justo.
@export var fire_from := 0.03
@export var fire_until := 0.7
## STOP: atira só quando está parado.
@export var fire_only_stopped := false

@export_group("Parar (STOP)")
@export var stop_time := 2.5
## Direção e velocidade de saída (graus: -90 = volta para cima).
@export var exit_angle_deg := -90.0
@export var exit_speed := 70.0

@export_group("Item")
## Item que solta ao morrer (vazio = nenhum).
@export var drop: PowerItemData
