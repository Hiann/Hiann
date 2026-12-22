#!/usr/bin/env bash
# Envia o build para uma pasta nova e só então troca o site de versão.
set -euo pipefail

SERVIDOR="${SERVIDOR:?defina SERVIDOR, ex.: deploy@cliente.com.br}"
RAIZ="${RAIZ:-/home/deploy/site}"
SITE="${SITE:?defina SITE, ex.: https://cliente.com.br}"
VERSAO="$(date +%Y-%m-%d_%H%M%S)"

ssh "$SERVIDOR" "mkdir -p '$RAIZ/versoes/$VERSAO'"
rsync -az dist/ "$SERVIDOR:$RAIZ/versoes/$VERSAO/"
ssh "$SERVIDOR" "bash -s -- '$RAIZ' '$VERSAO'" < scripts/ativar.sh

# O site novo responde? Se não, volta sozinho para a versão anterior.
if ! curl -fsS --retry 3 --max-time 10 -o /dev/null "$SITE"; then
  echo "O site não respondeu. Voltando para a versão anterior." >&2
  ssh "$SERVIDOR" "bash -s -- '$RAIZ' anterior" < scripts/ativar.sh
  exit 1
fi
echo "No ar: $VERSAO"
