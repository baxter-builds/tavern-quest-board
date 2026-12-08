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
- Live on Onyx: the board page renders on-chain state (2 adventurers,
  quest #1 completed with 40 pts paid, quest #2 open at 25 pts) —
  verified by loading the realm URL on 2026-12-08.

## Deployment history (resolved)

The Onyx faucet requires a captcha, and the first deployer key's password
was not recorded, so deployment moved to a fresh key
(`questboard-deploy`, address `g1lvpktpk3zffvqe40hp4xdf872p58r6uy8n9947`).
After faucet funding, `addpkg` succeeded (tx above) and the board was
seeded on-chain. To redeploy from scratch: fund a key via
https://faucet.gno.land (Onyx Faucet), then run `./deploy.sh` (start
`rpcshim` first if direct RPC access fails TLS in your environment).

## Remaining before submission

1. Record the demo video using `DEMO-SCRIPT.md` against the live realm.
2. Submit on DoraHacks before **2026-12-18 01:00 UTC (08:00 WIB)**:
   deployment link, public repo link, README, demo video, short
   description (draft in `SUBMISSION-DORAHACKS.md`). Winners complete KYC
   before payout (deadline Dec 22 per organizer terms).
