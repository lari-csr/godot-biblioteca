# Armas

**O que faz:** cada arma é um arquivo de dados. A `Gun` lê esses dados e atira.

## Arquivos
- `weapon_data.gd`: os dados de uma arma (`WeaponData`).
- `gun.gd`: o nó que atira (`Gun`). Fica na ponta do cano.
- `pistol.tres`, `shotgun.tres`, `machine_gun.tres`, `piercer.tres`: as armas do jogador.
- `enemy_shot.tres`: a arma do inimigo atirador.

## Como a `Gun` atira (`try_fire()`)
1. Ainda no intervalo entre tiros (`fire_interval`) ou recarregando? → não atira.
2. Sem munição? → começa a recarregar.
3. Calcula as direções:
   - `bullets_per_shot` tiros abertos em `spread_degrees` (espingarda);
   - mais um desvio ao acaso (`random_spread_degrees`);
   - com `triple_shot`, mais 2 tiros para os lados.
4. Para cada direção → `pool.fire(...)`.
5. Gasta 1 bala e emite `fired`.

## Recarga
- `reload()` → espera `reload_time` e enche o pente.
- Trocar de arma cancela a recarga.
- `ammo_enabled = false` → munição infinita.

## Arma nova
Duplique um `.tres`, mude os valores e coloque na lista `weapons` do nó `Barrel/Gun` em `player/player.tscn`.

## Precisa de
A pasta `bullets/`.
