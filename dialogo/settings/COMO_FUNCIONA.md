# Configurações e idioma

**O que faz:** idioma, velocidade do texto e tempo do automático.

## Arquivos
- `settings.gd` (`Settings`): só funções estáticas (não é autoload). Salva em `user://settings.cfg`.

## Como funciona
1. `Settings.load_settings()` no começo de cada cena.
2. `Settings.set_language("en")` troca o idioma da interface e das falas.
3. Interface: textos com chave (`MENU_QUIT`) traduzidos por `i18n/ui.csv`.
4. Falas: `Settings.pick({"pt": ..., "en": ...})` escolhe o texto do idioma.

## Idioma novo
1. Adicione uma coluna em `i18n/ui.csv` e o arquivo em Projeto > Configurações > Localização.
2. Ponha o código em `LANGUAGES` e nos textos do JSON.

## Precisa de
Nada.
