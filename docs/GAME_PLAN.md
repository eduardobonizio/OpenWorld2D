# GAME PLAN — v1.2

> Fonte única de verdade do projeto. Direção visual detalhada: [`art/ART_BIBLE.md`](art/ART_BIBLE.md). Referência: `art/style_reference.jpeg`.

## 1. Visão
RPG de ação 2D, mundo aberto, combate em tempo real com movimentação livre (controles estilo Mobile Legends no celular). Single-player offline, projeto pessoal (Android + PC). Build livre, **sem árvore de classes** (battle priest, arqueiro mágico etc. emergem de arma + atributos + magias).

**Diferencial:** o jogador **cria** itens, skins, monstros, magias, projéteis e pets com IA externa: compra um Pergaminho de Criação, copia um prompt profissional, gera a imagem em qualquer IA, anexa no jogo e o conteúdo passa a existir. **O jogador define só visual, nome e sabor; os números vêm do jogo** (balanceamento garantido).

**Exploração sem quests e sem tutorial**: o jogador aprende explorando e conversando com NPCs (rumores). Sem setas de objetivo.

## 2. Tecnologia
- **Godot 4.x (GDScript)**, versão fixada por projeto (M0 validado em **4.7.2**; mínimo 4.3). **Renderer Compatibility (GLES3)**.
- Mapas com **`TileMapLayer`** (nunca o `TileMap` depreciado). Y-sort para profundidade.
- **Data-driven**: itens, monstros, magias, NPCs, lojas, zonas em JSON/Resources (`game/data/`). Conteúdo novo = arquivo novo.
- Separação estrita **`res://`** (jogo, atualizável) × **`user://`** (saves, criações do jogador).
- **i18n**: zero texto fixo; tudo por chaves (CSV em `game/locale/`). pt-BR é o idioma de trabalho; **inglês preenchido em lote ao fechar cada marco** (completo até o M3), com fallback para a chave. Script de checagem de texto fixo.
- **Entrada**: Input Map único (teclado+mouse, **controle/gamepad desde o M0**, touch depois). **Contrato de mira único** `AimInput { origin, direction, target_point, locked_entity }` consumido por todas as magias/armas.
- Pastas: `game/` (projeto Godot), `docs/`, `tools/` (validação, balance, publicação de updates).

## 3. Plataformas e distribuição
- **Primeiras versões: só Windows (desktop)**, com controle. Build Android/APK quando o jogo estiver num ponto adequado.
- **Atualização OTA do APK (sem reinstalar)**, depois do M3: servidor no seu PC serve `manifest.json` (versão, hash, tamanho) + pacotes `.pck`; o APK tem um launcher que baixa/verifica/carrega com `ProjectSettings.load_resource_pack()` (fallback ao último pacote bom). Só mudanças nativas exigem novo APK. `tools/publish_update` exporta e publica com 1 comando. Saves nunca são afetados (`save_version` + migração).
- **No M0** só: separação `res://`/`user://` e o formato do manifesto documentado.
- Play Store: meta distante, fora do roadmap; atualizações viriam pela loja (launcher OTA desligado por flag).

## 4. Direção visual (resumo; detalhes na Art Bible)
- Pixel art 16/32-bit moderno e vibrante, semi-chibi (~2,5–3 cabeças), câmera 3/4 top-down, **2 direções (flip horizontal)**.
- **Viewport base 640x360** (expand até 20:9), `stretch=viewport`, filtro Nearest, **sprite 64x64, tile 32x32**; mundo, HUD e VFX na mesma grade de pixels.
- Entidades com contorno 1px `#141013`; cenário com contorno tonal (nunca preto); chão sem contorno; sombra elíptica sob personagens; luz de cima-esquerda.

## 5. Personagem e equipamento
- Corpo por **presets + customização** (cabelo/cores); corpo 100% importado só no futuro.
- **Slots (stats/inventário)**: cabeça, peitoral, calça, bota, luva, capa, anel E, anel D, colar, **asas**, **pet**, arma, off-hand.
- **Camadas visuais no boneco** (criáveis): Arma/Off-hand, Cabeça, Traje (peitoral+calça), Capa, Asas, Pet. Luvas, botas, anéis e colar aparecem como **acentos automáticos** (tinta/brilho da cor do item); camadas separadas podem ser adicionadas depois.
- Armas: espada, arco, cajado, adaga, martelo, lança (+ escudo, mangual, foice, grimório depois). Armaduras por arquétipo (pesada/média/leve/tecido). Armas de longo alcance usam **projétil** (flecha, etc.), também criável.
- **Atributos/stats**: FOR, AGI, VIT, INT, vel. de ataque, cast time, defesa, ataque, crítico, spell power (+ cura e vel. de movimento depois). Pontos livres por nível.
- **Raridade**: Comum, Incomum, Raro, Épico, Lendário (orçamento de stats, afixos, teto de nível). **Pergaminhos Lendários só dropam de boss e não são vendidos por gold** (Épico a definir); Comum→Raro comprável.

