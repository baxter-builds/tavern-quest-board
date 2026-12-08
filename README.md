# Tavern Quest Board

An on-chain quest board for Gno.land: post a quest, escrow points, and let
another adventurer earn them. Join free, claim work, submit proof, get paid
on approval — then climb the leaderboard.

Built for the **Gnome Tavern Hackathon** (Gno.land × DoraHacks).

- **Live realm (Onyx testnet):** https://onyx.testnets.gno.land/r/g1lvpktpk3zffvqe40hp4xdf872p58r6uy8n9947/questboard
  (deployed 2026-12-08, tx `YSEHzHJBIxDMcrfb8r3+W0bgUci+8g0v7G/R2oVjtak=`, height 1706323; seeded with 2 quests, one full loop completed on-chain)
- **Network:** Onyx testnet, chain ID `onyx-1`, RPC `https://rpc.onyx.testnets.gno.land:443`
- **Explorer:** https://onyx.testnets.gno.land

## What it does

The realm (`realm/questboard.gno`) is a complete quest economy in pure Gno:

| Function | What happens |
|---|---|
| `Join(name)` | Register with a unique tavern name; receive 100 points |
| `PostQuest(title, desc, reward, durationBlocks)` | Escrow `reward` points from your balance; opens a quest with a block deadline |
| `ClaimQuest(id)` | Take an open quest (never your own) |
| `SubmitProof(id, proof)` | Hunter submits a link or short proof text |
| `ApproveQuest(id)` | Poster pays the escrowed reward; hunter gains reputation |
| `RejectQuest(id)` | Send it back for another try; after 3 rejections the quest reopens |
| `CancelQuest(id)` | Poster refunds an unclaimed quest |
| `ExpireQuest(id)` | Anyone refunds a quest past its deadline |

Points are an internal ledger — the realm holds no coins, so the full loop is
playable with zero funds. Points enter circulation only through the one-time
join grant and move only through completed work, which keeps the leaderboard
honest.

Every state change emits a chain event (`QuestPosted`, `QuestClaimed`,
`ProofSubmitted`, `QuestApproved`, …) for indexers.

### Pages (gnoweb `Render`)

- Board — open quests, in-progress quests, recent completions, with one-click
  action links into the gnoweb Actions tab
- `quest/<id>` — quest detail with contextual actions (claim / submit / approve)
- `leaderboard` — adventurers ranked by reputation, completions, points
- `adventurer/<addr>` — profile and quest history
- `help` — how the loop works

User text is sanitized before rendering (newlines flattened, `|` escaped,
`<` neutralized), and all inputs are length- and range-checked.

## Try it in 2 minutes

1. Open the live realm link above.
2. **Actions → Join** with any name (connect a wallet such as Adena, or use
   the pre-filled `gnokey` command the Actions tab shows).
3. **PostQuest** — e.g. title `Write a tavern song`, reward `40`, duration `1000`.
4. With a second account: **Join**, open the quest, **ClaimQuest**,
   **SubmitProof** with any link.
5. Back as the poster: **ApproveQuest**. Watch the hunter's balance and the
   leaderboard move.

Equivalent CLI flow:

```bash
RPC=https://rpc.onyx.testnets.gno.land:443
PKG=gno.land/r/<deployer>/questboard
COMMON="-chainid onyx-1 -remote $RPC -gas-fee 2000ugnot -gas-wanted 2000000 -broadcast"

gnokey maketx call $COMMON -pkgpath $PKG -func Join -args "Alice" alice
gnokey maketx call $COMMON -pkgpath $PKG -func PostQuest \
  -args "Write a tavern song" -args "Four verses, must mention the quest board." \
  -args 40 -args 1000 alice
gnokey maketx call $COMMON -pkgpath $PKG -func Join -args "Bob" bob
gnokey maketx call $COMMON -pkgpath $PKG -func ClaimQuest -args 1 bob
gnokey maketx call $COMMON -pkgpath $PKG -func SubmitProof -args 1 -args "https://example.com/song" bob
gnokey maketx call $COMMON -pkgpath $PKG -func ApproveQuest -args 1 alice
```

## Run locally

Prerequisites: the Gno toolchain v1.8.x (`gno`, `gnokey`, `gnodev`).

```bash
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh -s -- --version v1.8.0
export PATH="$HOME/.gno/bin:$PATH"

cd realm
gno fmt ./...
gno test ./...     # full quest loop, rejections, refunds, guards, render pages
gnodev .           # local chain + gnoweb at http://localhost:8888
```

Open http://localhost:8888 and click into `gno.land/r/dev/questboard`.

The static front-end in `frontend/index.html` reads the realm's `Render`
output straight from the Onyx RPC (`vm/qrender`) — open it in any browser
after setting `PKGPATH` to the deployed path.

## Deploy to Onyx testnet

```bash
./deploy.sh            # creates key, prints faucet steps, tests, deploys
```

The script: creates a testnet-only key, points you to
https://faucet.gno.land for test GNOT, rewrites the module path to your
address namespace (`gno.land/r/<your-g1-address>/questboard`), runs the
tests, and broadcasts `addpkg`. Packages activate a few seconds after
deployment; if a call fails immediately, wait and retry.

## Repository layout

```
tavern-quest-board/
├── realm/
│   ├── questboard.gno        # quest economy: join, post, claim, prove, approve
│   ├── render.gno            # gnoweb pages: board, quest, leaderboard, profile
│   ├── questboard_test.gno   # end-to-end loop + guard tests
│   └── gnomod.toml
├── frontend/
│   └── index.html            # static page reading Render via RPC qrender
├── deploy.sh                 # one-command Onyx deployment
├── DEMO-SCRIPT.md            # shot list for the demo video
└── README.md
```

## Design notes

- **No coin custody.** The points ledger keeps the demo safe and playable
  without funds; a GNOT-denominated mode is the natural mainnet extension.
- **Deterministic state.** Quests and adventurers live in slices with linear
  lookups — no map iteration anywhere near state transitions.
- **Deadlines by block height** (`runtime.ChainHeight()`), so expiry is
  enforced on-chain, not by a server clock.
- **Bounded everything:** name/title/description/proof length caps, reward
  and duration ranges, a 3-rejection cap before a quest reopens.
