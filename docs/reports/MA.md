# Batch MA — Rewards Shown on the Map, and Trade In at the Peddler

Branch `feat/map-rewards-trades`, cut from `class-merge` (`e319673`). The brief: every ordinary fight carries one of three rewards, shown before
the heroes commit; and at the Peddler an ability or a rune can be traded for one of three of the same class.

## IN PLAIN WORDS

- **Every ordinary fight on the map shows what it pays**: a gold coin and *Gold*, a blue star and *Ability*, or a violet stone and *Rune*. Half pay
  gold, a quarter an ability pick, a quarter a rune pick. A fight that gives a pick pays no gold.
- **Two ordinary fights side by side at a fork never show the same reward.**
- **Trade In, at the Peddler**: give up one ability or rune a hero owns, pay, and choose one of three in its place. 50 gold, then 25 more for each trade
  the run has made.

## THE MAP, MEASURED BEFORE THE BUILD

4,000 maps a zone on the unchanged code, with one random route walked on each. The map depends on whether the zone is the run's first, second or
third, not on which of the four zones is drawn. Each cell is *on the map / met by a route*.

| | First zone | Second zone | Third zone |
|---|---|---|---|
| Ordinary fights | 17.8 / 6.3 | 17.8 / 6.3 | 17.8 / 6.3 |
| Elites | 6 / 2.2 | 6 / 2.2 | 6 / 2.2 |
| Peddlers | 5 / 1.7 | 5 / 1.7 | 5 / 1.7 |
| Events | 5 / 1.8 | 5 / 1.8 | 5 / 1.8 |
| Smiths | 6 / 2.1 | 6 / 2.0 | 6 / 2.0 |
| Mini-boss, zone boss | 1 and 1 | 1 and 1 | 1 and 1, then the end boss |
| Forks on a route | 7.0 (2 to 13) | 7.0 (2 to 13) | 7.0 (2 to 13) |
| Forks offering two or more ordinary fights | 1.6 (1 to 4) | 0.7 (0 to 4) | 0.7 (0 to 4) |

**An ordinary fight paid** 45 to 60 gold (52.5 on average), one random rune, and 15% of every hero's health.

**There are too few forks between ordinary fights for the rewards to be a choice by themselves.** In the second and third zones about half of all
routes meet no such fork at all. The one sure one is the run's first step, which offers three ordinary fights, so all three rewards. Most forks set one ordinary
fight beside another kind of stop (4.0 a route in the first zone, 5.4 in the others), and there the reward changes what the fight is worth against
an elite, a Peddler or an event. No stop and no fork was added.

## THE MAP, MEASURED AFTER

4,000 maps a zone again:

| | First zone | Second zone | Third zone |
|---|---|---|---|
| Gold / ability / rune | 49.8 / 25.1 / 25.1% | 49.8 / 25.1 / 25.1% | 49.8 / 25.1 / 25.1% |
| Forks of ordinary fights showing the same reward twice | 0 of 10,746 | 0 of 7,859 | 0 of 7,815 |
| A route meets: gold fights | 3.2 | 3.2 | 3.2 |
| A route meets: ability fights | 1.5 | 1.6 | 1.6 |
| A route meets: rune fights | 1.6 | 1.6 | 1.6 |

No single map stood more than half a fight off the mix on any reward, so the fork rule costs the mix nothing.

**What this does to the run, for playing with in mind**: a route's ordinary fights paid about 330 gold a zone and now pay about 167, while it gains about
three picks a zone on top of the elites'. That follows from the brief's figures; nothing was tuned.

## WHAT SHIPPED