## 6. Progressão
- **XP de item (híbrido)**: ganha por uso em caça; monstros muito fracos dão XP reduzido (anti-farm); drops "essência" aceleram; itens de nível baixo têm bônus de catch-up. Stats sobem por nível e, em marcos, o item ganha 1 **afixo** sorteado por raridade (com reroll pago).
- **Forja (aprimoramento +0 a +10)**: cada +N aumenta stats e o **glow** (cor derivada do sprite/elemento; no mapa e leve no inventário; máximo em +10, estilo MU). +1 a +5 sempre sucesso; +6 a +10 podem falhar (perde materiais/gold e o item cai 1 nível; nunca destruído). Custo: gold + pedras de forja.
- **Magias** têm nível e XP próprios. Em marcos (5/10/15…) oferecem **2 cards** de modificador (pool amplo com raridade: +vel. ataque, dano em área, +spell power, buff de velocidade, perfura, ricochete…). **Reroll** pago (custo cresce a cada reroll naquele marco). **Reset** apaga os modificadores mas **preserva nível/XP**; o jogador reescolhe os marcos já alcançados (custo em gold).
- **Pets**: sobem de nível; coletam loot próximo e dão bônus passivos (sem combate direto).
- **Morte leve**: respawn na cidade, perde parte do ouro.
- Balanceamento por orçamento: `budget = f(nível, raridade, slot, tipo)`; simulação em `tools/` (ex.: nv 1→5 em ~15 min).

## 7. Combate
- Fluido e sem travas: cancelamento de ataque em movimento, input buffer, **dash com i-frames**, **teleporte/blink**, hit-stop, knockback, screen shake leve, números de dano.
- **Templates de magia**: projétil · perfurante · leque/rajada · investida em linha (1 alvo) · AoE ao redor · **teleporte no meio dos inimigos + AoE** · área no chão/DoT · cone · raio · corrente · buff/cura/escudo · invocação · flecha que atinge todos no alcance. Modificadores (cards) alteram o comportamento.
- Mira: auto-alvo no mais próximo + mira manual (mouse/analógico direito/arraste); indicadores de área.
- **Identidade de movimento por arma**: adaga (dash curto duplo), espada (golpe com avanço), lança (estocada/alcance), martelo (salto com impacto), arco (recuo atirando, flecha carregada), cajado (blink).
- Tempos de startup/recuperação em `data/` (ajuste sem recompilar).
- Magias e projéteis têm slots visuais criáveis: `cast`, `projectile`, `impact/area` (sprite estático animado por código; spritesheet curto opcional).

## 8. Ateliê (criação por IA)
- **Pergaminho de Criação** por tipo (item, skin, monstro, magia, projétil, pet, asas), por raridade. Galeria com **slots limitados** (crescem com progressão e 1ª vitória em bosses).
- Tela: [Copiar prompt] + campos (ex.: monstro → cabeça, corpo, cor, estilo) + [Anexar arquivo] + preview + **micro-editor de encaixe** (offset X/Y, escala 80–120%, espelhar, pivô) + nome.
- **Prompt universal** (qualquer IA): papel da IA, estilo base, formato (64x64; asas 128x64; projétil 32x32), fundo sólido **#FF00FF**, campos, lista de "não faça". Templates em `docs/prompts/` (pt-BR/en). Bloco de estilo base na Art Bible.
- **Pipeline de importação**: flood-fill do fundo a partir dos 4 cantos (tolerância ajustável, trata falso quadriculado) → recorte/redimensionamento nearest → quantização para a paleta → contorno 1px automático (só em sprite isolado ou no boneco composto, nunca por camada) → preview. Futuro: lote 2x2.
- **Monstros**: 1 sprite + animação procedural (opcional spritesheet de 4 frames); **arquétipo** define IA; stats escalam com a zona.
- **Colocar monstro no mapa**: **Ovo/Totem de invocação** usado numa zona o adiciona ao pool de spawn (limite de slots por zona); gera **Essência nomeada**. Futuro: Chefe Errante corrompido e boss criado pelo jogador.
- **Transmog**: qualquer visual da Galeria sobre qualquer item do mesmo slot (visual separado de stats). **Ascensão de raridade** (pergaminho superior mantendo sprite e XP) depois do transmog.
- **Armazenamento**: PNG indexado normalizado em `user://creations/<tipo>/<id>.png` + `creations_index.json` (id, tipo, nome, hash, versão do template, cor do glow, frames); ícones pré-gerados; atlas por categoria; carregamento sob demanda com cache LRU; limites de tamanho/frames; placeholder se corrompido.

