# Formato do manifesto OTA (v1)

Status: **só documentado no M0** (implementação do launcher: M6, ver GAME_PLAN §OTA). Serve para que
a separação `res://` (jogo, atualizável) / `user://` (saves, criações) já nasça compatível.

## Visão geral
1. O launcher (cena mínima embutida no APK, nunca atualizada por OTA) baixa `manifest.json` do servidor.
2. Compara `game_version` do manifesto com a do pacote local (`user://ota/current.json`).
3. Se maior: baixa `.pck` para `user://ota/staging/`, confere `size` e `sha256`; só então promove a
   `user://ota/<version>/game.pck` e atualiza `current.json`.
4. Carrega com `ProjectSettings.load_resource_pack(path, true)` (replace_files = true) e troca para a cena principal.
5. Qualquer falha (rede, hash, carga) → mantém/usa o **último pacote bom** (`previous` em `current.json`); sem pacote bom, usa o `res://` embutido no APK.

Saves e criações do jogador vivem em `user://saves/` e `user://creations/` e **nunca** são tocados pelo OTA.

## `manifest.json`
```json
{
  "schema": 1,
  "game_version": "0.3.2",
  "build": 57,
  "min_apk_version": "0.3.0",
  "save_version": 4,
  "released_at": "2026-12-01T18:30:00Z",
  "channel": "stable",
  "packages": [
    {
      "id": "game",
      "file": "game-0.3.2.pck",
      "url": "http://192.168.0.10:8080/game-0.3.2.pck",
      "size": 18349211,
      "sha256": "9f2c...64 hex...",
      "required": true
    }
  ],
  "notes": { "pt_BR": "Novo monstro e ajustes de dash.", "en": "New monster and dash tweaks." }
}
```

| Campo | Tipo | Regra |
|---|---|---|
| `schema` | int | Versão do formato. Launcher recusa `schema` maior que o que conhece (e segue com o pacote atual). |
| `game_version` | string semver | Versão do conteúdo em `res://`. Comparada numericamente (major.minor.patch). |
| `build` | int | Contador crescente; desempate e diagnóstico. |
| `min_apk_version` | string semver | Se o APK instalado for menor, o OTA é ignorado e o launcher avisa que precisa de novo APK (mudança nativa). |
| `save_version` | int | Versão do formato de save que este pacote espera; o jogo migra saves antigos ao carregar (nunca o launcher). |
| `released_at` | string ISO-8601 UTC | Informativo. |
| `channel` | string | `stable` ou `dev`; o launcher só aceita o canal configurado. |
| `packages[]` | array | Normalmente 1 `.pck`; permite pacotes extras (ex.: `art`, `audio`) no futuro. |
| `packages[].id` | string | Nome lógico; chave do cache em `user://ota/`. |
| `packages[].file` | string | Nome do arquivo (sem caminho; o launcher nunca grava fora de `user://ota/`). |
| `packages[].url` | string | Absoluta, ou relativa à URL do manifesto. |
| `packages[].size` | int bytes | Conferido antes do hash (descarta download truncado). |
| `packages[].sha256` | string hex | Obrigatório; pacote só é carregado se bater. |
| `packages[].required` | bool | `false` = pacote opcional, falha não impede de jogar. |
| `notes` | objeto locale→texto | Opcional; mostrado na tela de atualização. |

## Estado local: `user://ota/current.json`
```json
{ "game_version": "0.3.2", "path": "user://ota/0.3.2/game.pck", "sha256": "…", "previous": "user://ota/0.3.1/game.pck" }
```
Mantém no máximo 2 versões em disco (atual + anterior); as demais são apagadas após carga bem-sucedida.

## Regras de segurança/robustez
- Download só com consentimento do jogador (ou configuração explícita); servidor é o PC do dono na rede local/VPN.
- Hash e tamanho verificados **antes** de mover para o destino final; escrita em `staging/` + rename atômico.
- Nunca gravar em `res://`. O pacote é montado por cima via `load_resource_pack`.
- Flag `ota_enabled` (config do build) desliga o launcher para builds de loja.
- `tools/publish_update` (M6) exporta o `.pck`, calcula `size`/`sha256`, gera o `manifest.json` e publica com um comando.
