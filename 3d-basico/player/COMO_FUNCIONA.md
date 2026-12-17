# Jogador 3D

**O que faz:** anda relativo à câmera, gira suave, pula com coyote time, corre, agacha, sobe degraus baixos, empurra caixas e ataca.

## Arquivos
- `player.gd` (`Player3D`, um `CharacterBody3D`) e `player.tscn`.
- A origem fica nos pés. A cápsula (`Collision`) e o modelo (`Model`) ficam acima dela.

## Como funciona (a cada quadro de física)
1. **Coyote e buffer:** `_coyote` recomeça no chão; `_buffer` recomeça ao apertar pulo. Pula se os dois forem > 0.
2. **Gravidade:** calculada da altura e do tempo do pulo:
   - subindo segurando o botão: `2h / t_subida²`;
   - caindo ou soltou cedo: `2h / t_queda²`, mais forte.
3. **Direção:** `Input.get_vector` girado pelo ângulo da câmera (`Basis(UP, yaw)`).
4. **Degrau:** bateu numa "parede" (normal mais inclinada que `floor_max_angle`)?
   1. Testa com `test_move`: sobe `step_height`, avança e desce.
   2. Achou chão → teleporta para cima do degrau.
5. **Senão:** `move_and_slide()`. Depois `_push_bodies()` dá impulso nas `RigidBody3D` batidas.
6. **Visual:** o modelo gira com `lerp_angle` para a direção do input. Na 1ª pessoa, segue a câmera.

## Rampas
Sem código: são as propriedades do `CharacterBody3D`.
- `floor_max_angle` = 46°: acima disso escorrega.
- `floor_snap_length`: gruda ao descer.
- `floor_constant_speed`: mesma velocidade na subida.
- `floor_stop_on_slope`: não escorrega parado.

## Agachar
- A cápsula diminui; a forma é duplicada no `_ready`, para não mudar outras instâncias.
- Para levantar, `test_move` para cima precisa estar livre.

## Precisa de
- `camera_rig/` (opcional: sem ela, anda relativo ao mundo);
- `combat/` e `interaction/` (opcionais);
- ações `move_*`, `jump`, `run`, `crouch`, `attack`;
- camadas: jogador na 2; máscara 1, 3 e 4.

## Passos e save
- Sinal `footstep` a cada `step_distance` metros no chão (a fase toca o som).
- `save_state()` / `load_state()`: posição, giro, vida e visão da câmera.
