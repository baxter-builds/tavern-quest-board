# DoraHacks Submission Draft — Gnome Tavern Hackathon

**Project:** Tavern Quest Board
**Live deployment (Onyx testnet):** https://onyx.testnets.gno.land/r/g1lvpktpk3zffvqe40hp4xdf872p58r6uy8n9947/questboard
**Deploy tx:** YSEHzHJBIxDMcrfb8r3+W0bgUci+8g0v7G/R2oVjtak= (height 1706323)
**GitHub repo:** https://github.com/baxter-builds/tavern-quest-board
**Demo video:** https://youtu.be/qthYHe0p1sI
**Team X:** https://x.com/DRamahdani79071
**Deadline:** 2026-12-18 01:00 UTC (08:00 WIB). Winners complete KYC before payout (organizer deadline Dec 22).

## One-liner
An on-chain quest board for Gno.land where posting a quest escrows points, another adventurer earns them by submitting proof, and approval pays them out — with a public leaderboard that cannot be gamed by printing points.

## Description (paste-ready)

**The problem.** Community work — writing, testing, helping newcomers — usually runs on trust and spreadsheets. Rewards are promised in chat, proof is scattered, and leaderboards are whatever an admin typed last.

**What we built.** Tavern Quest Board is a complete quest economy written in pure Gno and deployed live on the Onyx testnet:

- **Join** with a unique tavern name and receive 100 points.
- **PostQuest** escrows your reward points on-chain and opens a quest with a block-height deadline.
- **ClaimQuest** lets another adventurer take the work (never your own quest).
- **SubmitProof** attaches a link or short proof text.
- **ApproveQuest** pays the escrowed reward and adds reputation; **RejectQuest** sends it back (after 3 rejections the quest reopens); **CancelQuest** and **ExpireQuest** refund safely.
- Rendered gnoweb pages: board, quest detail, leaderboard, adventurer profiles, help — plus a static front-end reading the same realm via RPC.
- Every state change emits a chain event (`QuestPosted`, `QuestClaimed`, `ProofSubmitted`, `QuestApproved`, …) for indexers.

**Why it is honest by construction.** Points enter circulation only through the one-time join grant and move only through completed, approved work. The realm holds no coins, so the full loop is playable with zero funds and zero custody risk — a GNOT-denominated mode is the natural mainnet extension. Deadlines are block heights enforced on-chain, not a server clock. All inputs are length- and range-checked, and user text is sanitized before rendering.

**Proven, not promised.** 5/5 Gno tests pass (full loop, rejection reopening, cancel refund, guard panics, render pages). A two-account smoke test ran the complete Join → Post → Claim → Proof → Approve loop locally, and the live Onyx board is seeded with real activity: quest #1 completed (40 pts paid to Baxter the Hunter), quest #2 open (25 pts).

## Try it in 2 minutes
1. Open the live realm link above.
2. Actions → Join with any name.
3. PostQuest: title "Write a tavern song", reward 40, duration 1000.
4. With a second account: Join, open the quest, ClaimQuest, SubmitProof with any link.
5. Back as poster: ApproveQuest. Watch the hunter's balance and the leaderboard move.

## Remaining steps before submit (owner: team)
1. Push `~/workspace/gnome/tavern-quest-board` to a public GitHub repo; paste URL above. (Exclude `rpcshim` build artifacts if desired; keep realm/, frontend/, README, DEMO-SCRIPT.)
2. Record the demo video from DEMO-SCRIPT.md against the live realm; paste URL.
3. Create DoraHacks account, register for Gnome Tavern, submit before 2026-12-18 01:00 UTC.
4. If selected as winner: complete KYC before the organizer's Dec 22 payout deadline.