## 9. Mundo
- Tileset: árvores, vegetação, água, rochas; **caminhos de terra** (vilas) e **pavimentados** (cidades desenvolvidas); autotile.
- **Minimapa circular** com névoa de exploração; mapa do mundo; placas diegéticas nas estradas; **Bestiário/Diário passivo** (monstros, zonas, drops vistos).
- **Mundo vivo**: criaturas **passivas** perto das cidades (galinhas, coelhos, veados…), **neutras** e **agressivas** nas zonas de caça; NPCs com rotina; comportamento de monstros (patrulha, fuga, grupo, território); ciclo dia/noite e clima; eventos dinâmicos (invasões, chefes errantes, mercador viajante).
- **Bosses**: fases/padrões telegrafados; dão pergaminhos raros e slots extras da Galeria na 1ª vitória.
- **Masmorras**: salas modulares pré-desenhadas combinadas aleatoriamente + boss final.
- **Mapas**: feitos no editor TileMapLayer do Godot (adicionados a pedido); editor próprio no M6.

## 10. NPCs e UI
- Interação: aproximar → botão de ação → menu (Conversar/Rumores, Comprar, Vender, Serviço). Lojas em `data/shops/*.json`; NPCs compram drops por valor fixo (principal fonte de gold).
- **Cidade final**: Ferreiro (armas, pedras, Forja), Armeiro, Escriba (Ateliê), Mestre das Magias (cards/reset), Alquimista, Caçador, Tratador, Banqueiro, Taverneiro, Guarda/Ancião, Mercador viajante + cidadãos.
- **UI**: inventário em abas com paper-doll ao vivo; borda por raridade e halo de glow suave; **tooltip** com stats base × bônus, +N, nível/XP, comparação verde/vermelho; tela de Status; Magias; Mapa; Configurações (idioma, vídeo/FPS, efeitos, áudio, remap, texto). 100% navegável por controle.

## 11. Performance
- Metas: 60 FPS desktop; celular 60 (ou 30 em modo economia).
- Pooling (projéteis, números, partículas), culling, entidades distantes dormem, IA em tick reduzido (~10 Hz), física simples, atlas/batching, glow barato (sem blur em tela cheia), pausa em menus, modo economia (30 FPS, efeitos reduzidos). Teste de stress em `tools/`.

## 12. Roadmap
| Marco | Conteúdo |
|---|---|
| **M0 Fundação (desktop)** | Projeto Godot 4.3+ (Compatibility), pastas, viewport 640x360 pixel-perfect, i18n por chaves, Input Map (teclado/mouse/controle), contrato de mira, `res://`×`user://`, câmera, `docs/ART_BIBLE`. **Micro-testes**: (1) painel denso de diálogo/tooltip pt-BR legível em 640x360; (2) `CanvasGroup` + shader de contorno 1px no Compatibility com paper-doll composto. |
| **M1 Game Feel + mini-cidade** | Foco no combate: movimento, dash com i-frames, hit-stop, knockback, câmera, feedback de dano, 2 armas; 1 zona com 3 monstros (passivos perto, agressivos longe); drops; inventário básico; paper-doll reduzido; save/load; **3 NPCs**: Ferreiro/loja, Guarda/rumores, Escriba (teaser). |
| **Spike do Ateliê** | Cena isolada validando o pipeline de importação com imagens reais e imperfeitas de IAs (fundo falso, tamanho errado, borda cortada, mixels). |
| **M2 Progressão** | Stats, level, XP de itens/magias, cards de magia, Bestiário/Diário, simulação de balance, demais NPCs. |
| **M3 Ateliê** | Pergaminho de item (capacete) → prompt → importação → equipar; depois demais camadas, projéteis, magias, monstros, pets, transmog; inglês completo. |
| **M4 Aventura** | Raridades completas, primeiro boss, primeira masmorra, mais zonas, Forja +10. |
| **M5 Mundo vivo** | Rotinas, dia/noite, clima, eventos dinâmicos. |
| **M6 Ferramentas e polimento** | Editor de mapas, build Android + OTA, otimização. |

## 12b. Status (atualizado ao fim do M0)
- **M0 concluído** (ver `M0_RESULTS.md`): fonte de texto denso = Tiny5 10px; títulos/HUD = Jersey 10 16px; UI na mesma grade 640x360.
- Pendências herdadas: paleta final, tema `title`, checagem de texto fixo, manifesto OTA documentado, câmera com snap a pixel.
- **Próximo: M1.**

## 13. Verificação por marco
Rodar no Godot (PC) em 16:9 e 20:9; teclado/mouse/controle; checklist manual; scripts de validação de JSON/i18n e do pipeline de importação (imagens "ruins" de teste); simulação de balance.
