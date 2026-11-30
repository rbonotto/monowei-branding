#!/bin/zsh
# Regera os arquivos da assinatura MONOWEI 物為 em site/branding/arquivos, com as medidas do Assinatura.swift do Tianming.
set -e
AQUI=${0:A:h}
LOGO=~/Ferramentas/tianming/app/entregas/logo
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
xcrun swiftc -O -parse-as-library -target arm64-apple-macos26.1 "$LOGO/Assinatura.swift" "$AQUI/exportar.swift" -o "$TMP/exportar"
rm -f "$AQUI/../site/branding/arquivos/"*
"$TMP/exportar" "$AQUI/../site/branding/arquivos" "$LOGO/Fontes/Outfit-Light.otf" "$AQUI/../fontes/NotoSansSC-VF.ttf" "$AQUI/../comparacao"
(cd "$AQUI/../site/branding/arquivos" && rm -f ../monowei-assinatura.zip ../monowei-tianming-arquivos.zip && zip -q -X ../monowei-assinatura.zip *)
