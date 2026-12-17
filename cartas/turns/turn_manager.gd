class_name TurnManager
extends Node
## Turnos com fases: comprar → jogar → fim, e passa para o outro lado.
## Não faz nada sozinho além de avisar: quem ouve os sinais age.

enum Team { PLAYER, OPPONENT }
enum Phase { DRAW, PLAY, END }

signal phase_changed(side: Team, phase: Phase)
signal turn_started(side: Team, turn: int)

@export var first: Team = Team.PLAYER

var side: Team = Team.PLAYER
var phase: Phase = Phase.DRAW
## Número do turno (sobe quando volta para quem começou).
var turn: int = 0
var running: bool = false


func start() -> void:
	running = true
	turn = 1
	side = first
	_begin_turn()


func stop() -> void:
	running = false


## Vai para a próxima fase. Depois de END, passa o turno.
func next_phase() -> void:
	if not running:
		return
	match phase:
		Phase.DRAW:
			_set_phase(Phase.PLAY)
		Phase.PLAY:
			_set_phase(Phase.END)
		Phase.END:
			side = Team.OPPONENT if side == Team.PLAYER else Team.PLAYER
			if side == first:
				turn += 1
			_begin_turn()


## Atalho: termina a fase de jogar (botão "Fim do turno").
func end_turn() -> void:
	if running and phase == Phase.PLAY:
		next_phase()


func is_player_playing() -> bool:
	return running and side == Team.PLAYER and phase == Phase.PLAY


func _begin_turn() -> void:
	turn_started.emit(side, turn)
	_set_phase(Phase.DRAW)


func _set_phase(p: Phase) -> void:
	phase = p
	phase_changed.emit(side, phase)


static func phase_name(p: Phase) -> String:
	return ["Comprar", "Jogar", "Fim"][p]
