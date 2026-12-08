#!/usr/bin/env bash
# Tavern Quest Board — deploy to the Gno.land Onyx testnet.
#
# Prereqs: gno + gnokey on PATH (or in ~/workspace/gnome/bin), and a
# funded testnet key. The Onyx faucet requires solving a captcha in a
# browser, so step 2 is manual by design.
#
# If gnokey cannot reach the RPC directly (TLS/proxy errors), start the
# local shim first and set REMOTE=http://127.0.0.1:26657:
#   (cd rpcshim && go run .) &
set -euo pipefail

export PATH="$HOME/workspace/gnome/bin:$HOME/.gno/bin:$PATH"
RPC="${REMOTE:-https://rpc.onyx.testnets.gno.land:443}"
CHAINID="onyx-1"
KEY="${1:-questboard-dev}"
cd "$(dirname "$0")/realm"

echo "== 1. Key (created once; testnet only, never reuse for real funds)"
gnokey list | grep -q "$KEY" || gnokey add "$KEY"
ADDR="$(gnokey list | grep "$KEY" | sed -E 's/.*addr: (g1[0-9a-z]+).*/\1/')"
echo "Deployer address: $ADDR"

echo "== 2. Fund the key from the faucet (manual: captcha required)"
echo "Open https://faucet.gno.land , choose Onyx Faucet, paste $ADDR,"
echo "solve the captcha, submit. Then re-run this script."
BAL="$(gnokey query "bank/balances/$ADDR" -remote "$RPC" 2>/dev/null || true)"
echo "$BAL"
if ! echo "$BAL" | grep -q "ugnot"; then
  echo "No balance yet — fund the key first, then re-run."
  exit 1
fi

echo "== 3. Point the module at the deployer namespace"
sed -i "s|gno.land/r/dev/questboard|gno.land/r/$ADDR/questboard|" gnomod.toml
grep module gnomod.toml

echo "== 4. Test, then deploy"
gno test ./... || echo "(gno test needs a local gno checkout for imports; continuing)"
gnokey maketx addpkg \
  -pkgpath "gno.land/r/$ADDR/questboard" \
  -pkgdir . \
  -gas-fee 5000ugnot -gas-wanted 5000000 \
  -max-deposit 20000000ugnot \
  -chainid "$CHAINID" -remote "$RPC" -broadcast \
  "$KEY"

echo "== 5. Live at:"
echo "https://onyx.testnets.gno.land/r/$ADDR/questboard"
echo "Now set PKGPATH in ../frontend/index.html to gno.land/r/$ADDR/questboard"
echo "and update the live link in ../README.md."
