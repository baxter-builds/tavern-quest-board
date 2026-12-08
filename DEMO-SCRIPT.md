# Demo video script — Tavern Quest Board (≤ 3 minutes)

Goal: show the full loop working on the live Onyx deployment, end to end,
with two accounts. Record the gnoweb pages; narrate in English.

## Shot list

1. **0:00–0:15 — Hook.** Open the live realm board page.
   "This is the Tavern Quest Board — an on-chain quest board on Gno.land.
   Post a quest, escrow points, and another adventurer earns them."
   Show the board counters (adventurers, quests, open now).

2. **0:15–0:40 — Join + post.** Actions tab → Join as `Alice`.
   Then PostQuest: title "Write a tavern song", reward 40, duration 1000.
   Point out Alice's balance dropping by the escrowed 40 on her profile page.

3. **0:40–1:20 — Claim + proof.** Switch account (Bob): Join, open quest #1,
   ClaimQuest, then SubmitProof with a link. Show the quest page status
   changing open → claimed → submitted, and the proof text on the quest page.

4. **1:20–1:50 — Approve + pay.** Back as Alice: ApproveQuest.
   Open Bob's profile: points 100 → 140, reputation 10, completed 1.
   Open the leaderboard: Bob ranked first.

5. **1:50–2:20 — Safety rails.** Quick cuts: Alice tries to claim her own
   quest (refused), a cancel refunds the poster, an expired quest refunds
   via ExpireQuest. Mention: "Deadlines are block heights, enforced on-chain."

6. **2:20–2:50 — Under the hood.** Show `questboard.gno` briefly (escrow
   deduction, event emission) and the passing test output (`gno test ./...`).
   Show the static front-end reading the same board via RPC.

7. **2:50–3:00 — Close.** Board page again.
   "Tavern Quest Board: real work, real escrow, public leaderboard —
   live on the Gno.land Onyx testnet. Link in the submission."

## Recording checklist

- [ ] Realm deployed; board seeded with 2–3 quests so it does not look empty
- [ ] Two funded testnet accounts ready (Alice, Bob) in Adena or gnokey
- [ ] Browser zoom ~110%, dark gnoweb theme, notifications off
- [ ] Test output captured in a terminal tab
- [ ] Final upload: DoraHacks submission fields (deployment link, repo, video)
