# Monowei · assinatura

A página `monowei.com/branding`: a assinatura MONOWEI 物為 em arquivos vetoriais (SVG, PDF) e PNG, para baixar.

- `site/`: o que vai ao ar. Caddy num contêiner (`site/Dockerfile`), servido pelo EasyPanel da VPS Monowei, serviço `monowei-branding`.
  - `/branding/` é a página; o resto do `monowei.com` redireciona (302) para o `monowei.com.br`.
  - `/api/health` devolve `started_at` (congelado no boot), `uptime_seconds` e `uptime_human`, com `Cache-Control: no-store`. É por ele que se confirma que um deploy subiu.
- `gerar/`: regera os arquivos de `site/branding/arquivos` a partir das medidas da assinatura do app Tianming (`Assinatura.swift`), com MONOWEI em Outfit Light e 物為 em Noto Sans SC Light. Os arquivos são contornos: não dependem de fonte instalada.
  - A Noto Sans SC não vai no repositório (17 MB). Para regerar, baixe `NotoSansSC[wght].ttf` de `github.com/google/fonts/tree/main/ofl/notosanssc` para `fontes/NotoSansSC-VF.ttf`.

Fontes: Outfit e Noto Sans SC, as duas sob a SIL Open Font License.
