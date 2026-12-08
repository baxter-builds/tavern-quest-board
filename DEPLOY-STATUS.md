# Deployment status — Tavern Quest Board

**Status: DEPLOYED on Onyx (2026-12-08).** Realm live at
https://onyx.testnets.gno.land/r/g1lvpktpk3zffvqe40hp4xdf872p58r6uy8n9947/questboard
(tx `YSEHzHJBIxDMcrfb8r3+W0bgUci+8g0v7G/R2oVjtak=`, height 1706323).
Seeded on-chain: Innkeeper + Baxter the Hunter joined, quest #1 completed
(40 pts paid), quest #2 open (25 pts). Deployer key `questboard-deploy`
(credentials in `~/workspace/gnome/deployer-key.txt`, mode 600). The first
faucet key `questboard-dev` was abandoned (password not recorded).

## What is proven

- `gno test -v .` — 5/5 tests pass (full quest loop, rejection reopening,
  cancel refund, guard panics, render pages). Toolchain: Gno v1.8.0 built
  from the official source tarball.
- Local chain (`gnodev`) smoke test with two funded local accounts:
  Join(Alice) → PostQuest(40 pts) → Join(Bob) → ClaimQuest →
  SubmitProof → ApproveQuest all returned `OK!`. Rendered board shows
  "Bob earned 40 pts"; leaderboard shows Bob 140 pts / reputation 10,
  Alice 60 pts. Raw output: `SMOKE-TEST-LOCAL.md`.
- Onyx RPC is reachable from this machine through `rpcshim/`
  (gnokey's client ignores proxy env vars): balance query for the
  deployer returns successfully (empty = unfunded).
- `addpkg -simulate only` against Onyx fails only with
  `account g1t662wdk0scm8xxnasqrz93vwharrn8d85ph3s6 does not exist` —
  the package itself is not rejected; the account simply has no funds yet.

## The blocker

The Onyx faucet (`https://faucet.onyx.testnets.gno.land`, JSON-RPC method
`drip`) requires a captcha token: a direct request returns
`invalid captcha request`. Solving captchas is a human step, so funding
the deployer key needs one manual action:

1. Open https://faucet.gno.land → **Onyx Faucet**.
2. Paste the deployer address:
   `g1t662wdk0scm8xxnasqrz93vwharrn8d85ph3s6`
3. Solve the captcha and submit. One request is enough for deploy + calls.

The deployer key `questboard-dev` already exists in the local keybase
(`~/.config/gno`); its module path is already set to
`gno.land/r/g1t662wdk0scm8xxnasqrz93vwharrn8d85ph3s6/questboard`.

## Deploy (after funding)

```bash
# from this repo root; start the shim if direct RPC access fails TLS:
(cd rpcshim && go run . -listen 127.0.0.1:26658) &
REMOTE=http://127.0.0.1:26658 ./deploy.sh
```

Expected result: `addpkg` OK with a TX hash, then the realm is live at
https://onyx.testnets.gno.land/r/g1t662wdk0scm8xxnasqrz93vwharrn8d85ph3s6/questboard
(packages activate a few seconds after deployment).

## After deployment

1. Set `PKGPATH` in `frontend/index.html` to
   `gno.land/r/g1t662wdk0scm8xxnasqrz93vwharrn8d85ph3s6/questboard`.
2. Seed the board so it does not look empty (two accounts, ~6 calls):
   Join + 2–3 PostQuest as Alice, one full claim→approve loop as Bob.
   Commands are in the README ("Try it in 2 minutes").
3. Record the demo video using `DEMO-SCRIPT.md`.
4. Submit on DoraHacks before **2026-12-18 01:00 UTC (08:00 WIB)**:
   deployment link, public repo link, README, demo video, short description.
   Winners complete KYC before payout (deadline Dec 22 per organizer terms).
