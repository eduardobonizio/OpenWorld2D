# M0 — Resultados dos micro-testes

Ambiente: Godot **4.7.2** (instalado via winget), renderer **Compatibility (GLES3)**, NVIDIA GTX 750 Ti. Projeto em `game/`.

Rodar: `godot --path game` (F1/F2/F3 abrem os testes, F4 alterna pt-BR/en, Esc volta). Captura automática: `-- --test=N --shot=arquivo.png`.

## Fundação entregue
- `project.godot`: viewport 640x360, `stretch=viewport`, `aspect=expand`, `scale_mode=integer`, filtro Nearest, snap 2D a pixel, Compatibility.
- Autoloads: `I18n` (CSV em `game/locale/`, pt_BR + en, fallback pt_BR), `InputSetup` (teclado/mouse/controle), `UiTheme`.
- `AimInput` (contrato de mira), shaders de contorno 1px (sprite e CanvasGroup).

## Teste 3 — Grade de pixels (F3): OK
Viewport 640x360 a 1280x720 = escala 2,00x2,00; xadrez 1px e diagonal nítidos. Em janela 20:9 o viewport expande para 800x360.

## Teste 1 — Painel denso pt-BR (F1): legível, com ressalvas
- Em 640x360 (e 800x360) diálogo + tooltip de item com 14 linhas cabem e são **legíveis a 10 px**, acentos incluídos.
- Ressalvas: a fonte atual é a padrão do Godot sem antialias (provisória): serrilhado e sem negrito real. Para decidir a estratégia final falta testar uma **fonte pixel** desenhada para 8/16 px.
- Descoberta técnica: **`CanvasLayer` interrompe a herança de tema da Window**; cada raiz de UI deve atribuir `theme = UiTheme.theme`. E `default_font_size` não vale para Label/Button/RichTextLabel; o tamanho é definido por tipo em `UiTheme.set_font_size`.
- Decisão provisória: manter a UI no viewport 640x360 (mesma grade do mundo). Reavaliar com a fonte pixel.

## Teste 2 — CanvasGroup + contorno 1px (F2): OK
- Boneco composto de 5 camadas: contorno de 1 px **só no silhueta externa, sem linhas entre camadas**; sem artefatos em espelhamento (`scale.x = -1`) nem em posição subpixel.
- **CanvasGroup entrega o conteúdo via `screen_texture`, não via `TEXTURE`** → shader dedicado `outline_1px_group.gdshader` (o `outline_1px.gdshader` serve para sprite isolado).
- Girando (20°) aparecem os "mixels" esperados do viewport 640x360 (rotação em grade baixa): aceitável no estilo; evitar rotacionar o boneco inteiro, rotacionar só arma/projétil.
- Margem do CanvasGroup (`fit_margin`): só importa quando a arte encosta na borda da textura (ex.: asas 128x64). As camadas de teste tinham folga, então 0 e 4 ficaram iguais. Regra: `fit_margin >= 2`.

## Teste 1b — Pixelify Sans (OFL) em 8/10/12/16 px: reprovada para texto denso
- 8–12 px: formas irregulares (fonte variável, não alinhada à grade nesses tamanhos); **dígitos ambíguos** ("12" lê como "18", "1,05" como "1,08") — inaceitável para stats.
- 16 px: nítida, mas grande demais: o tooltip estoura a altura de 360 px e o diálogo corta.
- Decisão: manter a fonte padrão sem antialias a 10 px por enquanto (`UiTheme.USE_PIXEL_FONT=false`). Pixelify Sans pode servir só para títulos/HUD em 16 px. Arquivo e licença ficam em `game/assets/fonts/`.
- Próximo candidato: fonte desenhada para grade pequena (ex.: Jersey 10 ou Tiny5, ambas OFL), testada nos mesmos tamanhos.

## Teste 1c — Jersey 10 e Tiny5 (OFL): decisão de fonte
- **Tiny5 @ 10 px**: alinhada à grade, dígitos inequívocos ("84 (+12)", "1,05 (-0,10)"), ocupa o mesmo espaço da fonte padrão → **fonte do texto denso** (diálogo, tooltips, stats). Ressalva: o "%" fica estranho nesse tamanho.
- **Jersey 10 @ 16 px**: a mais nítida e com dígitos claros, mas alta: o tooltip de 14 linhas estoura os 360 px → **títulos, nome do herói, números de HUD e dano**. A 12 px fica pequena demais.
- Pixelify Sans: descartada para texto; reserva para títulos de menu.
- Decisão: `UiTheme.font_key = "tiny5"` por padrão (selecionável com `-- --font=jersey|tiny5|pixelify|default`). Estratégia de UI mantida: **mesma grade 640x360**, sem viewport de UI separado.
- Licenças OFL em `game/assets/fonts/OFL*.txt`.

## Pendências do M0
- Criar variante `title` do tema (Jersey 10 @ 16) para títulos/HUD quando a HUD for construída (M1).
- Fixar o `%` (ex.: trocar por ícone/spacing) se continuar ruim no jogo real.
- Decidir o que fazer com o import automático do `ui.csv` pelo editor (geramos traduções em runtime; excluir o CSV do import se atrapalhar a exportação).

## Fechamento do M0 (pendências)
- **Tema `title`**: `UiTheme.TITLE` (Jersey 10 @16, dourado) e `UiTheme.HUD` (idem, cor de texto) como `theme_type_variation` de `Label`, contorno 1px `#141013`. Demo no F1.
- **"%" em Tiny5 @10px**: confirmado em captura — lê como "×" (`11× (+3×)`). Em Jersey @16 o "%" é legível. Decisão: números/porcentagens do **HUD** em Jersey; no texto denso manter Tiny5 (o rótulo "Chance de crítico: 11%" dá contexto); reavaliar no jogo real.
- **Checagem i18n**: `tools/check_i18n.gd` (texto fixo em `.text=`, chaves inexistentes, placeholders pt_BR×en, en ausente; `--strict` no fechamento de marco). Validado com caso negativo.
- **Manifesto OTA**: `docs/OTA_MANIFEST.md` (v1).
- **Câmera**: `PixelCamera` suaviza em float e aplica `global_position` inteiro; lookahead, deadzone, limites, tremor em passos inteiros. Teste F5 (`--test=5 --auto`).
- Nota: após adicionar `class_name` novo, rodar uma vez `godot --headless --path game --import` (ou abrir o editor) para atualizar o cache de classes.

## Correções pós-teste do dono
- **Escala**: em 2560x1369 deu 3,80 (o `integer` com `aspect=expand` é ignorado no 4.7). Agora `ScreenScaler` calcula a escala inteira e a largura lógica (640–800); resultado 800x360 @ 3,00 com barras. Mobile segue fracionário.
- **Fonte**: Tiny5 @10 reprovada. Corpo/tooltip/menus/HUD = Jersey 10 @16 (já no projeto, OFL; sem download). Tiny5 fica disponível só via `-- --font=tiny5`.
- **WASD no F5**: o teste lia `ui_*` (só setas); passou a ler `move_*` (A/D/W/S + setas + analógico).
- **F1**: a 16px dialogo e tooltip não cabem juntos; vistas alternadas com Tab (`--view=tooltip` para captura).
