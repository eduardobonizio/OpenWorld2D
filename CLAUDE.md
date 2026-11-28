# CLAUDE.md — RPG de ação 2D com criação por IA

Idioma de trabalho com o dono: **português (pt-BR)**. Projeto pessoal, desktop primeiro, Android depois.
Fonte de verdade: `docs/GAME_PLAN.md` (v1.2). Arte: `docs/art/ART_BIBLE.md` + `docs/art/style_reference.jpeg`. Resultados do M0: `docs/M0_RESULTS.md`.

## Regras obrigatórias da stack
- **Godot 4.x** (validado em 4.7.2; mínimo 4.3), GDScript. Binário: `godot_console` via winget
  (`%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_*\Godot_v4.7.2-stable_win64_console.exe`).
- Renderer **Compatibility (GLES3)** sempre. Mapas com **`TileMapLayer`** (nunca `TileMap`).
- **Viewport 640x360**, `stretch=viewport`; escala **sempre inteira no desktop** via autoload `ScreenScaler` (`scale_mode=integer`+`aspect=keep` com largura lógica 640–800 calculada; `integer`+`expand` é ignorado no 4.7); mobile = fracionário+expand, filtro Nearest, snap 2D a pixel. Mundo, HUD e VFX na mesma grade. Sprite 64x64, tile 32x32. 2 direções (flip), visão 3/4.
- Mira **somente** via `AimInput` (`game/scripts/core/aim_input.gd`); nunca ler mouse/analógico dentro de magias/armas.
- **`res://`** = jogo (atualizável/OTA); **`user://`** = saves e criações do jogador. Nunca gravar em `res://`.
- **i18n**: zero texto fixo; só chaves (`game/locale/*.csv`, colunas `key,pt_BR,en`), carregadas por `I18n`. Inglês em lote ao fechar cada marco.
- Conteúdo data-driven (JSON/Resources em `game/data/`), números do jogo nunca definidos pelo jogador.
- Contorno 1px `#141013`: entidades sim; cenário tonal (nunca preto); chão sem contorno; no boneco composto só no `CanvasGroup` (`outline_1px_group.gdshader`, `fit_margin>=2`), nunca por camada.
- UI: cada raiz de UI sob `CanvasLayer` deve atribuir `theme = UiTheme.theme` (CanvasLayer quebra a herança). Fonte: **Jersey 10 @16 em tudo** (corpo, tooltips, menus, HUD; Tiny5 @10 reprovada no teste do dono: ilegível e "%" virava "×"). Em 640x360 a 16px diálogo e tooltip não cabem juntos: alternar vistas.
- Sem quests e sem tutorial forçado. Play Store fora do roadmap. Nada de baixar arquivos sem pedir permissão ao dono.

## Árvore atual
```
CLAUDE.md
docs/  GAME_PLAN.md  M0_RESULTS.md  OTA_MANIFEST.md  art/{ART_BIBLE.md,palette.gpl,style_reference.jpeg}
tools/ check_i18n.gd  (godot_console --headless --path game -s ../tools/check_i18n.gd [-- --strict])
game/  project.godot  scenes/main.tscn
  autoload/  i18n.gd  input_setup.gd  screen_scaler.gd  ui_theme.gd
  scripts/   main.gd  core/{aim_input,pixel_camera}.gd  tests/{ui_panel,paperdoll,grid,camera}_test.gd
  shaders/   outline_1px.gdshader (sprite)  outline_1px_group.gdshader (CanvasGroup)
  locale/    ui.csv (+ .translation geradas pelo editor, ignoradas)
  assets/fonts/  Tiny5, Jersey10, PixelifySans (+ licenças OFL)
(a criar: game/data/, game/assets/art/, docs/prompts/)
```
Rodar: `godot --path game` (F1/F2/F3/F5 testes, F4 idioma, Esc volta). Captura: `-- --test=N --shot=arq.png`.

## Checklist M0
- [x] Projeto Godot, viewport 640x360 pixel-perfect, Compatibility
- [x] i18n por chaves (pt_BR/en), Input Map teclado/mouse/controle, `AimInput`
- [x] Micro-teste painel denso pt-BR → Tiny5 10px aprovada
- [x] Micro-teste CanvasGroup + contorno 1px → OK (shader próprio com `screen_texture`)
- [x] docs: GAME_PLAN v1.2, ART_BIBLE, M0_RESULTS
- [x] Paleta final 32 cores (`docs/art/palette.gpl`)
- [x] Tema `title` (Jersey 10 @16) para HUD (`UiTheme.TITLE`/`UiTheme.HUD`); "%" em Tiny5 revisado: lê como "×" a 10px (ver M0_RESULTS) — usar Jersey (HUD) para %, texto denso evita % isolado
- [x] Script de checagem de texto fixo (i18n) `tools/check_i18n.gd` e manifesto OTA documentado (`docs/OTA_MANIFEST.md`)
- [x] Câmera com snap a pixel (`PixelCamera`, teste F5)
- [x] Correções pós-teste: escala inteira (`ScreenScaler`), fonte única Jersey 10 @16, WASD no F5 (`move_*`), F1 sem sobreposição (Tab alterna diálogo/tooltip)

## Próximo: M1 (Game Feel + mini-cidade)
Combate fluido (movimento, dash c/ i-frames, hit-stop, knockback, câmera, números de dano), 2 armas, 1 zona com 3 monstros (passivos perto/agressivos longe), drops, inventário básico, paper-doll reduzido, save/load, 3 NPCs (Ferreiro, Guarda, Escriba-teaser). Depois: Spike do Ateliê → M2.
