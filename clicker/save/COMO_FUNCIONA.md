# save — salvamento automático e ganho offline

## O que faz
- Salva o `Economy` em JSON a cada poucos segundos e ao fechar.
- Ao abrir, calcula o tempo fora e dá o ganho offline.

## Arquivos
- `save_system.gd` — nó `SaveSystem`.

## Como funciona
1. A cada `interval` segundos: `economy.to_dict()` + hora atual → arquivo.
2. Também salva ao fechar a janela, perder o foco ou ir para segundo plano.
3. Ao carregar: lê o arquivo, chama `economy.from_dict()`.
4. Tempo fora = agora − hora salva. Se passar de `offline_min_seconds`, soma o ganho e emite `offline_returned`.
5. Sinal `saving(data)`: quem quiser põe dados extras (ex.: opções).

## Para mudar
- `interval`, `path` no Inspector.
- Eficiência e limite do offline: `data/config.tres` (grupo Offline).

## Precisa de
- `economy/` (ligue o `economy` no Inspector).
