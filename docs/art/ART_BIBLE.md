# ART BIBLE — v1.2

Referência: `style_reference.jpeg` (mockup de IA: alvo de estética, composição e HUD; **não** é especificação pixel-exata — contém "mixels").

## 1. Estética
Pixel art 16/32-bit moderno, vibrante e legível; fantasia clássica viva (não sombria/lavada). Semi-chibi (~2,5–3 cabeças), cabeça/elmo legível, armas/asas/pets com silhueta forte. Câmera 3/4 top-down, **2 direções (flip horizontal)**.

## 2. Grade de pixels e viewport
- **Viewport base 640x360 (16:9)**; `aspect=expand` até 20:9 (800x360 visíveis).
- Godot: `stretch mode = viewport`, `scale mode = integer` no desktop (fracionário permitido no mobile), filtro padrão `Nearest`, snap de transformações/vértices 2D a pixel, câmera com suavização + snap a pixel.
- **Sprite 64x64** (corpo ~56 px), **tile 32x32**, asas 128x64, projéteis 32x32, ícones 32/48.
- Mundo, HUD e VFX compartilham a mesma grade (um pixel = um pixel). Fontes (OFL, sem antialias, validadas no M0): **Tiny5 10 px** para texto denso; **Jersey 10 16 px** para títulos, nome do herói e números de HUD/dano; Pixelify Sans só como reserva de título (ilegível abaixo de 16 px).
- Touch: alvos ≥ 40 px virtuais; respeitar safe-area/notch.

## 3. Contorno e profundidade
| Elemento | Regra |
|---|---|
| Herói, monstros, pets, projéteis, ícones, molduras de UI | contorno sólido 1px `#141013` |
| Cenário com colisão (árvores, rochas, ruínas) | contorno **tonal** (escurecido da própria cor); nunca preto puro |
| Chão (grama, terra, lajes) | **sem contorno**; transições em degraus de pixel, sombras sutis |
| Sombra no chão | elipse escura semitransparente sob todo personagem/monstro/pet |
| Luz | principal de cima-esquerda |
Contorno automático da importação (Ateliê): só em sprite isolado ou no boneco composto, nunca camada a camada.

## 4. Paleta (guia; paleta final ~32 cores + UI curada no M0 em `palette.gpl`)
- Terra `#D8A158 #B97D3B #8E5B2B` · grama `#65A844 #3D7A35 #1E4427` · pedra `#8B9196 #5A6066 #383C42` · madeira `#7A4928 #4A2B18` · contorno `#141013`.
- UI: bronze/couro/madeira `#8C5E35 #4D311E`, painéis escuros translúcidos.
- **VFX/magia/glow**: saturados com **núcleo branco `#FFFFFF`** (ex.: `#5CEEFF → #1488FF`).
- Cenário: saturação média, natural e aconchegante; combate/VFX: alta luminosidade, para "saltar" do cenário.

## 5. Feedback de combate
- **Hit-flash**: silhueta do inimigo em `#FF2424` (shader).
- **Números flutuantes**: pixel font grossa, contorno 1–2px; normal vermelho/branco; `CRIT!` em `#FFD23F` + vermelho.
- **Arcos de golpe**: slash limpo com partículas quadradas. **Círculos rúnicos no chão** em elipse achatada (perspectiva 3/4).
- **Glow de equipamento (+N)**: cor do item, núcleo claro, intensidade crescente até +10; leve no inventário.

## 6. UI/HUD
Medieval rústico em pixel art: molduras `#141013`, bronze/couro/madeira, painéis escuros translúcidos.
- Topo-esq.: retrato (cabeça atual) + `LV.` + nome + barras HP (vermelha) e MP (azul) + fina barra de XP; atalhos **Inventário** e **Ateliê**.
- Topo-dir.: **minimapa circular** com moldura e névoa de exploração.
- Touch (depois): joystick circular translúcido embaixo à esquerda; ataque grande + 4 magias em arco embaixo à direita, com ícone de alto contraste e número de cooldown.

## 7. Bloco de estilo base dos prompts do Ateliê
```
modern 16/32-bit pixel art, vibrant fantasy, semi-chibi proportions (~2.5-3 heads),
3/4 top-down view, facing right, 1px solid dark outline (#141013), light from top-left,
limited palette (~32 colors), flat cel shading, no anti-aliasing, no gradients, no blur,
no text, no ground shadow (the game adds it), centered on a flat solid #FF00FF background,
64x64 canvas
```
+ lista de "não faça" por tipo. O pipeline do jogo corrige o que a IA ignorar (tamanho, fundo, paleta, contorno).

## 8. Silhuetas de referência na imagem
Herói com elmo de chifres e capa; pet voador; asas com glow ciano; monstro sombrio de olhos roxos; árvore-monstro; Ovo/Totem; ruínas de pedra com caverna; estrada de terra com borda de grama em degraus.
