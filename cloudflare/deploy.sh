#!/usr/bin/env bash
#   Deploys the COMMITTED site (index.html, 404.html, sitemap.xml, robots.txt, llms.txt,
#   assets/, ai-vietnam-cert/, iao/) to Cloudflare Workers. Thêm file gốc mới = thêm vào pathspec ở dòng git ls-files dưới đây.
#   bash cloudflare/deploy.sh           build + deploy both Workers
#   bash cloudflare/deploy.sh --check   build + validate the configs only (wrangler deploy --dry-run)
# Uncommitted edits are not deployed: commit first.
set -euo pipefail

cd "$(dirname "$0")/.."
site=cloudflare/.site

dirty=$(git status --porcelain --untracked-files=no -- index.html 404.html assets ai-vietnam-cert iao cloudflare)
[ -z "$dirty" ] || { echo "Uncommitted changes — commit them first:" >&2; echo "$dirty" >&2; exit 1; }

rm -rf "$site"
mkdir -p "$site"
git ls-files -z -- index.html 404.html sitemap.xml robots.txt llms.txt assets ai-vietnam-cert iao \
  | git -c core.autocrlf=false checkout-index -f -z --stdin --prefix="$site/"
cp cloudflare/_headers "$site/_headers"
echo "site: $(find "$site" -type f | wc -l) files in $site"

flag=()
[ "${1:-}" = "--check" ] && flag=(--dry-run)
wrangler deploy "${flag[@]}" -c cloudflare/wrangler.jsonc
wrangler deploy "${flag[@]}" -c cloudflare/wrangler.redirect.jsonc
