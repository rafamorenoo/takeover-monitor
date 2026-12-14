#!/usr/bin/env bash
# Monitor diario de posibles subdomain takeover. Usar solo sobre dominios autorizados.
set -euo pipefail
export PATH="$PATH:$HOME/go/bin"
cd "$(dirname "$(readlink -f "$0")")"

[[ -f .env ]] && source .env
: "${TELEGRAM_TOKEN:?Falta TELEGRAM_TOKEN en .env}"
: "${TELEGRAM_CHAT_ID:?Falta TELEGRAM_CHAT_ID en .env}"
[[ -s scope.txt ]] || { echo "scope.txt no existe o está vacío" >&2; exit 1; }
for c in subfinder nuclei curl flock; do
  command -v "$c" >/dev/null || { echo "Falta $c" >&2; exit 1; }
done

exec 9>.lock
flock -n 9 || exit 0

mkdir -p data
touch data/subdominios.txt data/avisados.txt
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

avisar() {
  curl -fsS "https://api.telegram.org/bot${TELEGRAM_TOKEN}/sendMessage" \
    --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
    --data-urlencode "text=$1" >/dev/null
}

# 1. Descubrir subdominios y acumularlos
subfinder -dL scope.txt -silent > "$tmp/hoy.txt"
sort -u data/subdominios.txt "$tmp/hoy.txt" > "$tmp/todos.txt"
cp "$tmp/todos.txt" data/subdominios.txt

# 2. Revisar todos: un subdominio antiguo también puede quedar huérfano
nuclei -l data/subdominios.txt -tags takeover -rate-limit 50 -silent > "$tmp/hallazgos.txt"

# 3. Avisar solo de lo que no se ha avisado antes
while IFS= read -r linea; do
  [[ -z "$linea" ]] && continue
  grep -qxF -- "$linea" data/avisados.txt && continue
  avisar "Posible subdomain takeover (verificar): $linea"
  echo "$linea" >> data/avisados.txt
  sleep 1
done < "$tmp/hallazgos.txt"
