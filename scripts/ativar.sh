#!/usr/bin/env bash
# Uso: ativar.sh <raiz> <versao | anterior>
set -euo pipefail
RAIZ="$1"; VERSAO="$2"
cd "$RAIZ"

if [ "$VERSAO" = "anterior" ]; then
  ATUAL="$(basename "$(readlink atual)")"
  VERSAO="$(ls versoes | sort | grep -B1 -x "$ATUAL" | head -n 1)"
  [ "$VERSAO" != "$ATUAL" ] || { echo "Não há versão anterior." >&2; exit 1; }
fi
[ -d "versoes/$VERSAO" ] || { echo "Versão não encontrada: $VERSAO" >&2; exit 1; }

ln -sfn "versoes/$VERSAO" atual.novo   # prepara o atalho ao lado
mv -T atual.novo atual                 # troca de uma vez só
echo "Versão ativa: $VERSAO"

# Guarda as 5 versões mais novas e nunca apaga a que está no ar.
ls versoes | sort -r | tail -n +6 | grep -vx "$VERSAO" | while read -r antiga; do
  rm -rf "versoes/${antiga:?}"
done || true
