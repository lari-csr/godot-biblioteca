# Interação (mirar, pegar, arremessar)

**O que faz:** um raio sai do centro da câmera. Mirando algo perto, E interage ou pega; o clique arremessa.

## Arquivos
- `interactable.gd` (`Interactable`, um `Area3D` na camada 7):
  - `prompt` (texto da dica);
  - sinal `interacted(by)`.
- `interactor.gd` (`Interactor`, um `Node`): o raio e o carregar.

## Como funciona
1. A cada quadro: `intersect_ray` da câmera para frente.
   - Inclui áreas (`collide_with_areas`).
   - Ignora o próprio corpo.
2. Só vale se o ponto atingido estiver a até `reach` dos olhos. Isso importa na 3ª pessoa, com a câmera a 4 m.
3. O que o raio achou:
   - `Interactable` → mostra o `prompt`;
   - `RigidBody3D` no grupo `carregavel` com massa ≤ `max_carry_mass` → "Pegar".
4. **Carregando:**
   - a cada quadro, `linear_velocity` = (ponto à frente − posição) × `hold_strength`;
   - colisão com quem carrega desligada;
   - longe demais (preso) → solta.
5. **Arremessar:** `linear_velocity = frente × throw_speed`.
- Sinal `target_changed(prompt)` para o HUD.

## Precisa de
- ações `interact` e `attack`;
- camadas: raio na 1, 4 e 7.