| The brief says | Built as | Where |
|---|---|---|
| One reward a fight, set when the map is made | dealt last in map birth, saved with the map | `Run._assign_fight_rewards`, `FIGHT_REWARD_MIX` |
| 50 / 25 / 25, and forks differ whenever the map allows | the nearest whole counts among the deals where every fork differs; always possible, since a column holds three nodes at most | the same |
| Shown before the player commits | a badge above the node, and the hover's line in the brief's words | `scripts/reward_badge.gd`, `map_screen.REWARD_LINES` |
| Ability pick and rune pick as they are today | the heroes' pick an elite gives, and a rune cache's, on the same screen | `Run.award_fight_pick` |
| Elites, bosses, events, caches unchanged | untouched; an elite was fought to show it still pays gold and two picks | `check_ma` §2 |
| Give up one, choose one of three, same class, same hero | the party pick's own draw with three seats | `scripts/trade_in.gd` |
| 50 gold, 25 more each time, across the run | counted on the run and saved | `Run.trades_made` |
| The three seen only after paying, one must be taken | they wait on the run, saved as the gold goes; nothing closes the screen | `Run.pending_trade`, `scripts/trade_panel.gd` |
| What was given up goes back and is not among the three | the same, for an opening ability too | `TradeIn.opening_back` |
| At most one that needs what the heroes lack, labelled | the pick's own rule and label | `Run._draw_party_offer` |
| Fewer than three left: show them. None: say why before paying | the payment names the number; a piece with nothing left is greyed, its reason under it | `TradeIn.left`, `refusal` |
| Saved and loaded | save version 24; an older save opens with no trade made and its fights paying gold | `Run.SAVE_VERSION` |

**Not built as written**: a class's basic attack and Summon Companion cannot be traded (ruling 6).

## ON SCREEN

![The map](MA-screens/1-the-map.jpg)

The three rewards read apart without a hover: each has its own shape, colour and word. The run's first step always offers all three. The icons are
placeholders drawn in code.

![An ability fight won](MA-screens/2-an-ability-fight-won.jpg)

![What to give up](MA-screens/4-what-to-give-up.jpg)

![The three](MA-screens/5-the-three.jpg)

![A rune trade, one that needs a core](MA-screens/6-a-rune-trade.jpg)

The Peddler's screen, with the new button beside *Leave the Shop*, is `MA-screens/3-the-peddler.jpg`.

## VERIFICATION

- **A new gate, `check_ma`** (91 checks): the mix and the forks over 360 maps; every kind of fight fought and won for its pay; 80 trades of each
  hero's abilities and runes; the price; the oath; fewer than three left and none; the save, an unanswered trade and a version 23 save; and the Peddler's screen
  pressed through, the game reopened on the three.
- **Played in the running game** at 1920×1080, in a copy with its own save folder, so the Director's save was not touched: the map, an ability fight
  entered from its node and won, its pick on the map, an ability trade and a rune trade.
- **Controls**: seven rules broken one at a time in a scratch copy — no fork rule, gold paid beside a pick, the given one offered back, the fight's kit not
  told of the trade, the trade not saved, the oath not told, core runes let into the three. The gate went red on each, in the section that holds it.
- **Gates repaired, none for a fault in the game**: `check_event_oath_stone` pinned the save version at 23; `check_ek`, `check_is` and `check_lq` list
  by hand which screens show card text and which keys a save holds, and the trade joined their lists; `test_batch_bw` drew a missed blow on its seeded
  dice, because the map now draws more of them, and that blow is now made certain, as the one before it already was.
  `check_ridge_watch` met an item with no pouch slot on the same moved dice, which waits to be placed; it looked for it under a name the game does not use.
- **Baselines moved**, with a note each: `check_parse` (four new files) and the new row.
- **The quick tier, three lanes**: 92 targets, four red: the lists and the seeded blow above, repaired and re-read green by name with the gates that read documents.
- **The first full run, three lanes, on `e9557fb`**: 241 targets, one red, not a fault in the game. `check_fh` gives a hero four runes to fill his
  panel, and the moved dice made all four crest runes, which are not his; it now draws until he has one of his own.
- **The second full run, three lanes, on `33c4754`** (16:15–16:46): 241 targets, 81,280 checks, no failure. `check_de`: 986 checks, no failure, no
  notice. This line is the only thing written since; the gates that read the reports were re-read by name.

## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **The rewards** — any new run's map, above every ordinary fight; hover one for its line. A run saved before this batch shows gold until its next zone.
- **An ability or rune fight won** — the victory card's *THE DRAFT* or *RUNE CACHE* row, then the pick on the map, marked *from the fight*.
- **Trade In** — a Trade node: the button to the right of *Leave the Shop*, its price on it.
- **A traded opening ability** — gone from the hero's Loadout, the kit preview and the fight, its slot free.
- **A rune whose ability was traded** — reads that it sits out, on its hover and in the fight's log.

## FOUND AT MA

1. **`docs/state.md` was behind**: PR #31 merged on 26 Dec and the Director kept LZ's five [play] calls. Corrected; LZ's calls 6–9 stay
   listed as open. LY's lines were already right.
2. **The Peddler's own oath line runs under *Ward the Road*** at 1920×1080 (`MA-screens/3-the-peddler.jpg`). True before this batch; not changed. The trade
   screen says the same line in full.

## NEEDS A RULING — MA's OWN CALLS

The first four are the brief's own calls, built as it leans.

1. **[play] A gold fight pays what an ordinary fight paid; a fight that gives a pick pays no gold.** *Else*: a pick fight pays some gold too.
2. **[play] The three are hidden until the gold is paid.** *Else*: shown first, or the player may refuse them.
3. **[play] A hero's opening abilities can be traded.** *Else*: only what was earned.
4. **[play] A trade breaks the Oath of Poverty**, and the screen says so before it. *Else*: a trade is no purchase.
5. **[play] The random rune every ordinary fight drops stays**, on all three kinds. The brief takes away only gold. *Else*: a pick fight drops none.
6. **[play] Not as written: the basic attack and Summon Companion cannot be traded.** Without the first a hero can be left with nothing to do on his turn;
   without the second his companion never comes, and every companion ability and rune he owns goes dead. Each says why. *Else*: both can go.
7. **[play] A core rune's own ability can be traded** (Bloodlust, Guard Change, Flamewave, Razor Ice, Divine Shield, Hex of Ruin). The core stays, much
   weakened, and its ability can come back in a pick. It took no slot, so with the slots full its replacement is benched. *Else*: it stays with its core.
8. **[play] An ability fight's pick keeps the one-in-four chance that one seat is a core rune**, the rule of every such pick. With about five of these
   fights a run, core runes come more often. *Else*: no core rune in a fight's pick.
9. **[play] The new one stands where the old one stood**: carried or benched, equipped or not. *Else*: always carried when there is room.
10. **[play] The Peddler's discount lowers the trade's price**, as it lowers every price he shows. *Else*: always the full figure.
11. **[play] A rune that works on an ability given up sits out**, says so, and keeps its slot until taken off or the ability comes back. *Else*: it comes off by
    itself.
12. **[minor] A trade paid for survives a quit**: the run reopens at the Peddler on the same three. His other wares are drawn again there.
13. **[minor] A rune on the counter this visit is never among the three**, so nobody can hold two of one.
14. **[minor] With no ability or rune left to offer, a pick fight pays its gold.** No run should reach it.
15. **[minor] An event's gold bonus on a fight does nothing when its reward is a pick.** A relic's coin on victory still pays.
16. **[minor] Ridge Watch**: the camp a raided elite leaves behind takes the reward of the fight it displaced, or gold.
17. **[minor] An upgrade on a traded ability returns with it** if that ability ever comes back; otherwise it is lost.
18. **[minor] The words not in the brief**: the badges' three, the trade screen's buttons and reasons.
19. **[minor] The bot answers the new picks but never trades.**

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a code branch with the designer's verification: the quick tier and named gates during the work, one full run in three
   lanes at the end; one new gate, `check_ma`.
2. **What was decided, and what is out of scope** — map rewards and the trade at their starting values. **Out of scope at MA**: tuning, new stops or
   forks, upgrades to abilities, elite, boss and event rewards, talents, feats, difficulty, and new art.
3. **What this was written from** — Tom's brief 006 and `design/draft-and-builds.md`, on `class-merge` (`e319673`). Save version 23 → 24.
4. **The open questions** — the nineteen calls above.
