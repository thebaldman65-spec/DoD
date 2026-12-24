# Design Notes

Why things are the way they are. master.html holds current truth,
changelog.html holds what changed, this holds *why*. Newest first.
Not exported to docx.

## No access means no payoffs; payoffs labelled (the designer, on LU) — 2026-12-23

**Why the door reads what a card feeds on, not what it builds.** The designer ruled that an ability which only happens to strike
several times, heal over time or hit back is ordinary: a Hunter's volley is still a Hunter's card. What a class with no access
must never be handed is the thing that rewards the mechanic, so the gate asks for feeds (and a core's feeds), and a build outside
access counts toward nothing, so a Hunter's Drumfire unlocks no Multi-hit payoff for anyone here.

**Why Anointing lost its Multi-hit row.** It counts hits because that is how it lays Ruin; it rewards no one for striking twice.
The designer listed it among the ordinary cards, so the table reads it that way and the door needs no exception.

**Why the label is a heroes' pick's alone.** Section 2's label machinery lives on the heroes' pick, with its one-in-four limit;
the Peddler and the single grants have no label surface, so they still hold a waiting payoff back rather than sell one with no
word on it.

## The eight shared mechanics, class access, Break escalation (Batch LU) — 2026-12-21

**Why the builders are measured, not listed.** The brief said Crit and Multi-hit are read from what the abilities do, and the
same holds for every mechanic: a list written by reading descriptions drifts from the code. `check_lu` casts the corpus and
holds each table to what the casts did (or, for Crit, to the names the crit block reads, since no figure carries it).

**Why access sits inside `offerable` and `eligible_ids`.** Every card offer and every rune roll already goes through those two
doors (FD's rule), so one line each covers the draft, the boss pick, the heroes' pick, caches, the Peddler and events; the
heroes' pick re-asks at the answer because its offer is stored.

**Why a kit card is not withheld.** Access governs offers; a kit is the class's own, never offered. Pommel Strike's Crit is a
content question for the designer, not a door's.

**Why heroes' meters do not escalate.** The ruling names *the same enemy*; a hero is Broken by the warband, and growing his
meter would turn a punishment for the player into a shield.

## Burn and Break shared (Batch LT) — 2026-12-21

**Why Burn's builders are the conjunction census.** Burn is already a conjunction half, so `check_kv` §2 casts every card in
the corpus to learn which lay it (clean boards, primed boards, riders struck back). A second census asking the same question
would be a second answer that could drift; the table is held equal to the first, and `check_lt` casts each builder again.

**Why Long Fuse moved and Ember Leap, Pyre Debt, Ashfall and Chain Fire did not.** Long Fuse stops every enemy's Burn
counting down, whoever lit it: it pays off a shared Burn, as the Slaughterhouse pays off a shared Bleed. The other four ride
the Overburn refund or a Mage card's handler, so the engine or the card is what they need.

**Why Break needs no builder gate.** Every attack carries Break (the designer, 21 December), so a party with no Break builder
cannot exist; a gate would always be open. `MECHANIC_ALWAYS` says so in one place.

**Why the Breaker line is "beats three quarters of the class".** A top band by rank keeps every class's mark rare whatever its
figures, and a tie never splits it: a class with many cards at one figure marks none of them by accident (a "top quarter,
ties in" rule would mark eleven of the Mage's twenty-six). It reads the card's own figures, what the card shows.

**Why *breaks* is not a Break word.** Five of its seven uses in card text are a shield or a hold that breaks.

## Walking on ends the Stranger's Thread — 2026-12-21

**Why Walk on marks the thread.** Walk on used to do nothing, because Escape takes the choice that does nothing, so it set
no flag; if a run burned through the event pool, the Meeting could come back in zone 1 or 2. The designer ruled (PR #20,
call 7) that walking on ends the thread as robbing does: passing the stranger by is a choice the run remembers.

**Why a `walk_away` mark rather than a looser Escape rule.** With a flag on it, Walk on no longer "does nothing", so Escape
would have found no walk-away on the Meeting. Marking the one choice keeps every other event's Escape exactly as it was;
reading "only flags" as "nothing" would have changed which choice Escape takes elsewhere.

## The Oath-Stone — 2026-12-20

**Why the oaths are data and the watch is code.** Each oath is a tracking count and a bound (`{track, measure, min | max}`),
so a ninth oath on a count the run already keeps is a JSON edit. What data cannot say is *when* to read it: a fight's own
share of a count needs the count as the fight began, kept across a quit and a resume, and a tier needs a zone boss won with
the oath still standing. That is `scripts/oaths.gd`, and nothing else.

**Why three measures.** "Every fight" oaths read what the fight added (Denial, Blood, Iron) or what the fight wrote (the
Swift's length, the Unbroken's fall), at its end. Poverty, the Scarred and the True Hand promise *never*, so they read what
was added since the oath was sworn; out of a fight they are read the moment the count moves, so the Peddler's screen can say
the break as it happens.

**Why Iron reads the fight's share of consumables.** The run's count holds items used on the map too, and the oath forbids
consumables *in fights*; the fight's share is exactly the in-fight uses, with no new count.

**Why a lifted modifier no longer heals after the win that lifted it.** An oath broken at a fight's end is read before the
victory's heal; the heal read the fight's list taken at the spawn, so the broken oath's tier III heal still landed. The heal now
reads only run modifiers still laid.

## Party picks, engine labels, core runes in a pick (feat/party-picks) — 2026-12-20

**Why one pick for the party.** The designer's goal: less time in menus, every pick a real decision, and builds blended
within a hero and across the party. Four cards across the classes make each pick a choice between heroes as well as cards,
and one screen row per reward replaces a row per hero.

**Why the ledger went.** It existed so an offer would not keep re-presenting what was just turned down. A party pick offers
four of roughly 180 cards across the classes, so a passed card coming back is rare and no longer a churn problem; and a
card passed on for one hero's sake should not be lost to the run.

**Why a zone boss's pick reads the class boss pools too.** The per-hero zone-boss award was the only door to the boss
cards; drawing a boss pick from draft pools alone would have made them unreachable. It reads each hero's class boss pool
(`Classes.boss_pool`, the lineage ruling's), as the per-hero award did once LS landed.

**Why every card that reads a core now sits out without it.** A labelled card must keep the label's promise: nothing pretends
to work. Only seventeen engine cards sat out before; the other twenty-four (Lunge and Venom Coating, ruled as usable without
their engine, among them) could be cast and pay little or nothing. Offering them labelled to a hero without the core made
that reachable in play, so the seat door now answers the offer table where the sit-out table has no row.

**Why a core rune taken from a party pick is slotted.** It is chosen deliberately, and the design says it is earned there;
holding it unworn made it a second step for the same choice. A draft's pick offers one only to a hero with a free core slot,
so the cap of three holds. How often (one pick in four) is a figure, and is the designer's to set. It rides inside an offer
that holds a card: a pick of nothing but a core rune would be a core-rune reward the design never named.

**Why the screens say "the heroes' pick".** The text standard retired *party* from player-facing text (DL §2): it reads as
heroes or heroes-and-companions, and that ambiguity once let a card pay four where it promised more. The code keeps the
brief's name (`party_picks`); the save key is `shared_picks` because a save key is a string the same sweep reads.

## The Duel at the Cairn — 2026-12-20

**Why the Essences are data on the duel, not on the champions.** The brief put the event's data in `data/events.json`, and
the figure (5%) is the event's reward, not part of the duel's rules: the duel demo uses the same champions and gives nothing.
So the duel effect carries `essences` (name, kind, chance, words) and the battle reads the chance off the hero's copy. Code
holds only the three kinds, which are what data cannot say: where in a fight each one acts.

**Why "magic" means "not physical" and the basic attack is no ability.** The game has no magic tag; an ability's school
(`dmg_type`) is physical or one of six others, so a magic ability is one whose school is not physical. That takes in heals
(the Cleric's Heal is holy). The basic attack is already "no ability" for the Royal Edict, so the Sage's Essence skips it;
the Worgen's Essence speaks of a physical *attack*, so it takes the basic attack in. Both are listed for a ruling.

**Why the second action is a reaction.** Rampage and Implosion already make a free second strike as a reaction (`is_counter`):
it is not a cast, so Echo, the Edict and the Essences themselves do not count it, and one Essence cannot chain into another.
The copy keeps every field of the ability (unlike `_free_copy`, which keeps only a strike), so a heal or an area spell repeats
whole.

**Why the negate sits above the Block roll.** The design says "negate an attack". Block is the game's whole-blow stop, so
the Essence stops what a Block stops (damage, Break, what the blow lays), and it is asked first so it spends no Interpose
charge.

**Why the dice are thrown only for a holder.** A run with no Essence draws exactly the numbers it drew before, so seeded
gates and sims move only where an Essence is actually held.

## The Forge-Bell — 2026-12-20

**Why the hero is picked by a button per hero.** The design has the player choose the hero, and the event engine had no hero
pick. A choice marked `each_hero` is drawn once for each standing hero and remembers whom it was drawn for, so the pick is
the event's first page, the sim's bot and Escape read it through the same door as any page, and the rest of the event aims
at "the hero picked" with the verbs it already had.

**Why the shatter is an Attack shift until the zone ends, not a fight modifier.** The design says Attack, and the fight
modifiers have a damage kind and no zone-long scope. The run-long Quality reward was already Attack (`attack_pct`), so the
shatter is the same verb, stored with the zone that laid it and read only while the run stands in that zone: nothing has to
clear it, and a save carries it.

**Why the heat is the forge demo's sweep.** The design says strike 1 is gentle and strike 5 is hard and gives no number. The
mini-games' Forge demo (1.0 s, then 0.8 of the strike before: 1.0, 0.8, 0.64, 0.51, 0.41) was built for this event and
strike 1 matches the fight's own bar, so it is used as it stands until the designer tunes it in play.

## Ridge Watch (feat/event-ridge-watch) — 2026-12-20

**Why the scout pins the fight.** The design says the party sees the fight in full: its first-round intents and its opening
turn order. Both are rolled when a fight opens, so a preview drawn any other way would be a guess the fight could
contradict. The watch rolls them once, when the event first opens, and stores them on the elite's map node; the fight on
that node lays its opening clocks out in that order and declares each body's pinned move when the body can pay for it. The
spacing of the clocks is still the fight's own roll, so only who goes when is fixed, not how far apart.

**Why everything else is a fight modifier.** The fight-modifier system already held a kind for each sabotage (turn order,
first move cancelled, Malice held, escort removed, hidden, Malice primed), so the event is data: each choice lays its
modifier on the nearest elite ahead. Two things were missing and were added as small pieces of code: which escort stays
away (the player's pick, one choice made per escort kind on the page) and a fight that pays no spoils (the Raid).

**Why a raided elite comes for the heroes.** The map is a lattice, so a raided camp could be walked around: the heroes kept
the spoils and never fought the angry elite. The designer ruled (21 Dec) that the elite hunts them instead. Its fight is
fought at their next step, whatever lies there, and its camp is left holding an ordinary fight, so the map keeps a fight in
that column. The raid's terms and the scout's pin move with it. The mark is a key on the camp's map node, so a quit and
resume keeps it.

**Why the Raid's spoils are the existing verbs.** The elite's spoils are its purse, an item, a draft for every hero and a
rune cache. Each already had an event verb, so the Raid lists them; only the purse (paid through the battle's own door,
`Run.award_gold`) and the Gravelight Lantern's extra item needed a field on an existing verb.

## The Stranger's Thread — 2026-12-20

**Why the identity is a hidden counter and the trust is flags.** The design wants one random thing (who the stranger is)
and everything else decided by the player. The identity is dealt once when the Meeting opens (the caravan's `deal`), on a
counter that is never drawn, and the Rescue turns it into a run flag, which is what the later parts read. The "trust" the
design keeps hidden is the Past's choice itself, kept as one of three run flags; nothing on any screen shows it.

**Why the Reckoning comes after the final zone's boss.** "Right before the final boss" is the end boss. The final zone's
boss column is the last place a returning event can come due before it, and the event opens when the party is back on the
map after that fight. The outcome's modifiers name the end boss fight only, so they wait through anything between.

**Why the Traitor takes a relic before gold.** The design says half the gold *or* the most valuable relic. Gold has almost
nothing left to buy after the final zone's boss, so a theft of gold there would cost the player little; a relic still fights
in the end boss fight. The relic is taken when the run holds one (a rare before a common), the gold when it holds none. The
designer may rule otherwise (the PR lists it).

**Why the stranger's strike is a hero's blow.** The stranger fights no one and has no figures. The design gives the strike
no number, so it is the existing free strike: one hero's basic attack, free, before the first turn.

**Why +10% "against elites" is per blow.** A bonus for the whole elite fight would pay on the escorts too. It is paid in the
damage door on a blow at an enemy of the elite role and on no other.

## The Debt-Taker — 2026-12-20

**Why the loans are ordinary verbs inside one `debt` verb.** What a loan gives (gold, a rune pick, a wound treatment, a
fight modifier) is already in the vocabulary; only the debt itself is new. So `debt {loan, price, effects}` opens the debt and
applies the loan's own effects, and a fight modifier among them is tagged to that debt, which is how Strength lasts exactly
until its debt is settled. The interest, the cap and the payment thresholds sit in the event's `terms`; `scripts/debts.gd`
holds only the ledger's arithmetic and the four ways to pay.

**Why the hero for Strength is chosen by class.** The party is one hero per class, so four data choices (one a class, each
hidden when that class is absent) name one hero each, and the modifier's `class:` target reaches that hero alone. No new
hero picker was needed.

**Why the reckoning comes after the final zone's boss.** The run's final boss is the end boss, a slot of its own after the
third zone's boss. The map's arrival after that zone boss is the last stop before it, so the reckoning is armed there
(`Run.arm_due_event`), the same door returning events use, and the sim meets it at the same place.

**Why a core rune cannot pay.** A core rune carries a hero's cards; taking one as payment would unseat cards mid-run, which
nothing else in the game does. Every other rune the party holds can pay.

**Why the Decay does not grow a debt.** The design gives each debt its price and its interest; the Decay grows the costs an
event's choices set, and a debt is paid outside any choice, at a price the ledger states.

**Why the event can repeat in later zones.** The draw keeps every seen event out until the pool runs dry; the design wants a
debt possible in each zone, so `once_per_zone` exempts it from that rule and books each draw against its zone instead.

**Why Mercy asks the Ossuary's treatment check.** Mercy is a treatment like any other, so it asks `Run.treat_barred`
through its `wounded` condition and the `treat_wound` verb: the Silt Crown greys it with the Crown's sentence.

## The Ossuary Descent and the Silt Crown — 2026-12-20

**Why the descent is pages and counters, not code.** The deal already draws values onto counters without repeats, so the 3–4
rooms are two dealt counters, and the event's `when` list sends a step down to the room dealt at that depth. A generator writes
the routing (38 entries), as the caravan's writes its crates. What data could not say became small verbs: a random wound, every
wound treated, a relic by id, a rune pick from absent classes, the last hero in line.

**Why one check in front of every treatment.** The design says the Crown bars every treatment and that each must show it,
never hide it. Each treatment already had its own door (the events' `wounded` condition and `treat_wound` verb, the Peddler's
refusal, the zone boss's fall), so each asks `Run.treat_barred` first, and the sentence names the relic. The bar is a relic hook
(`bars_treatment`), so a later relic could carry it too.

**Why a zone boss's fall is barred too.** The design says wounds cannot be treated while the Crown is held; the boss's fall is
a treatment. It is listed for the designer's ruling.

**Why the Crown sits outside the three slots.** It is the reward of a choice made at the bottom of a crypt; a run with three
relics equipped (any late-game run) would otherwise turn it into 40 gold.

**Why the Crown's words do not say "the Tithe of Silt".** Tithe is a crest rune's name, and one name is one thing (`check_ho`
§5e sweeps every name the game holds). The relic is the Silt Crown; the subtitle is the designer's to rename or drop.

**Why the out-of-class rune is greyed in every run.** The draft makes every party one hero of each of the four classes, so no
class is ever absent. It is built as designed and says why it is closed; what it should become is the designer's call.
## The lineage ruling (Batch LS) — 2026-12-20

**Why stats moved to the class.** The designer's ruling (`design/draft-and-builds.md`, *Lineage ruling*): heroes are to
blend cores within a hero and across the party, and a stat block chosen by the first core made that first pick a
permanent stat decision no later core could touch. One block a class makes every core a build choice and nothing else.
The figures are the middle value of the three old blocks because the designer asked for that placeholder, not because
it is balanced; per resistance it was taken school by school, which leaves the Warrior and the Mage with none (their
three lineages pulled in opposite directions).

**Why block and parry went to the core and not the class.** They were the Warden's and the Swordmaster's identity, and
the ruling folds each into the passive that already reads it (Heavy Plating's Block roll, Seasoned Fighter's stances), so
they travel with the core. A Warrior holding both carries both.

**Why the boss pool is the class's three shelves.** "Zone-only, no longer shaped by the party's cores" was read as: the
pool belongs to the zone-boss award alone and does not depend on which core a hero took. There are no per-zone card lists
to draw from, so the class's three boss shelves became one pool; a pool per zone would be new content for the designer.

**Why the title names the core taken at class selection.** The designer's ruling on LS's first reading (which took
the first core held): the core chosen at class selection is the one the hero was built on, so it names him for as long
as he holds it, wherever it sits in his slots; only when he drops it does the first core he holds stand in.

**Why the class-selection note went.** It existed to warn that a dealt core changed the kit's figures by setting
another Attack. Attack is the class's now, so no core can, and a note that can never show is code nobody re-reads.

## One pair of core-rune and class conditions — 2026-12-20

**Why the Ash Market's pair was kept.** Both events built the same two conditions. The Ash Market's names a core rune by its
engine, so it can name any engine, a spine or a rule engine as well as a spec's; the caravan's named a spec and looked up its
engine, which only reaches spec engines. The Ash Market's also takes a requirement's `reason`. The caravan's strongbox
combines its Warrior condition with a storm count and a storm sentence, so it asks for the Warrior first and lays the storm
requirement through `requires_if` once one is there, which keeps its two sentences apart.

## A duel quit mid-fight is lost (feat/minigames) — 2026-12-20

**Why a quit counts as a loss.** The designer's ruling. The duel shows its whole pattern before a hero is sent, so a
player who could quit and come back to the pick could try a hero, see a fight going badly, and walk away free: the loss
would be the only outcome a player never has to take. Once a hero is sent, the duel is saved with that hero's name; a
resume with the duel still running pays the loss's price (1 health, a Lasting Wound). A quit at the pick costs nothing,
since nobody has gone yet, and a quit at the end screen keeps what the duel reached, so a won duel is never lost to a
closed window.

## Two mini-games an event can launch — 2026-12-19

**Why a champion's blows are a share of the hero's health.** The design says the duel is the same for every hero and that
the hero fights at their current health. Blows written as a share of the hero's maximum health make both true: a 99-health
Mage and a 200-health Warden at full health face the same duel, and who should go is decided by how hurt each is and who
should receive the Essence. It also makes the solver exact for every hero at once, since every number scales together.

**Why the solver proves "from full health".** Strike never stops dealing damage, so a hero with enough health always beats
any pattern by Striking. The claim the design asks for, *cannot be beaten by repeating Strike*, is only true up to some
health, and full health is the most any hero can bring. The solver states it there, and also says how much health good play
needs, which is the number a player weighs when choosing whom to send.

**Why the bar is the battle's bar.** The brief said the existing press bar. The new control reads the battle's own five
numbers and applies its grading rule, and the gate compares them at every thousandth of the bar, so the event's bar cannot
drift from the fight's.

## Fight modifiers from events — 2026-12-19

**Why a modifier is laid on the run, not on the encounter.** An event happens before the fight it changes, often several nodes
before; the encounter does not exist yet. So the modifier sits on the run with a scope (the next fight, one node, every fight)
and the battle reads the ones that bind it at the spawn. A quit fight restarts from its opening (GH), so it reads them again,
and a fight's end is what spends them.

**Why a cancelled move costs the enemy its first turn.** Throwing the intent away alone would change nothing: the body
re-declares and acts on its turn. Losing the turn, as a stun does, is what makes "its first move is cancelled" true. NEEDS A
RULING if the designer meant only that the shown move changes.

**Why the ward and the first round changed (the designer, 20 Dec).** A quit fight restarts from its opening, but the party's
losses do not (GH); a spent ward is the party's loss, so it is written on the encounter as it lands, the way health is, and a
resume subtracts it. The first round is every unit at the opening having its turn, not 100 ticks, so a slow warband cannot
find a hero who hid; a unit that falls or is held before its turn is crossed off, or the round would never end.

**Why the ward sits below every other save.** A hero's own refusals (Undying Rage, Ashes) and the Holy Cleric's net answer
first, so the event's ward is spent only when nothing else would have caught the blow.

**Why the tracking is its own ledger.** The run summary's tally is switched off under a summoned debug node; an event reading a
count should see every fight the designer plays while testing, so the tracking has its own store and one writer.

**Why the damage lands at the spawn.** The strike loop reads a hero's `dmg_bonus` in one place, and the runes and relics
write it at the spawn only (IM, HP); a modifier is one more writer there, so a "random" or "lowest health" target picks its
party slot at the spawn too. The cancelled first move is a fourth lost-turn path beside stunned, frozen and Broken, so the
gates that count those paths (`check_in`, `check_io`, `check_ji`) were moved by one each, with a note where they count.
## The Ice-Locked Caravan — 2026-12-19

**Why it lives in `data/events.json` and not a file of its own.** The engine reads two files, the authored events and the
test events; a file per event would have meant a loader change shared with every branch building an event. The brief said
to add it to `events.json` when the engine could not take its own file.

**Why the engine grew, and only by general pieces.** The design needs a random caravan (1 Clear, 2 Frosted, 2 Opaque, at most
one bomb, a rare rune that is usually Opaque), choices whose effect depends on what a crate holds, and buttons only some
parties see. None of that was expressible in data, so the engine learned a `deal`, `effects_if` / `requires_if`,
`hide_unmet` and two conditions, each usable by any later event; the caravan itself is data only. Its JSON is generated
(`gen_event_caravan.py`) because every crate repeats its clue for each clarity and content.

**Why Opaque gold and the Opaque bomb read alike.** Opaque is size and shape only, and both are small heavy crates; the
puzzle is what to trust. The clue stays honest at every level.

**Why the field kit is used on the spot.** There is no field-kit item to carry; the kit treats one lasting wound when the
crate is freed (the treatment door every event uses). The Silt Crown that blocks it does not exist yet.

## The Ash Market — 2026-12-19

**Why the market is a block of data with a small rules file, not pages of choices.** A sealed bid is a number the player
types, and three rivals bidding by rule against a hidden purse is arithmetic no fixed choice can say. So the event keeps the
engine's shape (one page, a walk-away choice) and adds one field, `auction`, which holds every figure and word the designer
would tune: the rivals, their purses and purse words, which rule each follows, the lots, the covered lot's chance and
contents, and which hero or core each reading needs. The code holds only the three rules, the deal and the sale, in its own
file (`scripts/event_auction.gd`), so a later market can be authored in JSON with the same three rules.

**Why the event is in `events.json` and not a file of its own.** The engine reads two files, the authored events and the
test events; it has no per-event file. Adding a third door for one event would have been code for a convenience, and the
draw, the chronicle and every gate already walk `events.json`.

**Why the bot leaves.** The sim's bot takes the first open choice, and the market's one choice is the walk-away. Teaching
the bot to bid would be a bidding policy, which is a balance question, and balance is parked.

**Why the Decay does not grow a bid.** The design says the winner pays exactly what it bid. The Decay grows the costs an
event sets; a bid is a figure the player sets.

## Polish after the move to 1080 — 2026-12-19

**Why the skin is drawn in a scaled space.** A StyleBoxTexture draws a 9-slice at one UI unit an art pixel, which the
1.25 stretch makes 1.25 px: borders with pixels of two widths. `Look.PixelBox` draws the slice in a space scaled by 1.6,
so an art pixel is exactly 2 screen pixels, the sprites' own size. The rims are thicker for it, so every skinned box's
words were moved inside the rim drawn, and a button too small for the art's ends wears the flat box rather than covering
its glyph.

**Why the status icons are 1x and not 2x.** A chip is 12 units high and its icon 16 pixels; at 2x it would be twice the
chip. 1 px a pixel is the whole multiple that fits and keeps every pixel equal, which was the point.

**Why the map's columns close up rather than the view growing.** The view sits beside the hero cards and keeps that
arrangement; the 16 or 17 columns fit it at a pitch of about 67 units, so the node is 60 wide and a long word is set a
size smaller instead of wrapping (MINI-BOSS has no space to wrap at, and a gate reads the word).

## The game at 1920x1080 — 2026-12-19

**Why the stretch scale and not new numbers everywhere.** The designer asked for a 1920x1080 viewport with the UI about
1.25x larger and the sprites left at 2x. Godot's stretch scale (1.25) grows every piece of UI at once, the ones no list would
have found included (tooltips, pop-ups, chips), and renders the text at the window's resolution, so it stays sharp. The cost
is that code lays out in UI units (1536x864) rather than pixels; sprites undo the scale (`Look.SPRITE_FIT`) so they stay at
2 px a pixel, and backgrounds authored at 960x540 land on exactly 2x.

**Why the rows alternate.** A front body between two back bodies hides neither; with a companion in the party and six enemies,
no body is more than a quarter hidden, and the middle stays open for the eye and the effects.

## The event engine — 2026-12-18

**Why everything is optional.** Twenty events and the gates around them read the old shape: one page, choices that end it.
Every new field is absent from them, and an event with none of the fields takes exactly the old path through the screen, the
draw and the bot, so nothing a player meets moves and no event had to be rewritten to keep working.

**Why the step "" is the event itself.** It lets an old event be a one-page event of the new kind, and a new event keep its
first page at the top level if it wants, without a second schema.

**Why the test events have their own file.** Many gates and the chronicle count the authored events. A test event in
`events.json` would have moved those counts and could have been drawn by mistake; in its own file it is reachable only by
name, through the debug picker.

**Why a returning event opens on the map and not on the node.** A node already has something on it: a fight, a shop, an
event. Opening the returning event when the party lands back on the map leaves every node's own path untouched, and it is
the same moment a held relic is handed out.

**Why the gate drives the test event and not a real one.** No authored event uses the new fields, so the only data that
exercises them is the test event; the gate reads every real event only for the old path, which is the promise that none of
them changed. Its counts of events and choices are printed, never pinned, so authoring an event moves nothing.

**Why an event fight steps the event aside.** While the fight runs, the event is not pending, so a quit resumes into the fight
as any fight resumes. The event waits on its own record and comes back on the map after the win. A loss needs nothing: it is
any lost fight.

## Twin Hunt's kill hook, and the dormant talent code (fix/twin-hunt-and-dormant) — 2026-12-18

**Why the kill hook runs in one place.** A kill pays out through `_on_enemy_death`: momentum, the bleedout tally and every
other hook that reads a death. The companion's blow already books the death and runs the hook when it lands the kill, so
Twin Hunt calling it a second time paid every hook twice. The blow that kills is the one that knows a kill happened, so
that is where the hook stays, and a check now counts that it runs once.

**Why delete the dormant code rather than keep it switched off.** Eight talent fields (Scent of Blood, Bloodcraze, Blood
Tithe, Arterial Spray, Hemorrhage, Crushing Blows, Avatar of Flame, Freezing Advance) and the Rampage special had no
writer since the twelve trees went. Nothing in a run could turn them on, but each still sat in the fight's path and in its
chips, and every batch that touched those lines had to read them and work out they were dead. Removing them changes
nothing a player sees. What they did is worth keeping as ideas, so each is one line in the Rune seeds section of `docs/design-rules.md`, where a rune
can pick it up later.

**Why the nameplate list in the Master Document changed with it.** That document says only what the game is. Two of the
dormant chips it listed went with the code that drew them, so the list shrank in the same change.

## The battle script in eleven files (Batch LR) — 2026-12-17

**Why split it, and why now.** One file of 35,739 lines is read by every batch that touches a fight, and the cost of reading
it grows with it. CLAUDE.md had recorded since early on that a file that size wants splitting, and that doing it on purpose
is far cheaper than doing it when it becomes unworkable. The designer chose the shape: eleven files by subject.

**Why a chain of `extends` and not separate helper objects.** GDScript has no partial classes. A chain keeps every function a
method of the battle node, so `self`, every field and every call reads exactly as before, and no line inside a function had
to change. Helper objects would have meant rewriting thousands of calls, which is how behaviour moves by accident.

**Why every constant stays in the bottom file.** A script's constant map lists only its own constants, and the figure doors
and many gates read the battle script's constants off one file. Keeping them together keeps one answer.

**Why a door for the instruments.** Hundreds of gates pin text into `battle.gd`. Joining the eleven files into one text for
them meant no pin had to be rewritten to name a new file; only the reads that assumed an order between two functions did.

## Keywords: Bleed bold and red (Batch LQ) — 2026-12-14

**Why a word and not a sentence.** LP said who answers whom on the card and the tile (*Builds: Bleed*, *Feeds on Bleed · the
Berserker builds it*). The designer played it and asked for less: *we dont want to spell it out so plainly*. A keyword is a word
the card's own text already says, drawn the same way everywhere, so two heroes' cards that share it are seen to share it, and
the build is the player's to find. LP's mechanics stay; only its words went.

**Why the colour is added at the screen, never in the text.** The words are the designer's and every gate, sim and resolver
reads them plain. The door (`scripts/keywords.gd`) turns plain words into bold red ones at the last step, on the label or the
hover; a gate reading `get_parsed_text()` or `tooltip_text` reads what it always read.

**Why the forms and Blood Loss.** Only one of the four Bleed runes says *Bleed*; two say *bleeds out*, one *Blood Loss*. A door
that drew only the capital word would have left three of the four payoffs with no tip. *Bled* is in as a form of the word, so a later text that says it is drawn; no text says it today. An id
like `bleed_build` and a word like *Bloodbond* are not, because the match is a whole word.

**Why the first custom tooltip.** Godot's own tooltip is a plain Label and cannot colour one word. The hovers that carry a
card's or a rune's words now draw a rich label in the theme's tooltip colour and size, unwrapped, so the hand-written line
breaks still keep them narrow — the reason CLAUDE.md gives for keeping those breaks still holds.

## Shared mechanics, Bleed first (Batch LP) — 2026-12-13

**Why a shared mechanic and not team-ups.** The designer wants heroes' builds to depend on each other, said clearly on the
card. Named pairs (this hero with that hero) were rejected on 10 December; a shared mechanic is open: any hero who builds Bleed
answers any hero who feeds on it, so a build is a choice of roles, not a list of partners. One mechanic per batch, Bleed first,
because it already had builders in two classes and a meter nobody owns.

**Why the gate is "someone here builds it" and not "the wearer's engine".** A rune that reads a status was gated on the engine
that lays it, so a hero could never use a status another hero laid. For a shared mechanic that is the whole point, so the
gate asks whether any hero here has a card or core rune equipped that builds Bleed. The meter has no owner, so the payoff
counts Bleed from anyone. A run modifier that lays Bleed on every hit (Bloodletting) is not counted: the wording promises a
card or core rune, and a modifier is neither.

**Why the census casts every card.** "Builds Bleed" is a claim about what a cast does, so it is measured by casting, not read
off a field: seven of the ten cards that build do it inside a handler or through a companion. The cast found the list the screens now print, and it found
that Rampage builds and does not feed.

**Why Summon Companion builds.** Its Canis opens Bleed with every blow, so with it nearly every group with a Hunter (but the
Sharpshooter) can open the gate. Dropping that one row reverses it.

## The run's first screens in the hero window's look (Batch LO) — 2026-12-12

**Why a chosen pick is lit, not tinted or greyed.** The hero window marks what is chosen in gold. The draft used two other
signals: a yellow tint over a chosen relic or rung, and a grey over a chosen hero. The grey read as *shut*, the opposite of
*chosen*, and the tint washed the whole button, its edge and words together. The look's lit box (the fight's pressed box: a
gold-dark fill and a gold edge) with gold words says *chosen* the same way the fight and the map say it. The marks already
on the buttons stay, because they are words, and dropping them is the designer's call.

**Why the rune cards grew instead of their words narrowing.** The picks screen's card has an inner margin. Laid on a card
340 pixels wide, the margin would take 16 pixels from each rune's words, and more of the long rules would scroll in their
window. Widening each card by the margin and narrowing the gap between the cards keeps the words at the width they had and
keeps the three cards exactly as wide as the kit below them.

## The Peddler and the Blacksmith in the hero window's look (Batch LN) — 2026-12-12

**Why one small script holds the look.** Three batches dress five screens in the same look. Written into each screen, the
colours would drift the first time one is tuned. `scripts/look.gd` holds them once, with the theme built from them. It is
preloaded rather than named as a global class, because a new global class reads stale in a game whose class cache
predates it. The fight keeps its own copy (LM's), because no other game script reads it and moving it would touch the fight for no
change on screen. A check holds the two copies equal instead.

**Why the rune's words stay one label.** The picks screen sets a card's name over its words. On the Peddler the name,
whom it is for and the words are read by several checks as one label in the rune's tint. Splitting them would have
re-pinned those checks for a small gain. The card's frame, the words' size and Buy at the right give the same clean read.

**Why the Blacksmith cuts long words.** A commission card is laid at 400 pixels and grows to its words, so
the three stand level only while each fits. The longest
cards' words made a card taller than that, and one stretched it down past Leave's top (under Leave itself when dealt in the
middle), a fault the screen already had. The hero window's answer is to cut a
card's words and give the whole on hover. Seven lines leave the card its height with the longest upgrade beside them.
The cut is the picks screen's own rule, so a card reads the same wherever it is cut. Words that fit are not cut, so they
keep their line breaks and carry no hover.

## The dropdown back, the Resolve column, one look in a fight (Batch LM) — 2026-12-12

**Why the dropdown came back.** LL laid the cards face up so the hand read at a glance. Playing it, the designer found the
keys harder: the dropdown made the hotkeys easier to use. Each card's key stands at the head of its row, and the rows stand
in key order in one column, so the eye runs down W, E, R. The tray spread the same keys across rows of tiles. The look
LL brought stays, because the designer asked to keep it.

**Why each picker opens over its own button.** With the bar back, a picker that opens over the button pressed is found
where the hand already is. LL put all four in one place so they would be learned once and never cover the detail box. A companion's call and
Called Shot's spot open where the list stood, because they are reached from the list.

**Why the Resolve column mirrors Malice.** The two pools are each other's answer: Malice is the warband's, Resolve the
heroes'. Since KI Malice has been a column beside the warband's plates. A bar above the heroes' plates read as something
else. The same shape on the other edge reads as the pair it is.

**Why one theme instead of styling each piece.** The fight builds dozens of buttons and panels in many places. A theme laid
on each Control as it joins the fight's screen, or a strip the fight lays on itself (the Resolve and Malice columns, the
plates), reaches every one of them, and their tooltips, from one place. It keeps Godot's own margins on buttons and panels,
so nothing laid out moves.

## The cards in view, one picker, Esc cancels in a fight (Batch LL) — 2026-12-11

**Why the cards lie open.** A turn is the screen a player sees most, and the dropdown hid the hand: the player opened a
list to learn what they could do, picked, and only then chose a target. With the cards face up the hand is read at a
glance, a cast is one click and a target, and the key a card wears sits on the card, so the hand that uses the keys learns
them from the tray. The tile holds only what decides a cast (name, key, price, cooldown); the words a card carries are one
point away, in a box above the tray that covers no tile; it stands over the field's right half only while a card is pointed at.

**Why the tray pages instead of growing.** HU &sect;1's rule stands: a card keeps its place on its page, so it is found
where it was. In normal play a hero's cards fit one page; the debug menu's unlock-all is what pages.

**Why one picker.** The four small windows were each built on their own, at three places, with three ways to work them.
One panel at one place, with one line of keys, is learned once.

**Why Esc.** Every other screen of the game cancels with Esc; the fight alone used X. A player reaching for Esc in a
fight closed nothing. X stays, so a hand that learned it is not broken.

## The victory card in rows, one door to the Crest and the bag (Batch LK) — 2026-12-11

**Why rows.** The designer found LJ's menus right and asked for the rest to be made *"sleeker and more intuative"*. A
victory card is read in a second, between fights: a column of short labels lets the eye land on the award it cares about,
where a centred paragraph had to be read through. One name for a hero everywhere on it (his spec), and one sentence at the
foot for every pick, replace the per-line *on their card* that LJ made untrue when the picks began to open by themselves.

**Why the no-room choices joined the picks screen.** A full pouch's offer and a full holding's panel were the last windows
still opening one after another on the way back to the map, which is the shape LJ took away from the picks. As rows they
sit beside every other decision of the arrival, made with the same click.

**Why an undecided no-room row is left on the road.** A pick left undecided waits on its hero's card for free. An item or a
rune with no room cannot wait the same way without being stored past its cap, which would change a count, and counts wait
for balance. So Done reads an undecided row as Leave it, and the row says so in orange before Done is pressed.

**Why one door to the Crest and the bag.** Two buttons opened one panel, and that panel had Equip, Unequip and Swap
buttons where the hero window has one click. The same kind of window, with the same click, is one thing to learn.

**Why Restart Run asks.** It throws away a whole run, and it sat one click away beside Glossary. A question costs one more
click on the rare day it is meant.

## One picks screen, one hero window, a slimmer card (Batch LJ) — 2026-12-11

**Why the picks became one screen.** The designer played and found that drafting *"just feels like burden between fights that
takes too long"*. The cost was the shape, not the number of picks: four screens one after another, each locked until every section
was decided, each a wall of figures in narrow scrolling columns. One screen with a row a hero and kind of pick, compact cards and the
whole text one point away makes the same decisions in one pass. How many picks a fight gives is a balance question, and
balance waits until the core systems are in, so it did not move.

**Why Done never waits.** A pick left undecided costs nothing to keep: its offer is stored, its hero's card is marked,
and it opens again at the next arrival. A Confirm that refused until every section was decided made the player answer
everything to leave; Done takes what was chosen and leaves the rest owed, which is the rule Later already kept, on the
one button.

**Why one window with two tabs.** Four doors on a card (Kit, Runes, the ✦ marker, each rune slot), and See the kit on
the draft screen, led to three surfaces that each named the hero a different way. One window under the hero's name, cards and runes as its two
tabs and one click to wear or bench, is one place to learn. The rune chips on the card stay a shortcut to its Runes tab.

**Why the full text moved into a box.** A row of compact cards compares at a glance, and the whole sentence and the
computed figures are one point away, in a box whose text is 258 px wide at font 11 — the width the text standard's
44-character line was measured in — so nothing is cut and every card still shows its numbers on the screen whose purpose
is comparing cards.

**Why a rune's rule is cut on its tile.** A tile is a card to click, and the panel it replaced drew every rule whole at 12
in a column that scrolled. Cut at a word at the text standard's card size, 11, with the whole on the tile's hover, every
rune fits a tile and the window never scrolls; drawing them whole again means taller tiles (LJ's RULINGS OWED 3).

**Why the held runes page instead of scrolling.** The window's runes are cards, discrete buttons, and a list of buttons
pages (HU §1). At eight to a page, the holding cap, one page holds them.

## The special path fixed (Batch LI) — 2026-12-10

**Why one shared door rather than the bonuses copied into each card.** The general damage terms were written inline in
the ordinary attack's code, so a card that deals its blow by a rule of its own skipped nearly every one of them (a few held their own copy of one), and each bonus
written later was one more those cards missed. The terms are functions now, which the ordinary attack and each such card
both call: one rule, so a bonus written later reaches both by construction. It is the kit review's D2, option (a), the
designer's pick (10 December, *fix special path*).

**Why the target's protections come along.** A door that paid the bonuses and skipped the cuts would be a second rule for
these cards, so a guard or the Hollow Crown's ward lessens a card's own blow as it lessens an attack. Keeping the newer
cuts to ordinary attacks is still open to the designer: it is one of the six calls in LI's report.

**Why Profligate stays out.** Its rune says a Killing Frost costs double and is paid nothing, and a rune's text is the
designer's, so a card's own blow is not paid it; widening it is another of the six calls.

**Why no figure moved on purpose.** Balancing waits until the core systems are in, so these cards only receive what the
rest receive. Where a card's own figure already counted a term the door now pays (Overburn and Avatar of Flame in the fire
cards, Open Guard's armor bypass in Precision Strike, No Quarter in Guard Change), the card's copy came out, so the term
pays once. Blood Communion and Tithe stay the ordinary attack's: their read site waits on the talent's own batch.

**What stays the ordinary attack's.** The crit roll, the miss, Block and parry, and the hooks that ride a strike's hit (a
leech, an on-crit rider, an echo, an Arcane Arrows charge) stay where they were; a card's own blow never rolls or runs them. It does
take Long Watch's spill and the Break moment, as an attack's Break does. The companion's blow is its own path and calls
none of the door.

## The rune and engine text fixes (Batch LH) — 2026-12-10

**Why a batch rewrote rune text at all.** Rune content is written with the designer, one rune at a time (the rule in
`CLAUDE.md`). The designer asked for this rewording by name, after keeping every wording call of the card cleanup. The
rewording moves no magnitude, which is that rule's own test, so the rule stands and its block records the one grant.

**Why some texts still promise more than a few cards deliver.** Cards that run a rule of their own skip the shared damage
bonuses, and whether those cards should get them is the designer's open decision (the kit review's D2, LE's fourth ruling).
Narrowing each text to the exception would answer that decision in the words, so the texts keep the rule and the report
names each one.

## The card-text fixes (Batch LG) — 2026-12-06

**Why the words and not the cards.** The kit review found cards whose text promised something the code does not do, and
the fix it could make without a design decision was the text. Where the text and the code disagree about what a card
SHOULD do — the cards with their own special effect that miss the shared damage bonuses — that is the designer's choice
(the review's D2), so the hover was made to match the blow as it is, and the cards keep their behaviour.

**Why no rune text moved.** Rune content is written with the designer, one rune at a time; a batch never re-authors a
rune. The review lists what each wrong rune text says and what the code does, and offers no wording.

**Why no number moved, even where a card writes one as a word.** Turning *two turns* into a figure read off a constant is
right, but several have no constant yet; adding them is a code change of its own, left for the batch that adds them.

## The battery fixes (Batch LF) — 2026-12-06

**Why the Bell joins the card's figure and not `award_gold`.** The card is meant to say what arrived, and the Bell's coin
arrived. Paying it through `award_gold` would have let the Tithing Scales and the King's Ledger multiply it, which is a balance change nobody
asked for; adding it after keeps every figure a player is paid exactly where it was and only shows it.

**Why a test is repaired rather than retired.** `check_cm_live` was red on every run because a headless test can never press
the defensive bar, so four of its questions could not be asked the way it asked them. Each was still worth asking: the bar
can be driven the way the brace calls it, and the brace's effect can be read off every attack by what the brace logged. A
test that is always red teaches everyone to ignore red.

**Why exact counts.** A count allowed to wobble by a few hides the loss of a few checks. Every check still runs; where the
number of things walked depends on dice, the walk is one check that names what it found, plus a floor on how much it walked.

**Why one whole run.** The second whole run of the same frozen tree found nothing the first had not, batch after batch, and
cost about 84 minutes. The rule keeps the second run wherever the first was taken on a different tree or missed a line.

## Lasting wounds (Batch LD) — 2026-12-05

**Why a fall should cost something.** A hero still down at a won fight's end got back up at a fifth of his health and missed one heal; a fall cost little past its own fight. A wound makes keeping a hero standing worth a turn, and gives the raises — the Revive Potion, Resurrection, Rise Again — and Rite of Return a second job: a hero standing at the end takes none.

**Why four, at random.** One for each thing a hero brings to a fight: how long he lasts, how hard he hits, how often he acts and how much he can cast. Drawn at random so a fall is a risk, not a known price, and small enough that a hero with one still plays his part.

**Why a limit.** Three cuts at most, and a fourth fall adds nothing: painful, but a wound never ends a hero's run on its own.

**Why three ways back, and the oldest wound first.** Gold at the Peddler, a choice at three events and a zone boss's fall, like the Decay's push-backs: the player decides what a wound is worth against a potion or an event's gift. The oldest wound goes first at every door; the Peddler and the events take it from the hero carrying the most, so the Peddler's button names it before it is bought, and a zone boss treats every hero's oldest.

**What it overturns, and what it costs.** The fall's standing rule (JD) said a fall does not last, for reasons the designer weighed then: a lasting fall lands hardest on a run already going badly, and falls breed falls. Lasting wounds keep that rule's floor, base heal and relics whole — though a Deep Gash lowers the maximum a hero opens against — and add a lasting cost on purpose. The treatments are the answer this batch builds; whether they are enough is a balancing question, parked with the figures.

## The Decay: one clock for the whole run (Batch LC) — 2026-12-05

**Why a clock.** Every pressure the game had lived inside a fight or a zone; nothing asked how the whole run was going. The Decay is the one pressure that carries: a slow first zone is paid for in the second and third, and fast, clean play is what keeps it low.

**Why steps and long fights.** A step is the run's unit of time, so every node counts, a shop as much as a fight. A long fight is the other way a run can be slow, and it only counts past a length a typical fight never reaches, so ordinary play is not taxed for its turns.

**Why a twist with no reward.** It reuses the bargain deck, which the player already reads, and it is the fixed modifier's shape: difficulty, not a trade. So it keeps that shape's limits too — never severity 5, never a burst opener — and it never meets a bargain: a fight the player bargained for keeps its own, and a twist laid on top would make the bargain's twist worth less.

**Why costs and harms grow, and not the gains.** A darker road takes more and gives the same. A loss of maximum health and an item taken are kept as they are: neither is a gold cost or a blow, and growing either would turn a choice's trade into a different trade.

**Why the push-backs cost something.** A free push-back is a reset button. The bosses push it back because beating one is progress; the ward and the three event choices each charge a price the game already charges elsewhere, so lowering the Decay is a trade the player weighs.

## Resolve: the heroes' pool (Batch LB) — 2026-12-04

**Why feats, not hurt.** The warband's Malice fills by what the heroes do to it; the heroes' pool fills by what they pull off — a kill, a Break, a Perfect press — so the pool pays good play and never pays for getting hit, which is the trap a pool paid in damage taken walks into (CZ §1's Blood Frenzy).

**Why free beside the action, one a turn.** The items' shape, already learned: a call is a choice made on a hero's own turn and it costs no tempo, so the pool is spent in the moment the heroes earn it, and one a turn keeps a full pool from being dumped at once.

**Why the caller's own pull waits.** Press On pulls every hero's next turn, but the caller's next turn is set by the action it has not taken yet; pulled at the call it would be pulled against now and lost, so its share is owed and paid once the action has set it.

**Why the heroes and not the companions.** A companion has no turn of its own and the moves' words say hero, so the three reach the four heroes; a companion is not cut, pulled or raised by them.

**Why Rise Again.** The designer's name was *Second Wind*, the Holy's card; two things with one name are the collision the roster sweep exists to stop, so the move is built under another name until the designer picks one.

## The Overrun: the warband's fourth spend (Batch LA) — 2026-12-04

**Why in the fallen body's place.** The field lays out at most six bodies, and every plate, click zone and neighbour reads the warband in formation order. A body that takes a fallen one's index and spot needs no seventh slot and moves nobody's neighbours, and the designer's option text said so: *in the fallen one's place*. The fallen node is hidden and kept rather than freed, so whatever still names it (a log, a ledger, a hero's mark) stays valid; it leaves `enemies`, which is what makes it *gone for good*: no Raise, pick or neighbour walks anything else.

**Why one function fields every body.** *As strong as any body in that fight* is a promise about scaling, and a second copy of the opening's arithmetic would drift from the first the day either moved. So the opening's per-body work became one function, and the Overrun's door calls it.

**Why the Raise first, and the lesser body.** A Raise puts the largest fallen body back; an Overrun replaces the smallest, so a caller that holds both keeps the most valuable corpse for a Raise it can make. The two never reach for one body, so neither is wasted on a body the other has spoken for.

**Why flat.** The JK brief priced it at the whelp's health, which JK found past the pool's cap from zone two's fifth slot at Warden; the designer took a flat 90, as the Rally and the Entrench are flat. The figure is provisional: balancing waits until the core systems are in.

## Reckoning: the fifth conjunction (Batch KZ) — 2026-12-04

**Why Ruin + Stunned (the designer's *The bill comes due*).** HS §4 designed Reckoning as Ruin + Broken, and Broken is a meter
(HU), so its Warrior's half had to be a status he already lays. Stunned is his, and in no other conjunction: every Warrior's
Pommel Strike lays one, and every Hunter's Snare Trap springs one.

**Why it primes, whatever the count.** The Occultist's payoff is the tenth stack's blast, which an ordinary fight rarely reaches
(AX §0). A Stun is a turn the body cannot spend, and priming its Ruin as it forms cashes the mark on that turn. No number is new:
the blast is the tenth stack's, at the bearer's next turn start as a primed Ruin's always was, and the stacks stay as they always
have.

**Why once, as it forms (Seize's timing).** What a conjunction does as it forms, it does once, through the status door
(`FORM_LAYS`, KU). A primer standing already is not doubled — one blast, not two — and with no Occultist standing a primer would
fizzle at the blast, so none is laid.

**Why the primer carries no source (KZ's reading).** A tenth stack's primer is laid with none, and Reckoning's is the same primer
through the same writer (`_prime_ruin`). So no hero's term reaches it (IL §1 keeps it apart from Sanctity's), and Downwind
would carry it no more than a tenth stack's: its carry reads afflictions (`DEBUFF_IDS`), and the primer is none.

**Why a sprung Reckoning blasts at once (KZ's reading).** A trap springs at its body's turn start, after that turn start has
read the primer, and the Stun's lost turn ticks a one-turn primer away — so a Reckoning a spring made would never blast. The
turn start reads the primer again below the springs (`_spring_primer_blast`), as Suffering's drip sits above the first read
(BU): a primer laid in a turn start's own pass goes off in it, on the turn its Stun costs. A Reckoning Suffering's drip
forms, above the first read, blasts at that read the same way.

## Foxglove: the fourth conjunction (Batch KY) — 2026-12-03

**Why Poison + Mocked (the design pass, 3 December).** Contagion was Poison + Bleed, and Bleed is a meter (HU), so its Warrior's
half had to be a status he already lays — Sunder, Stunned or Mocked. The design pass settled Mocked: every Warrior's kit holds
Mocking Blow, and the Hunter's Poison stays the class pair HS §4 named.

**Why the venom builds (the designer's *Venom builds*).** The half reads Poison's own step: a stack is what an application adds.
So no number is new — one stack on each of its maker's turns, Marrowfire's timing whole (JZ §1's for Rupture: its maker's turn,
or the bearer's own pass after its tick where no such hero stands).

**Why the stack leaves the timer alone (KY's reading).** The designer's words give the stack and nothing else, and Cocktail's
stacks already leave the timer standing. A refresh would read the venom as a new application; under a battle-long Mocked
(Vendetta's) it would keep the Foxglove standing, a stack a round, for the whole fight. Left
alone, the Foxglove ends with the shorter of its two, as every conjunction does.

**Why *Foxglove* (KY's name, the designer's to reverse).** *Contagion* is the reserved space's own word (HT §3a). Foxglove is a
hunter's plant and a heart poison, and no name in the game is near it.

## Marrowfire: the third conjunction (Batch KX) — 2026-12-03

**Why the fire eats the armor (the designer's *Fire eats armor*).** Of the four effects put on the design pass, it was the one that
makes the two halves need each other: a Burn reads fire resistance and never armor, so a Sunder does nothing for it, and a
conjunction that only added a Burn's damage to a Sunder's cut would be a damage dial. Deepening the Sunder makes the Burn the clock
the armor runs out on, and it pays every turn the fire keeps burning, as Rupture's Break does.

**Why Sunder's own figure, to the depth that leaves none.** The step is `SUNDER_STEP`, the step Rending Blows already deepens by,
and the floor is read off it (`BattleUnit.sunder_floor_depth`), so no number is new and a re-tune of Sunder moves Marrowfire with
it. Balance waits until the core systems are in.

**Why its maker's turn (Rupture's timing).** The designer's ruling for Rupture's Break (JZ §1) answers the same question: a
conjunction's own half is paid on the turn of the hero who made it, so a held body still pays, and on its bearer's own pass only
where no such hero stands. Marrowfire takes that timing whole rather than a second one.

**Why the first to form keeps its ingredient (KX's reading).** An ingredient joins one conjunction (KU), so a Burn inside a
Marrowfire is not free for a Chill. The alternative — the table's order re-deciding a standing conjunction — would tear one down
to build another, and is the designer's to choose (KX's RULINGS OWED).

## Downwind leaves a Frostbind alone (Batch KW) — 2026-12-02

**Why refused, not routed.** A Frostbind is two bodies on one chain, and a copy is one body. Routing it meant deciding which
body the copied end binds to, and every answer authored something the card never said: a one-way bond, a second chain, or a
third body on a two-body chain. Refusing it is the rule's own answer for a card's bookkeeping (the snare, the lock), and it was
the designer's ruling.

**Why at the card and not at the door.** The snare and the lock are refused where their cards lay them, with the carry held
around the lay, and the door still carries either when anything else lays it. Frostbind's binding is refused the same way, so
the three are one rule in one place; a refusal by name at the door would have been a second mechanism for the same thing.

## The draft label (Batch KV) — 2026-12-02

**Why now.** It was ruled to ship with the second and third conjunctions, because with one recipe there was nothing to look up.
With two there is — Chilled feeds both — and the draft is where a player decides what to build toward.

**Why the riders are labelled.** A synergy the draft card does not show is a coincidence, not a design (DH). Immolate and
Hoarfrost Armor lay their ingredient on whatever strikes their holder, and Stalking Horse a Cripple on one striker in its six-step
cycle, which is exactly how a player would build a Rupture or a Seize around them. What a rune, a talent or an engine adds is not
the card's, and a card whose own cast lays nothing, which only makes another card's landing land twice (Downwind), feeds nothing
of its own.

**Why the recipe, in the block's own form.** *Conjunction: Rupture (Burn + Chilled)* names the result and both halves, reads like
the lines above it (*Damage: …*, *Cooldown: …*), and is the same line on every card that feeds it — no verb to misread, no
pronoun, every name off the game's data.

## Seize: the second conjunction (Batch KU) — 2026-12-02

**Why a lost turn is laid as the game's one Stun.** The design says the target loses its turn; the Stun already costs exactly
that, and its branch already throws the declared move away, cancels a wind-up and lets the statuses tick. Laying it through the
status door means the one check that keeps hard control off an unbroken boss decides it too, with no second rule to drift.

**Why once, as it forms (KU's reading).** *Its turn* is one turn. A Seize that took a turn for every turn it stood would turn two
cards into a lock as long as the shorter ingredient's clock; a new Seize can still be built once one ends, which is a choice the
player makes rather than a lock that holds itself. Losing a turn each turn is the alternative, the designer's to choose (KU's
RULINGS OWED).

**Why Downwind carries the lost turn.** The Stun is the landing of the hero who completed the Seize, and Downwind's card copies
every harmful effect any hero lands, a Stun included (HU §3b): holding this one back would make the card's words false for one
Stun, and take a third exception the card's words owe the designer.

## The Hollow Crown: heed the Edict (Batch KT) — 2026-12-01

**Why a tempo check, beside the other four.** The Bone Shepherd asks whether the heroes can burst him down, the Withered Warden
who dies first, the Ash-Wrought Tyrant when the heroes spend their Break, and the Icewrought Titan who they thaw; the Crown asks
when they spend their cards. Every lineup can answer it: every basic attack is free, an item costs no turn, and the intent shows
the Edict a turn before it stands.

**Why a price and not a lock.** Silenced already locks one hero to its basic attack for a turn. The Edict forbids nothing, so a
card worth more than the health it costs is still the right play — a heal on a hero about to fall, a Break on a boss about to
break — and the question is the player's to answer rather than the game's.

**Why it never fells a hero (KT's reading).** It is a price the hero pays, not a wound anyone deals, as Branded's and Blood
Offering's are; a cast that killed its own caster would end a hero by a rule the player cannot read on the button. A toll that can
fell is the alternative, the designer's to choose (KT's RULINGS OWED, archived at LD).

## The Icewrought Titan: thaw the Entombed (Batch KS) — 2026-12-01

**Why a thaw check, beside the other three.** The Bone Shepherd asks whether the heroes can burst him down, the Withered Warden
who dies first, and the Ash-Wrought Tyrant when the heroes spend their Break; the Titan asks who the heroes thaw, and when. Every
party can answer it — every Cleric starts with Unburden, a Mage may draft Dispel, the shop sells the Cleansing Draught and
loot can drop one — and the chill chips on the heroes show where the Titan's blows will fall.

**Why the most Chilled hero.** The option named it: the Titan presses one hero at a time, so the pile on that hero is the clock
the heroes read. A taunt still pulls him, and a Broken hero among the most Chilled is still struck first.

**Why heroes only.** A companion takes no turn of its own, so a frozen one would lose nothing; the option said *a hero*, and the
game's words keep *hero* for the four. A hero any other body freezes thaws after one turn, so only the Titan's ice asks the question.

## The Ash-Wrought Tyrant: break the Verdict (Batch KR) — 2026-12-01

**Why a Break check, beside the other two.** The Bone Shepherd asks whether the heroes can burst him down and the Withered Warden
who dies first; the Tyrant asks when the heroes spend their Break. Every hero deals Break damage, so every lineup can answer it,
and the intent already shows the move a turn ahead, so the question is one the screen poses rather than one the player must guess.

**Why an ordinary declaration and not the older wind-up.** The designer's option said the Verdict shows in the intent like every
move, a turn before it lands, and called that turn the wind-up. The Brute's and the Hurler's wind-up would have added a turn the
Tyrant spends doing nothing and doubled the move's time, figures nobody chose.

**Why a Break spends the Verdict.** A Break throws a declared move away — the game did that already — and the Tyrant would simply
declare it again on the turn it lost; the option promised that a Break means the Verdict never lands, so KR read it as spending
the Verdict: the thrown-away Verdict starts its cooldown as if cast. That part is new, and it is KR's reading of the option.

## A Fleeting fight's turns, counted in the battle log (Batch KP) — 2026-11-30

**Why the log counts by the door's cut rather than typing its own.** Every line that said a status's turns printed the figure it asked the door for, which is the figure laid only when nothing shortens or lengthens it. Fleeting shortens every timed status longer than a turn, so the log was wrong on most such lines of a Fleeting fight. The fix is one count — the one the status door lays by — read by the door and by the log, so a rule placed in that count reaches the log too. A lengthening a source adds at the door reaches only the line that door writes: a Sanctity's turns the door's own, Emberkeep's double the Burn line.

**Why a line says what this cast laid, not the clock it finds.** A cast that lands on a longer standing status logs what it laid; the chip shows the clock. A line reports its own cast. Burn's total, Chilled's reset and the Open Line read the clock, as their words say.

## A Fleeting fight's turns, counted in the enemy's intent hover (Batch KO) — 2026-11-30

**Why the move keeps its words and the bargain speaks after them.** A move's words say what it lays in any fight; Fleeting is one fight's bargain. Rewriting each move's number for the fight would be a second copy of every figure, and where the hover has a status line it already counts the exact turns. So the line counts, the words stay, and the bargain's line, read off the modifier, says what this fight takes off — shown only where a line or the words state turns it cuts, so a move it does not touch carries nothing extra.

**Why a Brand and a Silence get a clause of their own.** Their words count the turns they hold a hero, one fewer than the clock the bargain cuts, so the bargain's sum read against their words comes out a turn long; beside them the line says what they hold here instead of leaving the sum to the player.

## The words match the game: Pack Tactics, a Brand's turns, a taunt, the attack line (Batch KN) — 2026-11-29

**Why Pack Tactics' words changed and its enemies did not.** The designer was asked who should get it and picked the words only: Swarm fights play as before. *Sniper* is the game's own name for the role its code reads, and the chip shows the player which bodies carry it.

**Why the icon counts the turns bound, not the clock.** A clock ticks at its bearer's turn start, before it acts, so outside that turn it binds one turn fewer than it reads. The player asks how many of the hero's turns it costs, and the attack's hover already answered that; the icon now answers the same, and turns over as the hero's turn opens and closes.

**Why the taunt cards kept their words.** Blood in the Water's own words already say *regardless of taunts*; the exception is told where the player meets it — on the taunted enemy's icon, in the glossary and on the combo — rather than on every card that taunts. Goading Roar's words changed because they named the wrong condition for a cut that still pays.

**Why one size down and then the short form.** The designer's rule for the plate (II §0.5) lets a figure take the next size down and no further, dropping its extra words rather than shrinking past readable; the attack line follows it, so KM's bigger line stays big — 10 at the smallest — and a spend's name is the extra. A second row would make a plate taller and move the warband's stack, which KM fitted between the Malice row and the DEBUG menu.

## Focus Fire's ranged units, a tier and a range on the hover, and two zones' own art (Batch KM) — 2026-11-28

**Why Focus Fire reads the range, not the `sniper` role.** The designer asked that it say *ranged unit*. The combo read the `sniper` role, which no healer holds though every healer attacks from range; worded *ranged unit* over that role, its words would have been false. So it reads the flag a parry and Tripwire already read, and the healers and the Stillwrought of a Poison Volley warband join it. The 15% is unchanged.

**Why the range is on the attack's hover.** Whether an enemy's blow can be parried or sets off Tripwire turns on it, and nothing on the screen said so.

**Why Alpha counts the tier, not the brute.** The designer asked that it read *tier 3 enemy*. Every tier-3 kind is a brute and every brute is tier 3, so nothing in a fight moved; counting the tier keeps the words true if the two ever part.

**Why elites and bosses say Elite and Boss, not a number.** The tier rule numbers the ordinary kinds 1 to 3, and the documents name the rest as elites and bosses.

**Why the tint stays on the map.** The designer's pictures are battle backgrounds; the map and event screens draw a tall picture neither zone has, so there the Forest's still stands in, tinted.

## A passive shows itself, Blood Tribute a passive, and a ready move first (Batch KL) — 2026-11-28

**Why every combo shows itself, not Blood Tribute alone.** The designer played a fight in which Blood Tribute never seemed to fire and Pack Tactics never seemed to work, and asked that *"when something similar to this happens"* the log, a chip and a float say so. A combo is a passive the warband carries: Pack Tactics was working, and nothing on the screen said it. One door serves both kinds, so a passive written later shows itself by going through it.

**Why a passive counts toward the tier.** The designer: *"passive traits can take the place of an ability for an enemy."* The tier is how much an enemy brings; a passive brings what a move would, so the Bloodcaller stays at two.

**Why a ready move comes first.** The designer saw enemies using one attack. Most bodies a player meets early are tier 1 and carry one move by the tier rule; a tier-2 or higher kind picked at random among everything ready, so its basic, always ready, came up about three times in four. The designer chose to see the moves: a move is used whenever it is ready.

**Why the zones were tinted, not their rosters moved.** The probe found every Frozen Plains kind only in the Frozen Plains; the zone wore the Forest's picture. A tint is the honest stopgap until the art exists.

## War Cry in each elite's own type, and a Brand's three turns (Batch KK) — 2026-11-27

**Why War Cry took the type of the blow it replaced.** KG gave the Frozen Plains' and the Drowned Barrow's new elites the Orc Chief's figures in their zone's type, frost and shadow, and KH gave the Forest of Old's Huntmaster its figures in nature. KJ put War Cry in each Maul's place untyped, which left three elites with one physical blow among their zone's typed ones. The designer's answer to KJ's question kept KG's and KH's rulings: War Cry is the blow it replaced, in its type. The Chief's Maul was physical, so its War Cry is.

**Why a Brand is laid for one turn more than its card says.** A status's clock ticks at the start of its bearer's turn, before it acts, so a Brand laid for 3 cost a hero two turns while its card said three. The designer kept the card's words: Rot Brand is laid for 4 and the hero pays on three. The card's figure can no longer be read off the data, which holds the laid count, so it is typed and a gate holds it to the laid count and to a Brand ticked as a turn start ticks it; and the intent hover says the turns a Brand binds, as it already said a Silence's, so the card and the intent hover say one thing. The chip on a Branded hero still counts its clock, one more than the turns left to pay, until the hero's turn begins, as a Silence's has since KJ (found and not fixed at KK).

## Enemy tiers, moves to play around, and a combo for every recipe (Batch KJ) — 2026-11-27

**Why the tier is the cost the builder already spent.** The designer asked that a tier set an enemy's power and its count of
moves. The fight builder already spends a budget on each kind's power, 1 to 3 for the ordinary kinds, so a tier that is that number
keeps one field and one answer: a tier-2 kind is a kind that costs two, carries two moves and stands in the second health band.
Two kinds moved up because the count would otherwise have taken what they are: a healer at tier 1 cannot heal, and the Rotfiend's
burst is the Rotfiend.

**Why the combos ride the recipe, not the kind.** A fight is a recipe filled from its zone's kinds, so a combo written on a kind
fires in every recipe that drafts it; written on the recipe it fires where the recipe's roles make it make sense, and a recipe
filled with an odd mix simply misses it. The combo's name stands beside MALICE so the player can see which question this fight is
asking. **Why The Rite heals free.** The designer's words are "every enemy heals to full"; paying it from the pool would make it
mostly a no-op late in a fight, which is not the threat the count on screen promises.

**Why the new moves' cooldowns are the designer's and not the line's.** JI's line prices a move's wait by how hard it hits against
its own basic. Most new moves hit no harder than the basic: what they buy is the mechanic, so the line would let them fire every turn.
The designer set each one's wait directly; the line still prices every other move but the four JO held at the data's figure (`check_ji`'s `HELD`).

## The Malice column, and Escape back to the map (Batch KI) — 2026-11-27

**Why a column.** The designer asked for the bar to be much thicker and noticeable, running down the right side of the enemy
nameplates. A six-pixel strip above the stack read as decoration; a column the height of the warband reads as the warband's own
gauge, and its fill rising beside the bodies that spend it ties the two together. **Why the words have a dark ground.** The
Scarlands' sky is red, and red words on it vanished in the pictures taken there. **Why it flashes.** A pool that moves only by a
few pixels at a time is missed; the flash makes each gain and spend an event the eye catches.

**Why Escape takes a choice on an event.** An event left unanswered opens again when the run resumes, so leaving one without an
answer would only defer it. Every event but four has a choice that does nothing; Escape takes that one, so the key never costs
the player anything they did not already decline. The four that have none have only one choice, which is what the key then
takes, as there is nothing else to do there.

## The Orcs to the Scarlands, and the Forest of Old's own enemies (Batch KH) — 2026-11-25

**Why.** KF and KG gave the two new zones enemies of their own and left the Forest of Old and the Scarlands sharing the Orcs, an
open question for the designer, who answered it: the Orcs go to the Scarlands, and the Forest gets enemies of its own. **Why
copies.** The designer chose copies so the Forest fights as hard as it does today: each new kind takes every figure of the Orc it
replaces, and what changes is who stands there, the damage they deal and what hurts them. Not every Orc has a copy — the Forest
keeps two kinds of power 1 where it had five, and one mender that raises where it had three — so its cheapest fights and the
Withered Warden's escort are thinner than they were. **Why nature.** The Forest's own kinds, the Bog Troll and the Withered Warden, already resist nature and are soft to
fire; the seven take that signature, as the Frozen Plains' kinds wear frost and the Barrow's elite shadow. **Why the Rot Behemoth
and the Grave Totem stay.** They are rot-and-root creatures, not Orcs, and they suit the Forest. **Why Shielding and Healing Wave
keep their names.** The warband's support logic finds each by its name, so a renamed one would never be cast. **What it costs.** A
run that does not draw the Scarlands — about one in four — meets no Orc, and the Forest fields twelve kinds where it fielded
nineteen.

## Each new zone's own elite, and the Drowned Barrow's mender (Batch KG) — 2026-11-24

**Why each zone's own elite.** After KF took the Orcs out of the Frozen Plains and the Drowned Barrow, the Orc Chief still led
every elite fight there, because every elite theme needs an elite and he was the only one. The designer chose a new elite for
each zone and a healer for the Barrow (KF's option (a)) over keeping the Chief or letting one Orc Shaman stay. **Why copies and
not new designs.** The copies keep the numbers the game has already been played and balanced on — the Chief's body, Rage and
four moves, the Shaman's three — so what changes is who the zone fields, while its types and resists, and the Barrow's new
healer, still change how its fights play; the designer ruled each figure that could have moved (the Maul's cooldown, the
healer's second attack, her Entrench's cooldown) to stay as the original's. **Why the zone's damage type and resists.** Every Frozen Plains kind resists
frost and is soft to fire, so its elite takes that signature; the Barrow's kinds share none, so its elite takes the
Blight-Speaker's, the zone's shadow caster's — and a hero whose spec resists frost or shadow now meets the zone's elite as he
meets its other kinds. **Why the Healing Wave keeps its name.** The warband's support logic finds the heal by that name, and the Sleetveil
Matron already shares it, so a renamed heal would never be cast. **What this changes in play.** The Barrow's fights could not
field Ritual or Lightning Storm, nor its elite nodes Elite Patrol, without a healer; now every theme can roll in every zone.

## A plate tells a buff from a debuff; a zone fields its own kinds (Batch KF) — 2026-11-24

**Why the frame reads the debuff list.** The game already had a word for a debuff — the list Iron Will counts and most cleanses
lift from — so the plate draws what the game already means. Three on that list no cleanse lifts (Broken, the Bleed warning, a
sticky Poison), and they stay debuffs: the word is the game's list, not a promise of a cleanse. **Why a third word, Cost.** Four
harms a hero's own card lays on him — Berserk's risk, Formless's recoil, Threshold's lock, a spent Overcharge — and a fifth with no
writer today, Boil Over's spent floor, are not on that list at all (no cleanse may lift them, Iron Will does not count them); framing them as harm is right,
and naming them apart keeps the debuff word the game's own, so their hover says *Cost*. **Why the display
chips are framed.** Most of a hero's buffs are drawn as display chips (a talent's or a card's figure), and Berserk's own pair would
otherwise read as an unframed chip beside a red one. **Why a frame and not a regrouping.** A chip keeps the place it landed in, so
the row does not reshuffle every time an effect lands or fades; the frame's thickness differs as well as its colour, so it reads
without colour. **Why heroes only.** On an enemy a status that is not a debuff is either its own boon or the party's mark on it,
and the plate cannot tell the two apart; the designer asked for the hero plates. **Why the Orcs left the two new zones.** They
came with the batches that wrote the zones (every kind in every old roster travelled), and in play the designer found them in the
wrong zones: they made the Frozen Plains
and the Drowned Barrow read as more Orc fights (the designer's playtest logs show fights there with no kind of the zone's own).
**Why the Orc Chief stays.** Every elite fight is built around one elite enemy,
and he is the only one; taking him out would turn those zones' elite fights into ordinary ones at an elite's reward, which is a
balance question for the designer, not a correction. The same holds for the Drowned Barrow's healer: its own six kinds hold no
mender, so outside the boss fight its fights heal only through a Rotfiend's burst and raise nowhere, and whether it gains one is
the designer's. **What this
narrows.** JS let every Orc travel to a new zone, JX gave each zone one roster with those Orcs in it, and JR's three hex carriers
were met more often partly because two of them travelled; each stands for the Forest and the Scarlands and no longer for the two
new zones.

## The Withered Warden: kill the grove first (Batch KE) — 2026-11-23

**Why a kill order.** JW's value is that each boss fight asks the party one question of its own. The Bone Shepherd asks for
burst. The Warden is a tank whose kit already tends its warband — Wild Growth heals one of them, Entrench hardens them all —
so its question is the other way round: leave the boss until it stands alone. The designer chose it over a Break-timing
fight (the Warden taking root, a Break tearing the root out) and a sustain fight (a poison that never wears off, which a
draft can leave a party with no answer to). **Why every damage source is cut.** A strike is cut where it computes its figure,
every other source before it prints and books, and the unit's two damage doors cut whatever still reaches them whole,
so a party that poisons or burns the Warden from the first turn meets the same question as one that strikes it; a cut on
blows alone would have made damage over time the way around it. Break damage is left whole: Break is its own word in this
game, and a Broken Warden is still a reward for the hits that broke it. **Why a display chip.** A status can be dispelled,
and a dispel would be a second answer the designer did not choose. **Why the bot learns it.** A sim whose bot struck the
Warden first would measure a party that never reads the chip, so the bot's mark passes over it while another body stands,
as a player's would.

## A relic belongs to one hero (Batch KD) — 2026-11-23

**Why only twelve relics are handed out.** The ruling is that a relic belongs to one hero, and JZ answered its two
questions: the after-victory heal and Mana, the fallen hero's recovery and Bottled Storm's opening floor stay every hero's,
as their words say, and the six that set up the run — gold, items, the shop, the elite's spoils — stay every hero's, as
ruled before CX. What is left are the
battle-spawn stats, which already ran once per hero. A relic whose effect helps every hero whoever holds it would make the
hand-out a click with one answer, which is the shape the talent tree's retired equip step was taken out for, so those
thirteen have no holder. **Why the figures doubled.** One hero holding a relic that used to help four gets a quarter of its
old worth across the heroes; at the old figures the twelve would have been the weak picks beside the thirteen that kept
paying everyone. The designer chose double over keeping the figures and over four times (the old total on one hero): twice
one hero's share is half the old total, enough to stay worth bringing without letting one hero carry four heroes' worth.
**Why on the map and not at the draft.** At the draft no hero has a spec yet, which is the moment *which hero* has the
least behind it; on the first map the classes are chosen, so the player hands Dragonbone Idol to the hero he knows will
strike most. **Why the save moved to v17.** An older build reads every key it knows and writes the rest away, so its next
save would forget who holds what; that is the one case a version bump exists for.

## CLAUDE.md's ceiling, its sixth run (Batch KC) — 2026-11-23

**Why the ceiling moved after HY said the re-measure would decide.** HY wrote that when the room ran out, a rethink of the
file's shape would decide what came next, not another run of the arithmetic. The rethink ran: the designer ruled at Batch IV
that the file takes no index and nothing is struck from it, because 112 of its 120 blocks hold a rule no gate fully holds,
and an index whose core is nearly the whole file routes around nothing. With the shape settled, the designer chose a raise
over splitting a subject out or removing the ceiling. HY's sentence stays beside the ruling that reversed it, as HN's stays
beside HY's.

**Why 580 and not a rounder number above it.** The method takes the file's size at the last close and adds ten of the largest
growth any batch has made since DK, then rounds down: a ceiling above its own derivation is one nobody trusts, and one within
a single batch's reach fires on whoever writes the big batch rather than on the file's condition.

**What it costs.** Every batch reads the whole file, so the bar is a bar on the read: at 580 KiB a batch reads up to 14.6%
more than at KB's close. The raise adds nothing by itself; the file grows only as batches write rules into it.

## Heal, and the Hunter's two new cores (Batch KB) — 2026-11-22

**Why the kit heal reads the Cleric's health now.** The designer's ruling: it is simply *Heal*, 20% of the Cleric's maximum
health to an ally, so a sturdier Cleric heals more, as with every other heal that reads the caster. Reading the target's
maximum had made it out-heal Holy's card on a large ally; on the caster's maximum it is a smaller share of the same
maximum (the Eleventh Hour doubles it on an ally below its threshold).
The name Ministration is kept for a later card, so nothing in the game is called that now.

**Why Volley pays in Bleed and climbs.** The designer's identity for it: the Volley Hunter kills with what the arrows leave
behind. A flat payment a hit is what a multi-hit card already gives; a payment that grows with each arrow makes the length
of a volley matter, with no chain and nothing carried between turns, and Bleed's bleed-out ignores armour, so against a
heavily armoured enemy the Hunter fills the meter rather than chipping the health. It is the Sharpshooter's opposite:
volume into a meter that only climbs, where the Sharpshooter turns chance into spikes.

**Why the Ambusher overdraws.** Enemies show their next move, so killing one before its move lands removes that move: a
burst now, paid for with a later turn, is worth more than the damage. Each copy costs the card's own pace, so the trade is
the timing and not free damage, and the cap keeps the Hunter from vanishing for several turns. A copy is worth what its
arrow is; that the Ambusher leans to heavy single shots where Volley wants many small arrows, two different drafts, is
KB's reading of the price, not the designer's words &mdash; the two runes may sit on one Hunter.

**Why the Tracker and the Skirmisher became ordinary runes.** Their rules are kept; only their slots moved to the two new
cores, whose rules the designer wrote in conversation.

## The kit cards' new figures (Batch KA) — 2026-11-17

**Why the five kit cards were re-priced.** The designer's ruling (JZ's ruling 1, accepted as recommended; the pricing JZ's): every
Mage and Cleric holds these cards, and four of the five were written below the cards of their own role in their class's pool
&mdash; Magic Missiles' Break under even Magic Bolt's, the ward and the cut under the shields and mitigations beside them, the
heal under the heals. Each was set beside its role's median, per cast, per Mana, per initiative and per cooldown turn;
Consecration was already level and stays. The shield and mitigation figures rest on an assumed blow rate, not a measurement.

**Why Ministration now out-heals Holy's Heal on a large ally.** It reads the target's maximum and Heal reads the caster's, so
at 35% it pays more than Heal on an ally past about 172 maximum health and less on a small one. The comparison that kept it the
lesser came from the class-wide *weaker* rule, retired at HD §1, so no standing rule keeps it under Heal; the designer's figure
is kept and the comparison is put to the designer.

**Why the Tracker and the Skirmisher keep their places for now.** Their new names are JZ's recommended pair, which the designer accepted (JZ's ruling 2), but the change they
are named for gives their two core slots to Volley and the Ambusher, and those two have a direction each and no rule. Making the
two runes ordinary first would leave the Hunter four core runes where every class holds six, so the names wait with the change,
and the two cores' rules are the designer's to write, one rune at a time; KA brings the cards each direction names and the
machinery each can ride, so the batch that builds them can build the whole change.

## The rulings answered (Batch JZ) — 2026-11-17

**Why a Rupture ticks on its maker's turn.** The designer's ruling (JY's ruling 2, accepted as recommended): a Rupture's Break
rode the burning body's own turn, and the Cryomancer's hold takes that turn away, so the one combination built to grind a meter
never did. Ticking on the turn of the hero who made it lets a freeze and a fire build work together instead of cancelling. Only
the Break moves: the Burn keeps its own clock, as every ingredient keeps its own rule. A Rupture nobody standing made &mdash; an
enemy's, a sourceless one, or a fallen maker's &mdash; ticks on its bearer's turn as before. A Rupture's clock still runs on its
bearer's turns, so a maker slower than the body pays fewer Breaks than before, and a held body pays until it Breaks.

**Why Aper's order is an ordinary charge.** The designer's ruling (JY's ruling 5): with the boar alone, Kill Command spent the
turn for nothing. The charge it already makes beside the hunter is its whole identity &mdash; the every-third stun &mdash; so the
order is that charge, counted toward the stun, and the two pack cards take the boar for a hunter whose rune brought it.

**Why the three engines show a count.** The designer's ruling (JY's ruling 7): Momentum, Channel and Sanctity paid on a step the
player could not see. Bloodrage and Lethal Aim already put their live figure on their chip; these three now do too, as the steps
built against the cap.

**Why the rune-trade event is retired.** The designer's ruling (JY's ruling 11): the event that traded a held rune for two of
lower rarity could not be built while runes have no rarity, and the Peddler already turns a rune into gold, so the idea is
retired rather than re-specified. The other ideas from the same ruling wait for the designer's shape.

**Why per-hero relics will be handed out on the first map.** The designer's ruling (JY's ruling 12, accepted as recommended; the reason CX's and JY's): a relic that belongs to one
hero is best given when the player knows what each hero has become, which is after the classes are chosen; the four hooks &mdash;
the after-fight heal and Mana, the fallen hero's recovery and Bottled Storm's opening resource &mdash; keep paying every hero, as
their relics' texts already say.

**Why a talent stays inside five edges.** The designer's ruling (JY's ruling 13): the twenty-seven built talents already stand
inside them &mdash; the run's setup is a relic's, an engine's meter is the engine's, the class passives and the basic attack are
off-limits, and a talent counts statuses without naming one &mdash; so the next talent is written to the same shape.

**Why Long Draw is balanced for the player.** The designer's ruling (JY's ruling 9, accepted as recommended; the reason GE's and JY's): the bot presses at a flat rate no player
plays at, so a rune priced for it would be priced for nobody; the drain stays as it is.

## The stages (Batch JX) — 2026-11-15

**Why a zone can stand at any stage.** The designer's ruling of 15 November: the zones are for variety, and what a fight asks is
the stage's. Every enemy's figures already followed the stage &mdash; a multiplier read at the stage and a ladder inside it &mdash;
so what had tied a zone to a difficulty was where it was allowed to stand (two zones only at the first and third stages, two only
at the second) and which roster it fielded there (an opener's and a finale's). Lifting both makes the stage the one thing that
scales the difficulty, and makes every run a fresh draw of places; each zone's boss and kinds keep their own base figures.

**Why a run never meets a zone twice.** Variety is the zones' whole job, and a zone drawn twice in three stages spends a third of
the run repeating itself. Three different zones of four keep every run new, and every zone still turns up in three runs of four.

**Why one roster a zone.** A zone that brought different enemies at different stages would carry its difficulty in its roster,
which is the coupling the ruling removes. The union of the old opener's and finale's kinds is the zone's identity at every stage,
and the stage's multiplier and the tier's budget, not the roster, set how hard a fight is meant to be.

**Why the Bone Shepherd's Soul Leech cools.** A second damaging move is the bigger blow and waits between uses &mdash; the rule every
enemy's kit follows &mdash; so making Soul Leech an ability rather than his basic gives it the line's figure and the line's wait, and
Bone Smash takes the plain swing Soul Leech used to be.

**Why the Rally-or-Entrench floor is gone.** The designer removed it (15 November) without a reason given. JX's reading: a boss's
kit is built to its own fight (the standing value set at JW), and a floor that put a borrowed Rally into the Shepherd's four moves was
the floor speaking, not the fight.

## The Drowned Barrow (Batch JW) — 2026-11-14

**Why every boss fight asks its own question.** The designer's value, set on 14 November: a boss that is only a bigger body of
the warband is beaten by the same play that beats the fights before it. A fight that asks one question &mdash; here, *can you
deal enough damage fast enough* &mdash; gives the player a strategy to find, and gives the boss an identity no figure can. The Bone
Shepherd is built to it first; the three older zone bosses and the end boss are revisited later, one by one, so the value is recorded where it binds
every boss authored from now on.

**Why the Shepherd's healing is paid from Malice.** The warband's pool is its whole economy: every heal it casts costs a point
of Malice a point restored, which the heroes' own damage and the warband's deaths fill, so the warband is taxed and never out-heals what it was given.
His Soul Leech heals on that rule, and his Call the Drowned is the warband's Raise, so healing himself and raising his dead
draw on one bar &mdash; and a long fight is what fills it. That is the damage check: the bar is his clock, and the heroes' own
damage winds it.

**Why the Rotfiend bursts only once it is badly hurt.** A body that kills itself at full health on a random turn would be a
coin flip, not a choice; one that bursts as it is dying makes *kill it from above half in one go* the answer the zone asks for,
and its death fills the pool a kill's worth the Shepherd can spend to stand it back up &mdash; the zone's loop, as the designer
described it.

**Why Submerge lasts its turns even though the Lurker acts.** The record wanted it to end when the Lurker acts; the warband
cannot choose to do nothing &mdash; a body with nothing to declare swings its basic attack &mdash; so it would end at once. It lasts
its three turns instead, and it is cast once a fight, only while another of its warband can be targeted, and the Lurker surfaces
the moment none can: so whatever lives can always be reached, and a fight never stalls on a warband nobody can aim at.

**Why Black Rot never runs out.** It is the zone's attrition, the other half of the damage check: the record asks for a disease
cleansed as Fester is, so it stands until a cleanse lifts it, stacking with every application. It reuses the stack counter, the turn-start pass and the debuff
list, with an arm and a tick of its own (a stack an application and no clock, Ruin's shape), and takes a share of the hero's own
maximum health, which no status took before.

## Four kinds for the Forest of Old (Batch JU) — 2026-11-10

**Why rot opens the Forest and grave closes it.** The record asked for kinds *for rot and grave* and counted them per roster; the
Forest has two rosters, its opener and its finale, and the six names split three and three by their words — the Mossback, the
Blight-Speaker and the Fen Lurker of rot, the Grave Husk, the Carrion Pack and the Barrow-Sworn of the grave. Rot opens (the wood
going bad), the grave closes it (what the wood holds underneath).

**Why each family to one roster and not to both.** The warband for a fight is chosen from every warband that spends its budget
exactly, and the map lists them all for every fight node as it is built. Each kind a roster holds multiplies that list — one more
kind in the Forest's opener made the list about 1.3 to 1.5 times longer, and all four in both rosters about three times — so a
family to each roster is half the cost of all four everywhere.

**Why the choosing was changed, and why nothing it chooses moved.** Even at two a roster a Forest map took half again as long to build (0.94 of
a second against 0.59, in JU's probe), and one check ran within three seconds of its time limit. The walk now drops a branch the moment its budget can no longer be spent exactly, and builds no copy until a
warband is found; it lists the same warbands in the same order, so the same die picks the same one, and a Forest map builds in 0.80. A walk that lists them all is
still the shape, and it will not scale to ten more kinds a roster: picking a warband without listing them all is the structural
answer, and it would move the dice.

**Why each new kind is built as an existing one is.** The record had every kit derived from rules already in the tree and no figure
set as a target, and named no role, so each name's role was read off its words and the kind patterned on the nearest existing kind
of that role, carrying that kind's every figure. What a kind adds is only what the rules derive: the second blow sized at JI's line,
its cooldown and its spend's at the line's band. The designer tunes by playing.

**Why the Mossback and the Carrion Pack, and not a lighter pair.** The line prices every heal on the median body and every Rally on
the median basic attack. A heavy tank and a fast skirmisher sit above both medians and the two lighter kinds below, so both stand and
no existing kind's cooldown moved.

**Why the Blight-Speaker lays Fester.** A hexer's blow lays a hex, and its pattern's lays Sap; *blight* names the rot hex.

## The Frozen Plains (Batch JS) — 2026-11-09

**Why a candidate and not a fourth slot.** A run is three zones, and every zone runs the same sixteen slots, so a new zone is a
second candidate for a slot an existing zone holds. The Frozen Plains takes the two the Forest holds, the opener and the finale, so a
run is one of four shapes and the Scarlands keeps the middle.

**Why every run draws.** Until a pool held two, the draw was moot and the switch that turned it on was the simulator's alone; a
second candidate a player can never meet is not content. So a slot of two draws for every run, the player's and the simulator's
alike, and the simulator keeps one arm: holding each slot to its first zone, the old road.

**Why these figures.** The brief gave each enemy its role, its shape and what its second move lays. The rest was set against the
enemy each stands for elsewhere — slower, better armoured, frost-hardened, weak to fire — and against two figures the cooldown line
reads, the middle health and the middle basic attack of the whole warband: three of the new enemies sit under each and three over,
so adding them moves neither, and no existing enemy's heal or spend cools differently. Each second move is the least damage that
clears the line, as JN's and JO's raises were.

**Why the Titan's freeze rides a blow.** A hero already loses a turn to `frozen` when it lands; riding a blow, the freeze meets
everything a blow meets — a Block, a miss — and everything a status meets — Ironclad, Hallowed, a cleanse — so nothing new decides
whether it lands.

## Three hex carriers met more often, and the record put right (Batch JR) — 2026-11-09

**Why the carriers, not the hexes.** The playtest asked which enemies lay which hex, and the answer was that the hexes are on the
right enemies and those enemies are rare. A fight's bodies come from a theme's role pools filled from the zone's roster, every
exact-budget combination equally likely, so a kind's frequency falls out of the rosters it sits in and the roles it fills —
there is no weight to raise. The Grave Totem and the Rot Behemoth each sat out of one roster, and each takes it now; the Orc Hexer
already sat in all three, so it takes a second role instead, *sniper*, the Orc Archer's — a ranged caster, two of whose three
cooling moves strike. Folding the three hexes onto commoner kinds' free damaging moves would have used more machinery and read wrong:
Sap is a hexer's curse, and a Whelp casting it reads as a bug.

**Why a citation is the text.** A line number decays every time anything above it is edited, and nothing in the tree notices; a
quoted line in its function decays too, but visibly, because a reader who looks finds it gone. So the documents quote, and a gate
holds them to it.

## The party's three answers, built (Batch JQ) — 2026-11-07

**Why a kill that denies, rather than a drain.** The complaint the warband arc came from was that bursting a body down fills the
pool that pays to undo the burst. A drain riding a blow would have fought the pool's level; Forsaken fights the cause — the kill
that feeds it — and makes it a choice: mark one body, then burst it, and its death feeds the warband nothing. The damage term is
left alone on purpose: a tenth of the damage dealt still fills, because that loop is the one the designer said they liked, and it is
not a kill. A death clears every status, so the mark dies with the body and a Raised body stands up unmarked; marking it again is
the cost of a Raise, read the other way.

**Why the cleanse aims at a hex first.** A single-pick cleanse that rolled could shed a Bleed while a Gall cut every heal that hero
received. The hexes are what the warband lays on purpose, each riding a damaging blow, so the cleanse that can take one should take
one. Where no hex stands, the most turns left is the one costing the most if it stays. The hexes are a written
list of four, not a derivation: nothing in the data marks the family, and a list that says so is honest where a list called derived
is not.

**Why the punish reads the cooldown and not the move's worth.** A move's worth is a gate's arithmetic (JI's line), not the game's,
and moving it into the game would make a second copy of a figure the rules allow one of. The cooldown is the data's own proxy for a
big move — the line sets it. The CD chip counts down only moves already used, so the plate's hover now names the declared move's
cooldown before it lands, and the player sees the trigger before choosing the card. It is an ordinary attack, as Hunt is, so a
Block, a miss and a crit meet it like any blow.

## The count gets fights, and the party's three answers are read out (Batch JP) — 2026-11-07

**Why a count reads only the fights where the warband attacks.** A fight whose warband's attacks are switched off is one no warband
move — a blow, a hex, a heal or a spend — can fire in (only Malice still fills, off the heroes' blows), so a count over it says how often the tests switch the attacks off, not whether the code works. The gates that
switch them off need to: each walks a whole road, or holds a board still, and a wipe would end the road before the screen it checks. So the
count keeps the fights and reads only those the warband attacks in, and says how many — a figure without its denominator is not a count.

**Why the dials are written down and not pulled.** The warband was raised in two batches and the party's healer cut, and none of it has been
played. Balance is the designer's, judged by playing, so the batch's part is to make each reversal exact and cheap — the keys and the figure
to return to, written where the change is recorded — and to leave the pulling to play.

**Why the readout quotes every door.** The brief's own premises about which side a mechanism belongs to have been wrong in both
directions, and were again here: a hero declares no move, so a Break discards a declaration only on the warband's side. A door quoted at
source can be checked every battery; a door described cannot.

## Break gets a price, and the hexes ride blows (Batch JO) — 2026-11-06

**Why Break is priced on both sides of the line.** A filled Break bar costs a hero his next turn, so a point of Break damage is worth a hero
turn's damage over the bar it fills. The line compares a move with its own basic, and the basic lays Break too; pricing it on one side only
would be two prices for one quantity. So the raised moves whose basics carry a heavy Break fell under the line and rose, and the three whose own
Break is heavy still cleared. The bands the price would move on moves no brief named are held for the designer, because a cooldown is a magnitude.

**Why a hex rides a blow.** A hex replaced a blow and was worth less than the blow it replaced; riding one, it is a reason to fear the blow, not
a turn the warband wastes. The line prices what a move deals and none of what it denies, so a hex on a blow is unpriced, as Sunder and Exposed
are — save Fester's tick, which is damage and priced as a Burn's is — and each hex's blow carries damage enough to be worth casting on its own.

**Why balance is the designer's.** The designer's floor (JO §0): balance is judged by playing, a batch's only job is making sure its code
works, and a plain count of whether a mechanic fired stays, as correctness.

## The eleven kinds get a move worth taking (Batch JN) — 2026-11-06

**Why the second moves were raised in damage, not given a bigger status.** Four batches of the warband's arc found that anything
costing the enemy a turn made the game easier or did nothing, and that a status is worth less than a blow. Ten kinds' second moves
were worth less than 1.4 times their basic, most of them less than the basic itself, so a player had nothing to read in them. Raising their damage until each is worth 1.4 times the basic is
JI's own line applied to the moves it left under it: each now strikes harder and waits, the trade the player is meant to see.

**Why the line still prices no Break damage.** Three of the raised moves are Break moves — a hero whose meter fills loses a turn — but
nothing in the project converts Break damage into the damage the line is written in, so pricing it would have needed an exchange rate
invented mid-batch. It is named and left for a ruling.

**Why the Cleric's cut sits at the bar itself.** Every gain of Mana in a fight passes one door, the one Sap already reads; cutting
the drip alone would leave the cards that refund Mana whole, which is one door of several. The bar a Cleric carries into a fight is not
a gain, so the cut is armed after it is loaded.

**Why Boil Over stopped scaling with Attack.** The designer asked for a flat figure a point of Rage, so the dump grows with the bar
alone. On the census board it now beats two of the best ordinary turn, which the dump rule forbade; the rule records that it is
superseded for this card rather than being deleted.

## What the arc did, and what it cost the deck (Batch JM) — 2026-11-05

**Why the arc was read whole.** JI, JJ, JK and JL each read themselves against the batch before, on four different paired
populations, so their figures cannot be chained: two leaned easier and two harder. The only reading that says what the warband's
systems did to the game is the tree before them against the tree after, on one line, by seed — so that is what was driven, and the
difference was split at JL's tree to show how much of it is the arc and how much is Gall's move.

**Why Gall moved and widened.** On one hero, Gall denied less than half a blow and went to a kind the heroes met in one fight of twenty. On the
Orc Archer it meets the heroes in about a quarter of fights, and on every hero it denies the party's healing for three turns — the
event it was built to be. Priced as an area blow is priced, it crosses twice its carrier's basic by a hair and cools 3; the record
says how near the cut it sits and what convention decides it. **Measured alone it did not make the game harder** — it leans the other way, inside the noise: every Gall is an arrow the Archer did not shoot.

**Why the played arm closes one divergence and names the other.** A player holding relics fills the draft's three slots, so the arm
opens with three drawn as the boss's unlock draws them; a player's crest choice could only be modelled by an order nobody has
measured, so it is named, with what measuring it would take. The figures are absolute and describe the bot's play of the game with
its bargains and relics — closer to a player's game, not a player's game.

**Why five cards and not twenty-five.** Each of the five is touched by name by something the arc built. Each is read against its own
*none* on the tree that lands, and against the same card on the tree before the arc, run by run, so a move is measured and not
inferred from two readings on one seed block.

## The spend costs no turn, and the warband learns four hexes (Batch JL) — 2026-11-05

**A body's turn was worth more than anything the pool could buy with it.** JK's spends each took a body's turn, and JK's drive read
the warband's blows a fight falling (−0.68 ± 0.24); the brief read the same of JI's cooldowns and JJ's heals, which neither drive
measured, and a cooldown takes a move away rather than a turn. JL keeps everything JK built and moves
one thing: what a spend costs its body. A spend rides the move the body declared and is bought first on its turn, so the body loses
nothing by it; one a turn, braked by its cooldown and the policy's one live Rally and Entrench. It stays a declaration rather than becoming a side's action, so the player
reads it coming on the nameplate and the pool still sets its price aside.

**Why hexes that take capacity, and why they carry so little of the result.** Pressure is absorbable and capacity is not, so the
four cut what the heroes absorb with: healing, resource, tempo, and a stack that must be answered. Priced by what each denies off
the census — one hero's healing over three turns is a small thing beside a blow — two of the four come in under the cooldown line,
and their carriers meet the heroes seldom. The drive says the game is harder past two errors, and that the free spends and the Rally's two bodies carry it.

## What the warband buys with its Malice (Batch JK) — 2026-11-04

**A pool needs buyers on every kind, or it teaches that it does nothing.** JJ's pool was given about 280 a fight and spent 13,
because only the healers could spend it and two fights in three held none. JK gives every kind something to buy — a Raise for three
of the menders, a Rally or an Entrench for every kind — as a move on its own list rather than a side-level action, so the selection that
chooses every other move chooses it, the player sees which body bought it, and the cooldown line every move is priced on prices it.

**Why it is not measurably harder.** A spend is a move, so every Rally or Entrench is a blow its body does not strike, at a
support cast's delay, and what the pool spends on it no longer pays a heal. A Rally's clock counts down before its bearer acts, as
every buff's but Eye of the Storm's does, so the brief's two rallied turns needed a clock of three: JK's first draft laid two, paid one rallied blow and
priced two, and both outside readers caught it. With the Rally whole, every outcome the brief named reads a tie, and the pool
spends 38.0 a fight against the 50 the brief called hungry. The picker waits for three standing bodies to rally and for none
entrenched to entrench; that, not the prices, is what the brief's own test points at, and the brief ordered no tuning, so the
levers — a hungrier picker, a spend that costs no blow, larger figures — go to the designer.

**Why no Overrun.** Nothing in the game puts a new body into the turn order once a fight has opened; the warband is laid out once, by
its size. A companion joins off the order. Building that path is a batch of its own, so the spend went to the record, named, rather
than in quietly.

## Malice, and what it pays for (Batch JJ) — 2026-11-04

**Why the warband pays for its heals in what the heroes do to it.** A heal that costs nothing undoes damage for free, so the only answer is to delete enemies one at a time. Paid for out of what the heroes deal, a heal can never outrun the damage that bought it: the warband heals a tenth of what it is dealt, a kill's worth and the waste, and no more. The party cannot be out-healed, only taxed.

**Why the price is the health restored on the body healed, not a fixed figure.** A Healing Wave restores 20 on a Grave Totem and 75 on a Bog Troll. A fixed price set on a reference body would charge the troll's heal less than half of what it gives. Paying the health the body actually gained keeps the one-for-one true on every body, and the part of an overheal the body could not take costs nothing. **A heal on a body under Blight the Well restores nothing** (the card turns it to damage), so by the same rule it costs nothing, and a pool that is low never keeps the card from firing.

**Why a declared heal sets its price aside.** An enemy declares a turn before it acts. Two healers choosing on one pool could both declare a heal the pool can pay once, and the second would fall back to an attack on its own ally. Setting the price aside keeps the telegraph honest.

**Why the reading is the fill's shape, not its size.** Two of the three ways the pool fills arrive with a death, so it is too low to pay a heal early in a fight, when a heal would matter, and full once the bodies that wanted healing are gone. That is a question about when Malice arrives, which the designer decides; the batch tuned nothing.

## The warband gets cooldowns (Batch JI) — 2026-11-03

**Why the line is the enemy's own basic.** A move's weight only means something against what the same enemy does when it does nothing special. A 40-damage blow is an Orc Brute's basic and a big move for an Orc Whelp, whose own basic deals 26, so each move is priced against its own enemy's basic attack. A heal is priced at the health it restores, so a big heal waits as long as a big blow does.

**Why 1.4 and not 1.5.** Two moves stood just under 1.5, Reckless Lunge and Tyrant's Verdict, and the next move down, Wretched Bellow, stood at 1.37. A line drawn in the gap names the moves that are plainly bigger than a basic and stops before the ones that are only a little bigger. The gap is narrow: a companion on the field lets the Bellow's area blow reach five, which would lift it past the line, so the rule prices the four heroes.

**Why the selection skips a cooling move instead of swapping it for the basic.** Swapping would make the basic the answer every time a big move was cooling, even when another ready move was the better pick. Skipping keeps the choice among the moves that are ready, as it was before, with one more reason a door is closed.

**Why a chip on the plate.** The plate is where the player reads an enemy, and a cooldown is only useful to a player who can see it. The chip shows the fewest turns until a move is back; its hover names each move.

**Why Encumbered was left alone.** It already read every unit on the field, so the warband's new cooldowns made it two-sided with no change to the card. Its grade is a sim figure taken before, and a card re-read while the warband is still changing would be read again two batches later.

## The rising shape, and both ceilings (Batch JH) — 2026-11-03

**Why two core runes on every hero.** A condition true of every party reads no choice, and one true of a single party is a lottery ticket for the rest. Two cores on every hero who stands is a thing every party can build toward, and the longer a run goes the more of it there is, so the rune is the payoff the pool did not have.

**Why its figure is in the payload.** The other crest runes carry theirs there, and a figure in a payload rides a save as it was built. If the pool ever wants figures a re-tune reaches in a saved run, that is a change to every crest rune at once, not a difference in one.

**Why the fight that decides is the first one it pays in.** A rune is priced in the unit it acts on, and this one cannot act in a run's first fight: nobody wears two cores yet. Before it first pays, the wearer and a none whose dice match play the same game, so the first fight it pays in is the one place the two can be set side by side.

**Why the none has the rune struck.** A party wearing a rune never rolls it again, so a none that still rolls it is playing with one more entry in every drop, shop and event. Struck, the none plays the wearer's game until the rune changes it.

## Communion, the first rune since HP (Batch JG) — 2026-11-03

**Why a crest rune's figure answers to a floor.** The pool's own two ends say what works: Tithe pays about 13% of a Break blow on nearly half of hero turns, and Dirge about eight-tenths of a percent. A floor between them says a condition has to happen often enough to be felt, and a figure that would have to pass the pool's largest is a condition too rare, which no number repairs.

**Why the card does not read *every hero holds a core*.** Every hero takes one at class selection, so that sentence is true of every party from the first turn unless a player unslots one. A condition true of every party reads no choice, the failure a party rune is written against, and the floor's quotient on it is under the talent tree's bare 10%. What the words reached for, a party that has built up its cores, is real and it rises through a run, but it is a shape the door lacks.

**Why a lineage's core and not a found one.** A player either holds a named core or does not, so its uptime for him is nearly all or nearly nothing. Read on a population, a found core looks rare and earns a large figure, and a player who took that core at class selection would then be paid the whole of it all fight. Conviction's lower reading comes from three incumbent parties of which one holds it, so its figure is close to what the rule of thumb wants for a party that builds for it. The same reading is nobody's uptime, and the record says so.

**Why a fall still moves it.** A fight keeps what it opened with, so nothing in a fight writes a core. Its holder falling is the one thing that can change the condition inside a fight, and the key counts the heroes who stand.

**Why it ships reading no outcome.** It pays, and a fight shows it: the same opening fight ends about 7% sooner. Whether that turns into runs won is past what sixty runs can read, and the brief ordered it shipped either way.

## The cut, the read-outs, and the verification put right (Batch JF) — 2026-11-02

**Why a conditional effect is priced on who finishes.** A rune's figure is what it pays while its condition holds, and a player meets it only as often as the condition does. Dirge's 45% looks like a large number until it is multiplied by the hero turns it gets where runs finish in numbers, under 2%. Read on a rung where no run finishes, the same rune looks like it holds a sixth of the game, and nobody there sees the end. So the uptime is read where runs finish, and no figure moved: no magnitude fixes an uptime that small.

**Why the settled ties are named at all.** Nothing about them is open. They are named because a reader who meets *a tie* in a grade's row should know that error was read as if the arms were independent, and that each pair was checked to sit in one band, or for Ambushed, against its covariance.

**Why a party's shape is not a second gate.** A requirement the player chose into is known at the pick, so a weight on it does honest work. A requirement about what just happened is chosen by nobody and fires rarely, and that is the one a weight must not make rarer still.

**Why the verification is put right rather than trimmed.** A cut worth five per cent is not worth a derivation that was wrong for batches. The readers found what the recon could not, so when time is short a recon goes and a reader stays. A tool that clears a read gets a control of its own for the same reason a gate does: the first run of `pos_seq.py`'s found a move it read as unmoved.

## The trace sized, the ceiling cut, the runes priced (Batch JE) — 2026-11-02

**Why the relics reach the hero who fell.** A party with three healing relics sent a standing hero out at 65% and a hero who fell at 20%, so the gap widened with every relic found, and that is a penalty on earning rewards. A fall should cost the same thing every time. JD's own measurement could not show this: its bot opened with no relic and few gained one, so the gap it read was nearly all the base. Read with three relics at Warden on the same seeds, the same hero fell again in the next fight 33% of the time when he took everything, 58% when the relics passed him by, and 40% now, so the re-fall follows the gap, and so does how long a run lasts: at the gap of 45 runs were shorter past two errors on both rungs, and at 15 they tie the old rule.

**Why the third zone's boss restores.** `advance_zone` runs only while a zone follows, so the end boss, the one fight the run is built toward, took the whole of the carry through an accident of a condition. Under Ambushed on the incumbent, the end boss stopped taking runs: JD read five lost there, JE none, and four of the five finished.

**Why Ambushed is pooled and not chosen.** Neither arm is the sharper instrument, and a tie at a cut had landed on both sides of it. The mean is pooled; the error keeps the covariance, because the two arms ran one seed block.

**Why the Cairn is at 12.** A weight gates how often and a requirement gates when; a boon that already needs a fall to have just happened should not be rare inside that as well.

**Why the crest runes stand.** They were chosen for a few turns and a won fight on the reference four runs about thirty hero turns after the first fall, seventeen to twenty after the Cleric's, so *a few* was wrong. What is rare is the condition. Nothing read here shows any of them overpriced, and a figure is the designer's.

## The fall repaired, the seven disposed (Batch JD) — 2026-11-01

**Why a fall does not last.** The question had been parked for twenty batches as structural, and JC's read-out showed five of the seven things it priced needed a figure and not a fall that lasts. Only the Cairn and the map's Revive Potion needed one, and buying those two would have re-read every grade and every completion figure in the project, all of them measured with heroes returned after every won fight. The rate says who a heavier ruling lands on: a fall is rare on the populations that finish a run and common on the ones that do not, so a lasting fall is a penalty aimed at parties already losing, and falls would breed falls.

**Why the 35% was the thing to repair.** Every living document had promised the floor. The code said 35% because of the order of two lines, a floor and then a heal that read `hp > 0`. Passing the heal by him gives a fall a cost past its fight with no body on the map, so no save version moved, and nothing that reads a hero at 0 health between fights had to be built.

**Why the floor stands though it breeds a little.** The reason against a lasting fall was that falls would breed falls, and on the same seeds the one-fight version does too, on a small scale: +0.18 ± 0.08 falls a run, the same hero falling again more often, and three finishes in 120 lost, each to a wipe in the fight after a hero was carried in. The designer's ruling stands and that figure goes beside it; it separates this ruling from a heavier one in degree, not in kind, and Cairnmoss Poultice is the way out it left open.

**Why a hero raised inside the fight takes the heal.** *A hero who falls walks out at the floor* cannot be true of a hero who stood up at 50%. A raise is the answer to a fall, and the mark names what is left unanswered when the fight ends.

**Why Cairnmoss Poultice lifts him and the Knucklebone does not.** A penalty you can buy your way out of is better than one you cannot, and the rule makes a common relic legible in one line. The relics on the victory heal lift everyone but him; this one lifts him.

**Why a second call to `_die()` could not simply be stopped.** It was running the death callback twice, which reads harmless on a hero, and sweeping the Break the blow on the corpse had just laid, which nobody had written down. `revive` does not clear `broken`, so a bare guard would have raised him Broken. A body already down takes no Break now.

**Why the divisor is a prior.** It is a fit to three readings with a spread and an edge, and the better account of Ambushed, the gross less the arm's own healing, needs the arm the price was meant to replace. Keeping it as a prior keeps what it is good for: a figure before a value is built.

## The deck closed, the queue reopened (Batch JC) — 2026-11-01

**Why the target went and no card did.** The deck reads 7 / 7 / 4 / 3 / 4 against the 5 / 5 / 5 / 4 / 4 it was aimed at, and the designer ruled that the target is what is wrong. It was written down before a single modifier had been priced and it assumed a grade is authorable: choose a severity, build a card to it. JB proved it is not: Ambushed reached the 4 it was aimed at, and Outpaced, Porous and Fractured landed two, two and three grades under it, not through bad building. A grade is a property of the mechanic, found after it is built. So nothing comes off, nothing more goes on, and twenty-five graded modifiers is a good deck; a table written before the instrument existed is no reason to change one. The figure is kept here because the record says what was true when it was written; no living document states it.

**Why pressure stops short and capacity does not.** The party's healing took back half to two-thirds of what Ambushed added at eight and nine turns, so the rules that only add to the blows or reorder them stop short of the top of the scale whatever their figure, and every modifier at 4 or 5 does something else: it takes from what the party absorbs with, it scales with the party's own action, or it outruns the recovery rate. The brief's table called the first of those capacity, *healing cannot restore what a body cannot hold*, and that is Rot's shape alone: Overgrown opens a body short and leaves its maximum whole, and Wasting is a tick healing can answer. The rule says what each does, and Wasting stays the hard case: a drain, the deck's costliest, filed there because it is sized on the body and not on the blow. That is what makes the axis table read as it reads, and why it never showed a gap: the absorption axes reach 5 and the pressure axes stop short, tempo's one 4 being a burst and not a rate. The brief said tempo stops between 1 and 3, which was true of JA's table and is not of JB's, and it said *any pressure*, which is one arm's reading (Porous's healing answered a fifth), so the rule says both.

**Why no 4 on the turn order, Break or a barrier, and why Porous's range is not driven.** The first is a reading: each of the three stopped short. The second is a design reason, not a measured one. The only values left for Porous run toward *barriers do nothing*, and two-fifths taxes a mechanism where zero deletes it; a 3 is not worth removing a mechanic from play for.

**Why the census keeps a divisor.** Both of JB's prices missed, and both misses are diagnosed: Ambushed's gross was read on every warband turn when the turns the card hands out land nearly twice that, and Porous confused a capacity with an absorption. Corrected, the gross runs about two and a half times the reading. It is three readings, so it is cheap to break, which is deliberate, and it has an edge: at eleven turns Ambushed read 1.64, because past what the healing can answer nothing is left to divide by.

**Why a tie is not resolved upward.** Two standing rules collided at every cut: a grade may not understate a cost, and a cut inside two errors is a tie. Read one way the first means a modifier takes the grade its error bar could reach, and every reading is inside some error of some cut, so over enough batches the deck ratchets to all 5s. It bars grading below what was measured, never below what the error permits.

**Why Ambushed left the fixed band by a field and not by name.** A fixed encounter is a tax with no reward to price against, so it should draw the mildest shapes, and a burst opener takes the party's opening turn where the fight is hardest. A rule with no affordance for what a batch needs gets broken, so the affordance is built: the next burst card inherits the rule with no brief. The field is `opening_burst` and not the brief's *a cost that lands before the party acts*, because Overgrown, Rot, Parched and Hoarfrost all land at the spawn, before anybody acts, and two of them are in the band; what Ambushed alone does is hand the warband free turns. Outpaced puts it first as well, and adds it no turn.

**Why the seats' line is not the brief's.** The brief's words said a card that moves a hero to act next does not move him ahead of the warband. The four live seats walk the warband too, so in an ordinary fight that is exactly what they do; and under Outpaced a seat in a span with no enemy due goes first as well. What holds is narrower: under a modifier that puts the warband first, the card cannot move a hero ahead of a warband turn that modifier put first. A longer line promised the seat the front of the heroes' turns, and under Ambushed that is false: a hero seated during the run lands on his slowest opening when it ends. Written bare the sentence would have been false in most fights, and it would have read as a rule. The pronoun went for the text standard's reason.

**Why the fallen hero is three tables and a stop.** The ruling prices seven things, and it is a difficulty ruling that cannot be made from a desk. The reads put it in reach; building any of it would be making it.

## The four (Batch JB) — 2026-10-31

**Why the one-sidedness promise went.** The sentence was *nothing in the deck binds one side*, with its rule beside it: *a modifier that binds
one side is a difficulty slider, and the rung is already the difficulty slider: a bargain changes the fight, it does not change the odds*.
JA's census showed the deck could not keep it: Thin Air and Encumbered charge the warband nothing, Parched and Warded nearly nothing, because
the warband has no turn-start drip, no cooldown on any of its 50 abilities, and two Rage bars. No re-cut of those cards fixes that; only
rebuilding the warband would. So the distinction it was reaching for is stated properly, and it was never about sidedness: **a bargain may
not pay the party; whether the warband feels it too is a question of flavour, not of fairness.** A card that binds the party alone and says
so is a difficulty slider with a measured price, which is an honest thing to deal. A card that reads as binding both sides and binds one is
the same defect as a modifier named for the opposite of what it does. What the deck promises now is what it can keep: every modifier in it
costs the party, and the severity says how much.

**Why IP's sentence went.** It read *a rule keyed on a quantity the two sides do not produce equally pays the side that produces more of it*,
and every one of the twenty-one measured against it: both damage bonuses sit on a quantity the heroes produce six times over and cost them, and
three penalties on what the warband holds more of cost them too. The reason is that the measurement is one-way. What is read is the party's
health at a fight's end; the warband's output writes to that directly, and the party's only through a shorter fight. So the rule that replaced
it, in the same place, says what writes to that health: a rule costs the party when it adds to the warband's pressure on the party's health or
takes from what the party absorbs it with, and the share sets how much the party's own output claws back, never the sign. The share stays a
practice, because it says whom a rule touches.

**Why Inverted left, and its shape and reading, so it is not re-invented.** *Speed is read backwards. The slower a body, the sooner and the
more often it acts.* Built at the one speed door: `effective_speed` returned 100 × 100 over the speed, statuses included, so a mirror about the
average speed moved the whole schedule where a factor moves nothing. The designer chose the whole of speed over the natural stat alone. Sixty
fight-seeded runs on the reference four read **-1.08 ± 0.32: it paid the party.** The reference party's slowest body is its healer: the Cleric at
85 went from 9.32 to 13.62 turns a bargain fight and healing rose from 206.9 to 329.1. **The rule above did not predict that**: the prediction
applied it and said the card costs. The rule speaks to what adds to the warband's pressure and what takes from what the party absorbs; this added
to what the party absorbs, and the warband's pressure on that arm was not read, so the arm neither bears the rule out nor breaks it. Its sign
follows the party's speed order, so a party whose slowest hero is not its healer might read it the other way. It is removed, not disabled, and §2b's reserve took its place.

**Why Outpaced is Cruel Order's rule and not its return.** The reserve is the rule IN built as Cruel Order and IO removed for being one-sided:
in each span of one basic swing at the average speed, every enemy due acts before any hero due, each side in its own order, and speed still
counts across spans. §0.1 removed the reason it left. The designer gave it a new name, because the card is the rule, not the history. It reads
a 1 on the reference party and a 2 on the incumbent, and the grade takes the higher: the warband's turns do not rise, only their order inside a span.

**Why Ambushed names the Hunter.** His passive reads *Always attacks first in every fight*, and a class passive outranks a modifier (IO §0.5).
Every party holds a Hunter, so a card saying the warband strikes first would be false in every fight it was dealt. The designer kept the rule
and changed the words: he takes his opening turn, and only then does the warband take its run. When the run ends the heroes' clocks move on by
the time it took; otherwise every seed left behind would hand them their turns back in a burst and the card would cost nobody anything.

**Why Ambushed is 8, and took five arms.** On the reference party eight read a 3, eleven a 5 and nine a 4. The curve bends because the party's healing takes up the first of the
damage and then stops: it rose about 90 at each value. But a grade is the highest cost on any population, and on the incumbent nine read +15.07, a 5, which would have made it Ruin's alone and filled
nothing at Warden. Eight reads +12.02 there, a 4 by 0.20. So the card is the brief's own figure, graded on the population that pays most. Ruin's warbands hit 1.3 times harder and its bosses
can draw it, so that population is the one the grade should answer to.

**Why Fractured is the meter and not a rate.** Break has no recovery rate: a Broken body loses one turn and its meter empties. The designer
weighed a body that never acts again, which is the brief's words but a dead hand for a hero and a board that could only end by forfeit, and took
the meter: the body gets its turn back, but stands one point short of full, so any Break damage Breaks it again. It reads a 1 on the reference
party and a tie on the incumbent, whose heroes the warband almost never Breaks. The share of the meter a recovery empties is the handle, and it
is already at its limit.

**Why Porous reads a 2 where the census said a 4.** The price was what barriers absorbed, cut by three-fifths. But most barriers never hold all they
could: at two-fifths of its face value a barrier still eats most of what it would have, and absorption fell 37%, not 60%, and the party healed some
of the rest. The figure was read at 0.4 alone. A straight line from no card reaches about +3.5 at no barrier at all, and what the barrier lost cost
reaches about +5.6: neither is a 4, whose floor is 6.88, and neither was driven.

**What the census's two prices taught.** It priced Ambushed at eight turns at 10.2, and the reference party reads about 6: two errors, in opposite directions. Each of the
run's turns landed about 18.9 at the door, almost twice the every-fight 10.47 the price used, and the party heals back half to two-thirds of it. It priced Porous at 7.9 and it reads 2.09. A share says what is
produced; a cost is the margin left after what the party absorbs. The census names who a rule touches, and it does not price a rule.

## The shares, before the four (Batch JA) — 2026-10-30

**Why Leaden.** IZ re-keyed the card from a factor on every speed to a flat amount added to every speed, and the amount that cost
the party was a subtraction (-30), so its old words read *Everyone acts -30% faster* — a slow-down stated as a negative speed-up.
The designer renamed it for what it does: a flat amount off every speed takes a larger share of a slow body's speed than of a fast
one's, so the gap between fast and slow widens, and the card says so — *the slower a body already is the more it loses*. The
constant is named for the card (`LEADEN_SPEED_ADD`, IT §2a) and nothing about the mechanic moved: -30, floored at a tenth of a unit's
own speed, and IZ's drive reads the same 23 of the first 48 turns changing hands on the renamed tree. **The id stays `frenzied`**: a
save names a modifier by its id, and the project's one rename path is the cards' (`RENAMED_CARDS`), so the display name moved alone
rather than inventing a second path; the chip wears the card's own letters, `Ld`. **The brief's reading that the party is the slow
side of the field did not hold**: the census reads the heroes faster at their turns (98.5 against 90.8 on the reference party, 116.8
against 92.2 on the incumbent), so a flat amount takes more of the warband's speed than the party's and the subtraction still costs
the party — the words are true of the mechanic; why it costs is not the share of speed.

**Why Fleeting's words are the code's.** Fleeting moved to three turns off, and measured in the deck it costs the reference party +2.29 ± 0.26 points of health at a bargain fight's end — a 2, a tie by the test with IZ's lever point (+3.10 ± 0.32). The brief gave it the words *every
effect lasts one turn*, on the reading that three off with a floor of one leaves every status a single turn. The status door's census
says otherwise: of every status the party benefits from laid for a positive count, 8.2% on the reference party (6.1% on the
incumbent) were laid for five turns or more and keep all but three of them, and the battle-long ones — Chilled from a hold, a
barrier, Snared, Ruin — are untouched by the rule. The designer chose the true sentence over the short one: *Every status applied
lasts 3 turns less (never below one)*, which is what the template has always said at any value but one.

**Why the shares come before the four.** Grade 4's empty slots want new rules, not harder numbers, and the last three rules removed
or re-cut each taught the same lesson a batch late: the Hungering Dark fed the side that deals more damage, Tinderbox could not
charge the side that deals the fire, and Dull Edge's crit was the warband's more than the party's where it counted. So the shares of
every quantity a rule could key on are measured first, on both parties, and kept as a table the next author reads before writing a
figure. **What the table says is not what the three failures suggested**: the heroes produce most of nearly everything (damage six to
seven times, healing eight to fifteen, the resource two hundred), the warband holds more health and more armor, and tempo and turn
order are near even — but on the instrument the scale is set on every one of the twenty-one modifiers costs the party, bonuses on the
party's own quantities included. The share says whom a rule touches more; whether it costs the party is what the touch does to the
party's health, which the warband's output moves directly and the party's own only through the fight's length.

## The placing, two re-keys, and a removal (Batch IZ) — 2026-10-27

**Why the sharper reading replaces the blunter.** IY ruled that a grade takes the highest cost measured on any population, so a
modifier that costs a fuller build more is graded by that build. That rule is about populations, and it was being applied inside
one: Encumbered had a run-seeded reading of 1.72 points and a fight-seeded one of 0.74, both of the default four, and the higher kept
it at a 2. Two readings of one population are two estimates of one fact, and keeping the higher of two estimates is a ratchet —
every re-read could only raise a grade. So the fight-seeded reading replaces the run-seeded one, and the re-reads came first: of the
eleven IX called free, four were costs the old instrument could not resolve (Slick Footing 0.71, Fleeting 0.92, Bloodletting 0.80,
Brittle 2.00 on the reference party), and three of those had their handles turned at IY when nothing needed turning. They went back.

**Why Dull Edge was removed rather than re-keyed.** Its built shape: at the spawn every unit's `crit_bonus` lost `DULL_EDGE_CRIT`
(0.05 until IY, 0.1 after), floored so a unit's total crit never went under zero, and a companion summoned mid-fight was not stamped
again (it copied its hunter's already-lowered crit). IY's slope is 1.452 points of health per unit of crit, so the handle is worth
**0.15 points per ten points** of crit chance, and at its floor — every unit's base crit gone — it read -0.54 ± 0.24: it paid the
party, because the warband's crits cost the heroes more than their own crits pay them. At that slope a grade 2's 2.48 points is
about 170 points of crit (2.48 / 1.452) — some 210 from where the floor read — and the floor is already every unit's base crit gone,
so no value of the handle reaches a grade. Crit is a quantity every build makes, so no population is
keyed to escape it and none would read it differently: no population saves it. Removed, not disabled, on the Hungering Dark's
standard; a save naming it loads with that option dropped.

**Why Tinderbox was removed too, and what it was.** Its built shape: at the spawn every unit's `type_dmg_bonus["fire"]` gained
`TINDERBOX_FIRE_PCT` (0.25 until IY, 0.75 after) — the Emberheart relic's typed-damage hook, which stays. The rule names fire, so it
was read on the party whose strikes carry the most fire: the default four with the Pyromancer for the Cryomancer, 15.9% of their
strike damage fire against the reference party's 5.3%. On them, at +75%, it read **+0.24 ± 0.23** — no reach on the population its own
rule names, which is the stop condition. The derivation says why: the heroes dealt about twelve times the warband's fire, so *every
fire strike +75%, whoever deals it* fed the heroes far more than it charged them — the Hungering Dark's shape (IP §0.2), a rule keyed
on a quantity the two sides do not produce equally. A fire rule authored again names both sides' shares before its figure.

**Why Frenzied subtracts.** A factor on every unit's speed divides every turn's delay by one number, so the timeline rescales and no
turn changes hands — IY's reach test found no value of the multiplier that cost anything. An amount added to every speed helps a slow
unit more than a fast one, so it moves the order; which side it favours was measured. Thirty points — the old 30% stated at the average
speed of 100, the same step as an amount — read a tie; three hundred paid the party (-0.70), so the add helps the heroes and the
subtraction was driven: thirty off every speed costs them +0.60 ± 0.26, a grade 1. The floor is a tenth of a unit's own speed, so
nothing stalls. Its words were not touched, so they now state a slow-down as a negative speed-up; that rewording is the designer's.

**Why Warden's band stayed.** The brief's rule: a band move the measurement cannot tell from none moves the band (the repetition fixed
for nothing), and one that makes the rung materially milder stays, its cost priced. Wanderer's bands on Warden ended its bargain fights
5.78 ± 2.16 points kinder, so the band stays and every Warden offer's gambles are still Rot and Overgrown. Moved, Warden's bands would
have been Wanderer's, and the rung's twist — its safe slot less mild — would have gone with them. Grade 4 holding two is what the
measurement leaves to be authored.

**Why the changelog was cut a batch early.** IZ's own entry would not have crossed the 400 KB bar; the brief ordered the cut ahead of
the documents so the documents land on the cut file, and a cut taken by procedure before the bar is the sequence FG designed.

## A grade is the highest cost measured, and nine handles turned (Batch IY) — 2026-10-26

**Why the test binds before the band.** A band narrower than two standard errors of the reading that sets it is not a grade:
the reading cannot tell the band from the one beside it, or from nothing. IX's first band ended at 1.70 points of health, and its
paired error was about 0.7, so a grade 1 could not be told from no cost at all. A grade is now earned in two steps: a cost must clear
two standard errors of zero, and only then does the band it lands in decide its severity. That emptied grade 1 before the nine were
measured again, and IY's sharper instrument is what filled it.

**Why a grade takes the highest cost measured.** The same modifier can cost two sets of heroes very different amounts: Deadened
costs the untalented reference four 0.54 points and the talented incumbent
5.23, because the incumbent's plan is Break and Deadened takes Break away. A grade that took the
lower reading would deal Deadened as a price the incumbent's player pays several times over. A grade that takes the higher one
can overprice it for an untalented team, and the reward follows the grade, so overpricing pays. So **a grade may overstate what a
modifier costs and may never understate it**, and its row names the population and the batch whose reading set it.

**Why nine handles were turned toward one target.** A modifier that costs nothing can be too mild, or keyed to something the
reference party does not do. Turning each one's number by one step and measuring again gives its slope, and the slope is what a
placing needs: where grade 2's centre sits on that handle, or that no value reaches it. The step was chosen by rule (a reduction
doubled, a bonus trebled, a share's reduction doubled, Hoarfrost against a fight's length), so the values are the instrument's and not a
judgement. The placing against the slopes is the designer's.

**Why the sim seeds each fight, not only each run.** A modifier's cost is measured fight by fight, but pairing was done run by run,
and a run parts from its twin at its first bargain fight. Seeding every node and every won fight's spoils from the run's seed pairs
the dice at the unit the cost is read at: the paired error fell to 0.55 of the unpaired (run seeding gave 0.94),
and the costs read with it tie with IX's. The warbands were already paired, since the map composes them when a zone is generated;
what the fight seed pairs is the dice from each node on.

**Why Frenzied stays where it is.** At three times every unit's speed it still costs nothing (§3's reach arm,
-0.27 ± 0.15): a speed-up on every unit rescales the
timeline and changes nobody's turn order. No value of its number can make it a cost, so it was not turned; whether its rule is
re-keyed is the designer's.

**Why the glossary's count went behind a door.** The sentence that says how many modifiers every road deals is a count of the
grades, and IX deleted it rather than keep a number that moves with every re-grade. A count a door can compute belongs behind a
door: `Run.figure_modifiers_dealt_beneath_top()` counts it, and the sentence reads it through a token.

## The baseline's own error bar, and why the free modifiers are free (Batch IX) — 2026-10-26

**Why a severity is a band of cost and not a rank cut at fixed counts.** IW's ladder showed the deck's costs, above the cheapest
level, rising a step a little under double the last — a scale nobody designed, read off the measurement. A rank cut at fixed
counts moves modifiers by where the counts fall, and IW showed two of the four cuts landing inside a cluster; a band of cost moves
each modifier by its own figure. So the boundaries are the midpoints between the measured levels' costs and every grade falls out
of its reading, and the counts are whatever the costs make them.

**Why the scale names a party.** The same modifier costs an untalented party ten times what it costs a fully talented one (Thin
Air), because a talented party has a second source of what the modifier takes. That is a feature — difficulty that depends on the
build — and one number cannot carry it, so a grade is what a modifier costs one named party, the one a screen could resolve, and a
modifier whose cost swings by more than a band between parties says so in its words.

**Why the baseline got its own error bar.** Every cost is a difference from it, so it is the one figure the others mean nothing
without. An arm that measures nothing happening is still an arm, with a seed, a count and an error, and every other arm is set
against it run for run. Pairing turned out to buy little: a run parts from its twin at its first bargain fight.

**Why the cheapest modifiers were measured one side at a time.** A modifier can be free because it is too mild, or because the
enemies' half of it pays the party back — the shape that sank the Hungering Dark. The two want different repairs: a number turned,
or a rule re-keyed. Laid on the heroes alone, none of the seven showed the second shape, so each wants its number turned. Two of
them move the healing a fight takes rather than the health it ends at, so a number turned on them is turned against this party's
healing — which is the one party the scale names, met again at the repair.

**Why the six were taken out of the deck rather than left at severity 1.** A modifier that costs nothing has no band to stand in;
leaving it graded would deal it as a price the party never pays. Taking it out of every band changes what the rungs deal, and the
bands were read rather than widened to make up for it: the free modifiers come back when they cost something.

**Why the scale's first band is a warning as well as a grade.** Two standard errors of a paired cost at sixty runs are about
1.3 points of health, and a severity 1 is about 0.9: the instrument cannot yet tell a 1 from no severity.
Reading one cleanly wants about 113 runs an arm — recorded so the next re-authoring is measured at a count that can see it.

## The ladder with resolution, and the deck's middle (Batch IW) — 2026-10-25

**Why the ladder was measured on a population a screen chose, and not on more runs.** To tell five grades apart the readings
have to spread at least four times their two standard errors, and on the party the deck had always been measured on — all
twelve lineages fully talented, at Ruin — nineteen of the twenty-three modifiers cost so little that they crowd into a few
hundredths of the party's health. More runs shrink the noise only with the square root of the count: halving it costs four times
the runs and buys a decimal place on a quantity that is nearly the same for every modifier. A party the bargains actually hurt
spreads them apart at the same count. So nine candidate parties were screened on five modifiers each, with the criterion and its
floor written down before any of them ran, and the full ladder was measured on the winner.

**Why the screen's criterion was written before it ran, and why a second one was written beside it.** A floor chosen after the
readings is not a floor. The brief's ratio reads the spread of five readings including the cliff — Wasting — so a party with a
deep cliff and small noise reads high however its crowd bunches; the ratio of the four above the cliff reads the crowd itself.
Both were fixed before the screen; the brief's decided the winner, and the second could only have asked for a second ladder.

**Why no grade moved, though the measurement re-orders the deck.** On the party the screen chose the deck spreads over more levels and several modifiers sit far from their grade. But two of the four places the counts cut fall inside a level — the modifiers either side of the cut cost the party the same — so a re-cut would move them across a boundary by noise, which is a grade changed without its measurement. The rule for that was written before the ladder ran; the grades the measurement does not support, and which party the deck is ranked by, go to the designer.

**Why the three spine names were confirmed rather than re-opened.** For eleven batches the reports, the gates and the recon called
a Cleric on that spine *a Hierophant* without anyone deciding to — eighty-four of that spine's ninety-two mentions. A name the
project's own writing took up as the thing's noun has already passed the test a new name would have to pass.

**Why the lane lock hands out another lane instead of refusing.** A rule saying *one gate a lane* would be broken the first time a
batch needed to run its gates side by side, which every batch does. A refusal with no way forward is the same rule in a lock's
clothes; a refusal that runs the launch in another lane removes the race without removing the habit.

**Why the zone switch is the simulator's.** A player chooses his party and his build, never his zones — the run draws them. A
switch that changes what a run contains is a measuring tool, so a real run with it left set plays the run it drafted.

**Why the eleven figures were a drive of their own.** They are a natural run's figures — the bot's own bargains — at their own rungs
on their own parties; the ladder forces one modifier on every bargain of one party at one rung, so it reaches none of them. Re-driven
on IV's own seeds on today's tree, they read exactly what IV's second arm read, which is what makes them re-takes and not new numbers.

## The sim's own figures, and the last of the plumbing (Batch IV) — 2026-10-25

**Why the bot answers a cache through the player's door, in his order, and not through a shortcut that lands the same rune.**
A sim may choose worse than a player — that is a policy, and it carries its reason. Where the rune goes, what it costs and what
is asked before it lands are rules, and a second copy of a rule in the sim is a second game the moment either copy changes. So the
door moved out of the screen, where the sim could not reach it, and both call it. The order is part of the door: rolling a draft
with an engine the player would not hold yet draws a different offer, so a cache answered before the draft measures a different
party even when it pays the same rune.

**Why the figures it moved are marked, not re-taken.** The batch that authors the deck's middle has to measure the ladder anyway,
and a measurement taken twice is waste. A mark costs one sentence and says three things the next reader needs: that the figure
is stale, by how much, and who owes the re-take. A known-moved figure left unmarked is the stale claim this project spent ten
batches retiring.

**Why every environment read is a row, not a fix to the two that were found.** The two leaks were found by a close-read's luck,
and the sweep found three more beside them. A table of every read, each with its guard or its reason, turns the next unguarded
switch into a red instead of another close-read's luck.

**Why the index question closed by a count.** A rule a gate holds can be routed around; a rule nothing holds has to be read. When
112 of 120 blocks hold one of the second kind, the core of any index would be nearly the whole file, and an index that routes
around nothing costs its upkeep for no read it saves.

**Why the state file's index gained population rows.** A trigger names a subject; a brief that asks about a kind of thing — every
claim, every pick, every figure the sim took — matches no trigger, because the kind's members are scattered across blocks that each
name their own. A row a kind, derived from what the briefs actually asked, is where such a brief finds them.

**Why a rule and its gate are settled by the code.** They are two descriptions of one behaviour. Seniority picks a winner without
looking; the code is the behaviour, so whichever describes it stands and the other is the defect.

## The claims, and what the ruling needs (Batch IU) — 2026-10-24

**Why a constant holds its card's figure rather than one less.** Nine constants held one under what their card states and added the
one where they were applied, so the relationship between the number and the words lived in two places: the card's arithmetic and the
apply's. A re-tune moves the text by the right amount only while the two agree, and nothing made them agree. Holding the card's figure
and applying it bare leaves one copy. Renaming each for what it held was the honest alternative and it lost the door — the card would
have read *constant + 1*, arithmetic where a figure should be read.

**Why the bot pays the player's price.** A sim stands in for a player and may play worse — that is a policy, a constant bias that
cancels when two builds are compared. A price, a cooldown, a cap or a door the bot meets differently is a rule, and a sim playing by a
different rule simulates a different game. So the swap is built once, for the player's button and the bot alike, and every other
place the bot's game differs is listed, so the next one is found by reading a list rather than by accident.

**Why the claims count ended instead of being counted again.** A backlog counted for ten batches and never repaired is a figure that
asks nothing. Every claim left with a disposition, the remainder named with what each waits on, and two ceilings hold what is left: a
repaired claim's false words cannot return, and a sentence about a symbol the code no longer has fails until it is read.

**Why every rule was matched to its check.** A rule a check holds can be routed around; a rule nothing holds has to be read. The
census turns the question of whether the rule file needs an index from a judgement into a count — and the count says nearly every
block holds a rule nothing fully checks.

**Why the routing is a written step.** Two batches piloted an index and read by window and grep instead. The index's value is not a
smaller read; it is a correct one, and a correct read is only shown by writing down, before the work, what was routed and why.

## The strike, the eighty literals named, the positional family, and the alarm's fence (Batch IT) — 2026-10-23

**Why a constant's name says what the figure is, and why two equal literals are usually two constants.** A naming pass's risk is
not the naming; it is collapsing coincidences. Two literals that happen to share a value — a Good and a Perfect figure, two cards'
turn counts — are moved by different re-tunes, and folding them into one constant makes the next re-tune move a card nobody meant
to touch. So a figure is one constant only where a re-tune would move both (Killing Frost's freeze and the Chilled pile's ceiling
are one figure: the fourth stack freezes and no fifth can land), and the re-tune is the test. A name that says where a figure is
used goes stale the day it is used a second time; a name that says what it is does not.

**Why the catalogue reads its figures through a door.** Of IQ's 171 false facts in the design document, 140 sat in present-tense
prose — the strip could not reach them. A figure the document states and the code decides drifts the first time one side moves and
the other does not; read on both sides by an instrument, the drift is a red the batch that caused it meets. The worked examples a
text picks (*at 6 stacks*) are named as inputs, not figures, because no code owns them.

**Why a window is cut by its subject.** A fixed-length read from an anchor is a positional read of its end: it passes while the code
it was written against holds still and asks nothing once that code grows. Cutting a window where its statement's indentation
returns, or at its subject's own named end, makes the read follow the code.

**Why structure is fenced.** An alarm whose bar the alarming thing can set is not an alarm. A one-time structural section, fenced and
named, can be told apart by a gate, so it does not raise the bar every later batch is measured against; a section a gate cannot
identify is a batch's writing.

**Why the index carries a stamp.** A routing table that drifts from its file routes with authority it no longer has. A stamp of each
block makes the drift visible the moment the block changes; it cannot make the batch re-read the row, which stays the batch's.

## The load door's five answers, the pilot, and the history strip (Batch IS) — 2026-10-22

**Why a removed card is dropped, when IR kept a name it did not know.** A card the game no longer has is a card the player no
longer has either way; kept, it holds a slot and shows a button that does nothing — the invisible wrong the rename map was built
against. IR kept every unknown name because it could not tell a card removed on purpose from a name a defect wrote, and keeping
it kept the evidence. The removal map separates the two: a name it holds is a removal the repository can point at a commit for
(Flash Freeze at DR, Observance at CG), so there is nothing to preserve; a name in neither map is still evidence and is still kept.
The drop is said on the map's arrival, the surface a load already speaks through — which is why the toast learned to wrap: it
was one line, and a second note ran off both ends of the screen.

**Why a stale payload is rebuilt from today's definition rather than mapped.** HR §0's rule is right — a payload rides the save
as built, so the run you resume is the run you were playing — and its reason is narrower than its words: it protects a payload
the game can read. Deepening Hex's old field cannot be read and cannot be converted (a threshold of 8 is not a subtraction of
2), so it paid nothing in silence. A card's name has no pointer to its successor, so it needs a row; a payload's field can be
checked against today's definition, which names its own fields — so the door needs no map, and catches the next one without a
batch remembering to add a row. IQ's guard on a payload's `add` was one case of this, and the derived test took its place.

**Why a split hands out a remainder instead of rounding each share.** Three readings were on the table: floor each share at 1
(a 1-damage blow on four bound heroes bills 4 — a fourfold multiplier on small blows, against the party), floor nothing (a blow
under the bind count costs nobody anything — a gift to the side dealing small blows, which is the warband), or distribute exactly.
Only the third is true to *split evenly* and cannot be gamed either way. The remainder goes to the body it fell on first, then in
party order — deterministic, so the gates read it again, and no die. One Soul's split and Chain Ignition's already worked so.

**Why Mantle keeps its pick and changes one word.** The ten narrowings at IR were never about the word: each was a cast on a body
that could take nothing from it. Mantle's cast arrives on a companion — the shield absorbs and still passes to the hero on the
lowest health — so laying it there is a trade the player can choose: protect the summon, give up one Faith event. A pick is
offered where the cast pays; where it pays less, that is the player's call. The sentence that said every holder builds Faith was
the defect, and it says *hero* now, in the card and in the glossary.

**Why the bot's ally pools were left heroes-only.** It is a real divergence from the player's picker, but every grade in the
severity ladder, every band and every band's mean was measured through this bot. A constant bias cancels in a comparison;
changing it mid-ladder does not. The batch that widens the pools re-measures the ladder with it, or retires it.

**Why the index pilot keeps every block where it stands.** The pilot asks whether a bounded read is a sufficient read, and it
must be undone by deleting one section. A block moved, merged or summarised for the index would make the pilot a restructure.
So the file is whole, a routing section at its top sends a batch to the core and the rows, and the report says what it opened,
what it needed and — read in full at the close — what bore on the work and was not opened. That third list is the measurement.

### Moved from master.html at IS — the history strip (IS §6)

*What `master.html` said about what the game WAS, or why a figure or a rule moved, left it at IS by the designer's ruling (*`master.html` says what the game is*). The reasoning worth keeping stands here, under the mechanic it explains; the bookkeeping — batch names, *was / now* notes, dated readings with no reason attached — went. In document order.*

**Difficulty ladder — rung 2 and the pre-ladder balance.** Rung 2 is the balance every prior measurement was taken at, byte for byte; rung 1 is deliberately tuned below it because it is the rung played with zero talents.

**Difficulty ladder — rung 1's x0.50 damage scale.** Rung 1's ×0.50 was chosen by measurement (Batch BN §2): untalented heroes on a balanced route completed 83% of runs at it (n=100), against 13% / 28% / 95% at ×0.70 / ×0.60 / ×0.40. The aim is a first run won in one or two attempts; 70% would be 1.4 attempts and 83% is 1.2. The curve is a cliff between ×0.60 and ×0.50, so 70% sat in an unsampled gap and ×0.50 was the nearest sampled value rather than a number defended to three figures.

**Difficulty ladder — the rung scales damage, not health.** Until Batch EO §2 the rung multiplier discounted enemy health as well as enemy damage.

**Difficulty ladder — the rung scales damage, not health.** Under the old rule, halving the health pool ended the fight before the heroes could reach the Break gate, and took the 2.5–4.0 telegraphs, the statuses worth cleansing and the turn of pressure an item is for with it. Measured untalented, n=30 a rung: a rung-1 trash fight ran 5.7 rounds against rung 2's 7.8, and after EO ran 9.2. Untalented completion at rung 1 moved 97% → 77% at n=30, and a two-armed re-run at n=100 read 92% → 73% with trash rounds 5.7 → 9.1 over ~1,130 fights an arm — 19 points at 3.7 standard errors. Rungs 2 and 3 did not move, by construction — the health multiplier floors the rung at 1.0, so rung 2's ×1.00 and rung 3's ×1.30 stayed bit-identical. The ×0.50 damage scale itself was not tuned at EO and is the designer's.

**End boss — no rung discount.** After the end boss stopped taking the rung-1 discount (Batch GJ), heroes at 1 health still beat it at rung 1 — in 7 of 7 driven runs, as in 7 of 7 on the code before — because it opens with Regalia, a ward, and is Broken and held before it has acted three times.

**Difficulty ladder — what a completion figure counts.** The completion figures taken before Batch GJ count runs that killed the third zone boss, not the end boss: the simulator that took them ended a run there. Measured to the end boss, untalented, 150 runs a rung, a balanced route and the standard four specs: 93% / 5% / 0% at rungs 1 / 2 / 3, against 93% / 5% / 0% to the third zone boss off the same runs. The end boss stopped none of the runs that reached it — 140 at rung 1 and 8 at rung 2 — so counting it moved no rung's figure; at rung 3 no run reached it.

**Difficulty ladder — rung 1 as the talent-tier door.** Re-measured at Batch EN on the live tree (untalented, n=30 a rung): completion read 97% at rung 1, 3% at rung 2 and 0% at rung 3 before Batch EO, and 77% / 0% / 0% after it (rung 1 re-read at n=100: 92% → 73%). On those readings, removing rung 1 would move a player's first talent tier from a one-attempt clear to roughly a thirty-attempt one.

**Difficulty ladder — the step from rung 1 to rung 2.** Batch EP §1 measured the rung-1 and rung-2 fights as the same length: rounds to resolution 7.8 against 7.4 on the same loadout.

**Saves — the v10 floor.** The final zone gained a seventeenth slot at save format v10, which is why a v9 save's final-zone map has no position to walk onto after its boss and saves older than v10 are refused and cleared rather than migrated.

**Saves — refusing old formats.** Batch BK made the same call about pre-v8 saves — a flat 12-slot line has no honest place on a lattice — Batch AN about pre-v7, and Batch AI about ranked talent purchases: a wipe that says so beats a migration that invents state.

**Map generation — decisions per run.** Against the lattice's 19.0 real choices a run, Batch AN's line measured 0 of 2,764 on the identical definition (a step counts only if two or more nodes are reachable and they are not all the same type).

**The offer — severity bands.** At Batch IP, over 400 offers a rung, the mean severity offered read 2.82 / 3.28 / 4.50 on Wanderer / Warden / Ruin (check_ip §1b prints the live sample) — Ruin a full step above Warden.

**Map — merchants and events as nodes.** Merchants and events used to roll behind a cleared fight — a 40%-with-a-floor merchant roll and a 25% event roll. Both rolls were deleted when merchants and events became map nodes, so the player can see one coming and plan to arrive with gold.

**Companions — the strike terms a companion's blow reads.** Batch DU added Cripple and Chilled to the terms a companion's blow reads. Cripple was the one that mattered: two enemy abilities land it, an enemy aims at the whole hero side including the companion, and until DU a Crippled companion bit at full strength — a malus the chip promised and the arithmetic refused.

**Items in battle — why every pouch value is a percentage or scales.** The Mana Potion restores 40% of the target's maximum Mana/Rage, which equals the old flat 40 at the base maximum of 100.

**Items in battle — why every pouch value is a percentage or scales.** Every item value became a percentage or a figure that scales with run depth because a flat number in the pouch decays against heroes who grow: the victory heal is 15% of maximum and heroes gain +2% base HP per win, so a flat 40 was worth less every fight while the shop kept charging 30 gold for it.

**Arcanist — Runaway Resonance: why the curve compounds.** Runaway Resonance compounds (1.5% x N(N+1)/2) where the Arcanist's bonus was once a flat +15% per stack. At five stacks the compounding Arcanist is weaker than the flat +15%/stack Arcanist was; by twelve he has roughly doubled. That is the trade the curve was chosen for: a linear per-stack term is a slope, a compounding one is a curve, and the difference makes him nothing early and everything late.

**Zone-boss award — the fallback chain (spec pool, then class draft pool).** Batch GP merged the draft's two pools into one, so the zone-boss award chain lost the third tier it had rather than losing what that tier offered: the fallback reads every card of the hero's class.

**Mini-boss ability upgrades — the pool of eight and where upgrades are shown.** The mini-boss upgrade pool grew from four to eight. Three are drawn from eight rather than from four, so any one upgrade appears about half as often as it did, and a hero can finish a run having never been offered the upgrade his build wanted. That was accepted as the variety working, not a fault.

**Mini-boss ability upgrades — the pool of eight and where upgrades are shown.** A run awards three upgrades to every hero, twelve across the four. Before the upgrade surfaces existed (the gold up-arrow on the battle button and the Kit-panel row, the up-arrow N count on each map hero card, the Blacksmith's marks), all twelve were discoverable only by hovering ability buttons mid-fight; that is why the surfaces were built.

**Zone-boss award — the retired CLASS pool and the vault.** A CLASS pool stood beside the spec pool from Batch AH: one list per class, holding the sibling specs' abilities plus the class's vaulted ones, from which the zone-boss award drew two of every three cards. Batch AN retired that draw (abilities are spec-locked) and Batch DY deleted the list. It had held seven finished abilities named in no other pool, so they were unreachable by any run while every audit in the project kept measuring them; DY re-homed all seven into live draft and boss pools first and removed the container behind them. The curation rule the list carried was not lost: it governs each class's CLASS-WIDE shelf in master.html section 6b.

**Zone-boss award — the fallback chain (spec pool, then class draft pool).** Until Batch EA a zone-boss award could pay nothing at all. A boss offer is the hero's spec pool minus what he already holds, and the draft writes the same earned list, so eight of the twelve specs could be emptied; the Devout was the sharp case, with a two-card boss pool whose cards are both draftable, so all three of his awards could come up empty. What happened then was not a small reward, it was silence: the hero was skipped and the victory card did not name him. EA gave the award a fallback card, offered three at a time and announced like any other award (at EA it read the spec draft pool; since GP it reads the class's one draft pool).

**Zone-boss award — the fallback chain (spec pool, then class draft pool).** There were three tiers until Batch GP, and the pool merge made them two. Batch EA chose the spec-draft card because that pool could not empty: a hero carried at most four earned abilities (three for the Holy Cleric) against draft pools of ten to thirteen, so the fallback floored at six. Batch EG broke both halves of that arithmetic one batch later: the cap became a ladder to ten, and a benched card became KEPT, so what a hero holds is every card he has ever taken rather than every card he currently carries. The floor fell to three, and to two for the Occultist. Batch EH answered that with a third tier reading the class-wide pool; Batch GP answered it with depth instead, because the merge made the second tier the hero's whole class pool (42 for the Warrior, 52 for the Mage, 43 for the Cleric, 42 for the Hunter), which holds everything both old tiers held. Being class-locked rather than spec-locked is the one thing the merge gave up, and it is not a re-opened class DRAW: it reads the live, curated shelves of section 6b, not the 61-entry container Batch DY deleted.

**Ability draft: where picks come from (the paid draft pick, withdrawn).** Batch BO §3 built a fourth draft source: a draft pick bought from the merchant for 120 / 180 / 240 by zone. Batch FD §1 withdrew it on the designer's ruling that a draft pick is earned and never bought. The three earned sources (elite, event, zone boss) were left as they were. `Run.draft_price()` was kept with no caller, on the same contract a retired rune is kept on, so a later batch that wants a paid draft back does not have to re-derive the price ladder. The sim never bought a pick, so no measured figure in the economy report moved.

**Ability draft: one pool a class (how far the merge widened the draw).** Batch GP merged each class's draft shelves into one pool, so every hero drafts from his class's whole pool (42 / 52 / 43 / 42 for Warrior / Mage / Cleric / Hunter at Batch IR). Before the merge a lineage hero drew from 13 to 18 cards, and a hero who took a spine from 3 to 6.

**Ability draft: pool counts (how the four pools reached 42 / 52 / 43 / 42).** Since Batch GP's merge the draft has been four class pools (42 / 52 / 43 / 42 at Batch IR). The Hunter's pool gained Tripwire when Summon Companion took its class-kit slot, and the Mage's gained Smoulder, on the Pyromancer's shelf.

**Ability draft: a hero with no lineage.** Before the one-pool merge (Batch GP) a hero with no lineage drew his class-wide shelf alone: three cards for a Cleric. Since the merge he draws the whole class pool (forty-three cards for a Cleric at Batch IR).

**Ability draft: the class-wide boss vault emptied (Batch DY).** Batch DY took the draft past 149 without authoring a card, by emptying the vault. Seven finished abilities had sat in a class-wide BOSS pool that no run could reach since Batch AN closed the class draw. DY sent RALLYING SHOUT to the Warden, ARCANE SURGE and REALITY FRACTURE to the Arcanist, DIVINE WRATH to the Devout, MANA SHIELD to the Mage class pool, and DAWNBREAK and SANCTUARY to the Holy Cleric's zone-boss pool (§6a), which had held one card against three awards. Every one already had its handler, its card text and its Perfect, and no new mechanics were written for any of them.

**Ability draft: pool depth floor.** Before Batch DY's vault moves the class half of the draft (the class-wide shelves) was a flat multiple across the four classes, and the Warden's nine cards had been the floor of the spec pools.

**Ability draft: the Hunter class gap (Batch DS).** Batch DS closed the Hunter class gap and took the draft past 143. The Hunter's three specs held the three shallowest pools in the game (eight apiece) and received none of Batch DO's twenty-two talent-tree cards, and not one of their twenty-four cards was a heal, a shield or hero-side mitigation: a hunter's whole defensive option set for a run was two of the six Hunter class cards. After DS all three read eleven or more, and each spec's defence is shaped by its own engine: the companion pays for the Beastmaster, the Focus meter for the Sharpshooter, the affliction board for the Survivalist.

**Ability draft: Flash Freeze retired (Batch DR).** Batch DR moved the draft total twice in one batch, for a net of +1: Flash Freeze was retired from the Cryomancer's pool as an exact duplicate of Glacial Prison at a worse price, and the Swordmaster gained Wheeling Cut and Counter Time.

**Talents: no talent grants an ability (the twenty-two cards that moved to the draft, Batch DO).** Twenty-two of the spec draft cards arrived from the talent trees at Batch DO, when talents stopped granting abilities. The twenty-two cards those nodes granted were authored, working content, so they moved into their spec's draft pool rather than being deleted, and every one of the twenty-two talent cells was re-authored to modify something the hero owns in every run. No pool lost anything at DO: the floor stood at eight and nine specs were deeper, the Beastmaster, Sharpshooter and Survivalist reading exactly eight because their trees granted nothing to move. DS and DY later lifted the floor to ten, and it stood at eleven at Batch IR.

**Ability draft: partner-spec couplings (Batch DH).** Every card in the draft was authored inside its own spec, so for most of the draft's life the pools never referenced each other and a draft was a decision about one hero rather than about the warband. Two accidental exceptions showed the shape worked (Fault Line hands the Sharpshooter the Break that Breaking Darkness amplifies, and Downwind copies whatever debuff an ally applied), and both are among the most interesting cards in their pools. Batch DH made the couplings deliberate: eight cards name a partner spec.

**Ability draft: why every card names a Builds with.** While a draft pool held two cards the question a card answered was what gap it filled. At eight cards the question became whether a build can be assembled, so each card names what it is meant to be played beside.

**Swordmaster: Battle Poise's Defensive gate.** Since Batch DR Battle Poise's guard requirement buys something too. Until then its Defensive gate was pure cost: Answering Steel held its whole payload as a subset, and there was no board on which Battle Poise was the better pick.

**Swordmaster: Wheeling Cut (why it was added).** Before Wheeling Cut the Swordmaster's pool had no area damage at all: his only field-wide option for a whole run was Cleave out of the Warrior class pool.

**Swordmaster: Counter Time (why it was added).** Before Counter Time the Swordmaster's pool could not take an enemy's turn away at all: Pommel Strike is his only Stun and it is protected core, so a whole run's control was one core ability's one-turn rider.

**Pyromancer: Firedraw (why it was added).** Until Firedraw the only way for the Pyromancer to build a deep Burn stack was to keep casting at the same body.

**Cryomancer: Cold Iron (why it was added).** Until Cold Iron nothing of the Cryomancer's own could safely strike into his hold, because Ice Lance is the release.

**Holy: Shared Grief (why it was added).** Until Shared Grief the only way to fill the Holy Cleric's Mercy meter was to let the heroes be hurt, because Mercy arrives when somebody crosses below half health.

**Devout: Conviction's absorb rate (Mantle).** Divine Shield absorbs, the only thing Conviction builds on, were measured at 1.5 a battle; Mantle, a shield that becomes three shields, is three times the trigger.

**Beastmaster: Bloodbond (why it was added).** Before Bloodbond the Beastmaster had no answer at all to a companion's death, the worst thing that happens to him at 50 Loyalty.

**Beastmaster: companion swap rate (Succession).** Batch BJ measured 0.05 companion swaps a trash battle; Succession removes the depth cost of a swap.

**Beastmaster: Pack Bond conversion and the raw-stack cards (Unleash).** Batch EU's conversion does not reach Unleash: the split changes what a Loyalty stack pays, and Unleash counts stacks (20% of Attack a stack, never through the Pack Bond curve).

**Beastmaster: Bear the Brunt (why it was added).** Before Bear the Brunt the Beastmaster's pool had no mitigation of any kind.

**Beastmaster: Bring It Down (why it was added).** Bring It Down was the answer to a Beastmaster pool that was 8 of 8 on one engine: it makes the other three heroes care what the Loyalty meter reads.

**Beastmaster: Loyalty depth by loadout (Bring It Down's cap).** Measured at Batch ER: a deepest bond of 10.1 Loyalty stacks with the three talent rows a first rung-1 clear opens, and 19.0 fully talented. Bring It Down's cap is 10 stacks, so it binds about where the meter sits early and far below it later.

**Beastmaster: Pack Bond conversion and the raw-stack cards (Bring It Down).** Batch EU's split at 8 did not move Bring It Down: the card reads the raw Loyalty stack count, so its cap binds exactly as often as it did before the conversion.

**Sharpshooter: Dug In (why it was added).** Before Dug In the Sharpshooter's spec cards offered him nothing defensive at all.

**Survivalist: Thick Hide (why it was added).** His passive pays him for being struck and Stalking Horse pulls the field onto him, and until Thick Hide nothing in his kit or pool supported being in the fray.

**Hunter: self-healing (why Salve was added).** Before Salve the Hunter class was shortest of the self-healing axis by a distance: its only self-mending was one class card and a boss-pick Harvest.

**Archetype tags — BREAK is a secondary tag only.** Batch FD §2 demoted BREAK from a primary tag to a secondary-only one. BREAK was the only one of the seven tags naming a mechanic where the other six name a role, so demoting it made the primary vocabulary uniform. It was demoted rather than removed: it stayed as the secondary, so a Break build is still visible on the draft card.

**Archetype tags — BREAK is a secondary tag only.** The census of Batch FD §2's demotion: fifty-four card rows moved and fifty-three became OFFENSE · BREAK — the primary spread went BREAK 54 → 0 and OFFENSE 16 → 70 over a corpus of 227 both sides, and the cards carrying BREAK at all went 46 → 99. The fifty-fourth was Feint, where EL §2 had already ruled the second slot to MARK: it reads OFFENSE · MARK, the one card of the 54 where the demotion became a removal. Thirty rows lost a secondary to make room (18 RESOURCE, 9 DEBUFF, 2 DEFENSE, 1 TEMPO; 20 had none to lose and 3 already read OFFENSE second), and that was cheap because a secondary feeds no condition — and since Batch FN nothing does: no rune reads a tag at all, so a displaced secondary moves a screen and nothing else.

**Archetype tags — BREAK is a secondary tag only (the rune table).** The BREAK demotion was carried into Runes.RUNE_TAGS: the five rune rows that led with BREAK (long_watch and bared_plate live, comet, seventh_bolt and shattered_guard retired) all came to read OFFENSE · BREAK, so the primary vocabulary is uniform across cards and runes. Four of the five carried BREAK as their only tag and cost nothing to move; bared_plate displaced a DEFENSE that RUNE_SHAPES already records as its TRADEOFF.

**Archetype tags — BREAK is a secondary tag only (the rune table).** Moving the RUNE_TAGS rows changed no behaviour, and that was measured rather than assumed: the chain RUNE_TAGS → rune_tags() → rune_tag_line() ends in no caller, and no rune condition exists to read the table (Batch FN retired both).

**Hold the Line — companions included.** Hold the Line's Break cut and no-death window have reached companions since Batch DK (its read site is _hero_side()). DK measured it on a summoned bear: a 40-BD blow banked 20 under the base cut against an unheld 40, and a lethal blow left it at 1 HP.

**Lunge — re-authored onto Break.** When Batch DR re-authored Lunge onto Break (Aggressive puts 15 more Break into its one enemy; Defensive puts 12 Break on every other enemy), Shatterpoint kept its place among the Swordmaster's heaviest single Break blows at 40.

**Lunge and Execute — out of the talent trees.** Lunge and Execute were talent grants until Batch DO; once no talent granted either, the node upgrades they used to collide with became read-only-zero — the branches stand and nothing writes them.

**Survivalist spec pool — the designed eight.** Of the Survivalist's designed eight spec-pool cards, two were spent elsewhere: Smoke Bomb's function shipped (at BO) as Choking Smoke in his draft pool, and Field Dressing shipped (at BR) as a Hunter class-wide draft card, so both names are spent — which is why, of the three not in his spec pool, only Blight is still owed.

**Hero and ally — why there is no third word.** There is no third word on a card (no card says everyone) because a vaguer word reads as either — and that ambiguity is exactly what had let one card promise a shed to everyone standing and pay only the four, for the life of the project.

**Hero and ally — rule on clauses, not abilities.** Rallying Shout was the worked example of what hid from two sweeps: one card, two clauses, two shapes. Both sweeps read the ability and ruled on the ability; the clause that carried neither word was invisible to each — which is why a card is read clause by clause, not card by card.

**Starting inventory and the zone-1 pouch.** The Defense Potion was dropped from the opening inventory so that the four starting types (2 Health, 1 Mana, 1 Bomb, 1 Revive) fit the four slots a zone-1 pouch holds; it is sold at every merchant instead.

**Consumable slots as a second currency.** Before the pouch had a slot cap, gold was the only ceiling and everything in reach was worth buying; with 4–6 slots the merchant asks what the player will give up — which is why slots are called a second currency.

**Blacksmith — why a gold sink that takes no slot.** Batch BK added the blacksmith as the run's gold sink. Batch BJ had measured 63% of every run's gold going unspent, with 13.6 shop-rune refusals a run for no free slot against 6.8 for the gold reserve: slots were the binding constraint, not prices, so no amount of extra shop stock could have fixed it — which is why a blacksmith consumes no slot.

**Blacksmith prices (150 / 225 / 300).** The arithmetic behind the blacksmith's zone prices (Batch BK), recorded so a later batch can argue with it rather than re-derive it: 2386 earned and 881 spent a run at 36 encounters was 1505 dead gold; at 48 encounters that scaled to ~2050 before the merchant's frequency change made it worse; six visits at these prices is 1350.

**Blacksmith — measured effect on unspent gold (Batch BK).** Measured at Batch BK (n=150 per policy, all three of which rank the blacksmith at the top of their non-elite order so the question has an answer): the route walked 6.5–7.9 blacksmiths a run and bought 2.4–4.1 of them — the rest refused for want of gold, which is a sink doing exactly what a sink is for. It converted 41–47% of all income (931 gold greedy, 904 balanced, 508 cautious). Unspent gold at run end fell from Batch BJ's 63% to 25–28%.

**The Devout's owed fifth rune.** The Devout's fifth lineage rune is owed, not missing (Batch FK; docs/reports/FK.md §7): the rune authored for that slot said 'Consecrated Ground grants Faith to allies standing in it, not only to its caster', and that has been the base kit since Batch AW §2, so it would have shipped 100% inert. check_fk §6 asserts the absence AND the two code facts that cause it, so the day a batch narrows the ground to its caster the gate says the rune is authorable.

**Rune pool — the retired entries.** 65 of the 68 retired rune entries are ET's and EO's; the other three are of a later vintage. The three walks that read 'retired' as 'authored under the old one-rune-per-lane rule' narrow their populations by RUNE_SHAPES membership rather than by an exemption.

**Rune secondaries — THRESHOLD and BREADTH retired (Batch FK).** Batch FK (ruled by the designer) retired the two gated secondaries going forward: THRESHOLD and BREADTH are not authored again. A gated rune at a flat price is strictly worse than a bare one — the price does not fall to pay for the condition — and FJ measured the constraints as unworkable besides: BREAK can never carry a threshold anywhere in the game (zero of the 231 tagged cards carried it as a PRIMARY), and a condition can be live at one rung of the ladder and dead at the next (the Holy's breadth was satisfiable at exactly six drafted cards; the Swordmaster's failed at exactly five). TRADEOFF survived — a cost paired with a bigger upside is self-balancing and reads on the card — and eight of FK's thirty-nine carried one, against the four the first twenty-one had.

**Rune secondaries — the eight gated runes ungated (Batch FN).** At Batch FN (ruled by the designer) the eight already-shipped gated runes came off their conditions. They were eight, not six — four THRESHOLD (Deepening Hex, Bracing Line, Heavy Bolts, the Answering Pack) and four BREADTH (the Wide Rite, the Long Watch, the Wide Watch, the Shared Scent) — and every one became unconditional: the payload condition and the label came off together, and the clause came off the card. With no entry in the file carrying a condition on a hero's tags, the reading machinery had no reader left and went with them. check_fk §2 had asserted those eight were still gated, so 'none is authored' could not be satisfied by quietly ungating the ones that were owed a fix; that arm was inverted to assert none of the eight carries a condition, which keeps the same question alive pointed the other way.

**Rune secondaries — what the conditions cost (Batch FN).** What the THRESHOLD/BREADTH conditions were actually costing was measured before they went (Batch FN). Read as the share of a spec's reachable loadouts that satisfied the clause at each rung of the slot ladder, the eight ranged from Deepening Hex at 69–86% — near enough a free clause — down to Heavy Bolts at 0–8% and the Wide Rite at 0–4%. Two of them were unreachable at a full bar: Heavy Bolts' MARK threshold could not be met by a Sharpshooter carrying seven drafted cards (his whole pool held three MARK primaries against the four the fraction needed), and the Wide Rite's breadth could not be met by an Occultist at five or at seven. Full per-rune table in docs/reports/FN.md §1.

**Deepening Hex and the Wide Watch — the FO rulings.** Two of the eight ungated runes were still worth exactly zero to a hero holding one talent node; both were ruled at Batch FO (by the designer). Ungating them had not changed that: FN measured it and flagged it without retuning. The rulings: Deepening Hex subtracts 2 from the Ruin threshold rather than setting it to 8, and the Wide Watch is retired with the Shared Mark in its place.

**Deepening Hex — why a subtraction (Batch FO).** Deepening Hex used to set the Ruin threshold with mini(step, 8). The mini was correct and deliberate (it stopped the rune pushing detonation BACK), and a subtraction keeps that property while working for every build.

**The Wide Watch retired, the Shared Mark in its place (Batch FO).** The Wide Watch is retired and the Shared Mark holds its place. It stays retired because its place in the Sharpshooter's set is filled: the Shared Mark took it one-for-one, and it builds the meter where the Wide Watch defended it. What the retirement cost is the rune's own clause — a kill leaves his Focus at the 50 retained, and only a kill by Trophy Shot keeps it whole. It was retired the way every retirement is: kept, and said to be kept — the entry, the payload, the field and the read site in _sharpshooter_focus all stay, so a saved run holding it still works and is still paid; only eligible_ids refuses it.

**The 65 runes retired at EO and ET.** Batch EO §3 retired twelve runes and Batch ET §1 the other fifty-three; they are still retired and still unreachable. They were retired the way the twelve already were — kept, and said to be kept: every entry keeps its name, its price, its payload and its desc, still resolves through config / build / display_name so a saved run holding one keeps working, and each carries a string naming what is lost. Nothing was authored, nothing deleted, and no payload, price, desc, lane or scope moved — the whole data diff was 53 added lines. Why: the pool was authored to the one-rune-per-talent-lane rule, which was replaced; keyed to talent counters, which were rebuilt at DO and DP; and re-keyed onto rune-owned fields at EM. What survived all of that was the magnitudes, and the magnitudes were never the interesting part. A pool authored to the real charter — threshold-gated, reading archetype tags on the holder's drafted cards — would be better than 53 patched ones.

**Rune rarity tiers removed (Batch ES §1).** Batch ES §1 removed rune rarity: Common, Rare and Epic went, and with them the prefixes (Cracked / Polished / Radiant), the tier colours, the ×1/×2/×3 magnitude ladder and the 50/100/160 tier price. What each tier used to mean — flat stats, an ability's numbers altered, an ability granted or a rule inverted — was an authoring convention rather than a behaviour, and every rune went on doing exactly what it did: the kind lived in the payload, never in the label.

**Rune offer odds by zone.** The rune offer odds used to deepen with the zone slot — 60/30/10 → 40/40/20 → 25/45/30 — which was the only thing making a late offer differ from an early one. With the tiers gone, they do not.

**The generated stat family kept dormant (Batch FM §1).** The six generated stat-family entries are kept — Runes.TEMPLATES, template_rune and _template_markers all still stand and still resolve, at their authored magnitudes and one price (+10 max HP / +2% armor / +4 Speed / +12 Constitution / +2% crit / +8 max Mana, 50g), so restoring a floor is one line rather than a family being re-authored. The one thing that still reaches them is the simulator's DOD_SIM_RUNES=stats arm, whose whole purpose is to measure that family.

**Rune price — 150g flat.** Price was the open question rarity left behind, and it was answered: 150g, flat. Every authored rune had always carried its own price and none moved — but those prices were written against a tier table that no longer exists. Superseded at EZ §0 and corrected at FF §3: the number is ruled and the pool is not empty. Every live rune is 150g, flat — the player pays for fit rather than for magnitude. The 68 retired entries keep their authored prices unmoved, and they run 100 ×43, 75 ×14, 160 ×6, 120 ×3, 150 ×1 and 50 ×1, which is the record of what the old pool charged rather than a second pricing rule. The two sentences FF §3 replaced — 'the 53 ET retires' and 'with the pool empty there is nothing left to price' — were true when ET wrote them, were superseded at EZ, and were named as stale by FD and left again by FE. A false claim in master.html does not decay and is not caught; it is only ever found by someone looking.

**Rune cache re-asked at the answer (Batch FD §1).** Measured before the cache re-ask was built (Batch FD §1): two triples queued before either was answered shared a name in 265 of 400 trials, and a queued candidate was also the shop's offer in 127 of 400. The re-ask is not a reroll — a triple with nothing wrong with it is returned untouched, which was Batch X's rule.

**Zone-boss pick re-asked at the answer (Batch FE §2).** Before Batch FE §2 the zone-boss pick did not re-ask at the answer: a name the hero had taken since the triple was rolled was drawn as a button that did nothing — and where a hero's boss pool was smaller than the number of picks he had saved up, every button was dead and the pick could never be spent at all. The Devout's boss pool is two, which was the sharp case.

**Mini-boss upgrade pick — once-per-run at the answer (Batch FE §2).** Before Batch FE §2, taking one mini-boss upgrade twice was possible and it stacked: Honed is +50% damage applied twice, Weighted doubles Break damage twice, Quickened takes four turns off a cooldown rather than two. Run.upgrade_choice enforces the once-per-run rule at the answer as well as at the roll.

**The retired rune pool's authoring structure.** The retired pool's authoring structure is history and not the live shape (corrected at FF §3, and again at FR §2). The live pool is 79 ordinary runes, every one scoped to its class or to the Crest — there is no universal rune in the game. The 65 ET retired were 5 universal, 3 class-wide for each of the four classes, and 4 spec runes for every one of the twelve specs; the headline that stood in master.html read 'Spec coverage: 65 authored runes' with nothing marking it as the retired half, and the file holds 171 entries. Each retired set was authored to one rule: one rune per talent lane, plus one splash that carries a term from every lane and pays for reaching outside one. Exactly one rune per set charges for its upside, and it sits on a lane; splashes are always clean. That rule no longer describes what the runes do, and ET §1 was the consequence taken to its end: the pool authored to it was retired whole rather than patched entry by entry. The 65 entries and their authoring structure are still in the file — the count, the lanes and the one-costed-rune-per-set shape unchanged, which is what makes them readable by the batch that writes the next pool; sixty are scoped to their class and five are universal, and the spec a rune was written for is carried by its lane and its words.

**'Scarred' removed as a rune label (Batch ES §3).** Batch ES §3 removed 'Scarred' as a label while every cost clause stayed: no flag, no crimson prefix and no crimson colour; a rune's negative terms were byte-unchanged. What recognises a cost is Runes.is_cost — a field name and a sign — the same function that holds a cost at its authored value under the sim's power probe, so no clause quietly became pure upside. The flag and the behaviour had never agreed, and removing the flag is what showed it: both were 17 and they were different 17s. The Rune of Exsanguination was flagged and has no payload term to find — its promise (veins open at 85) and its price (the bleedout tears 15% instead of 20%) are two behaviours of one field at one read site. And the Anchor Rune carried a real −10 Speed and was never flagged, because the old schema forbade a 'scarred common' and it was the one common in the file — a rarity rule was hiding a cost.

**The rune charter — runes off the talent counters (Batches EJ, EM, EN).** The charter (a rune is disconnected from the talent trees) was taken at Batch EM. EJ measured the gap at 59 of 135 clauses across 32 of the 65 runes; EM re-keyed 56 of them onto rune-owned fields read beside the node's at the same site, so a rune pays its advertised number to a hero who holds the node and to one who does not, and the two still stack. Not one magnitude moved. Batch EN took the last three and the charter was complete at 59 of 59: Divine Presence, Entropy and Pleasure from Pain were per-turn drips that existed only as their node, so EM had nothing to re-point onto and priced four options; EN gave each a field of its own and made the drip's existing tick sum the pair. There is no second tick — a hero holding the rune and the node would otherwise be paid twice. Driven live before and after on seeded battles, every reading reproduced exactly: the rune-only hero's drip fired 81 / 130 / 76 times for the same totals on both sides, and a control reading the node's half alone took all three to zero while leaving the node's own arm untouched.

**The rune charter — what it cost the per-lane rule.** What the charter cost, recorded because it was measured rather than overlooked: the per-lane rule is what made a rune a build decision rather than a power increment — the same rune was worth more to a hero whose points went elsewhere than to one already deep in that lane. A rune with its own field is worth the same to every hero of its spec, so that asymmetry went: 48 of the 65 runes were built on it and the 12 splashes lost most, since with no lanes to reach across a splash is three unrelated numbers in a bundle. The 36 `lane` fields are still authored, all on retired entries, and no screen shows them; they describe where a rune came from, not what it reaches.

**The twelve runes retired at Batch EO §3.** Batch EO §3 retired twelve runes: 65 authored, 53 offerable (superseded twice: ET §1 took it to 65 retired and 0 offerable, and EZ to 86 authored with 21 offerable — this is EO's reading of its own twelve, kept because it is the reasoning the next retirement is argued against). The charter emptied sixteen runes whose every clause was talent-keyed — after the re-key each was mechanically whole and had lost the argument for existing, because each was 'your lane, but more'. Three were held back for re-authoring (the Beastmaster's Deep Bond, Shared Wild and Turning Pack: retiring them would have left no rune in the game touching a companion, and the companion IS the spec), one was flagged and left untouched (the Rune of the Bared Guard, whose two clauses ARE the trade, so retiring it would remove the cost with the upside), and the other twelve were retired.

**Per-hero relics — the unbuilt ruling (Batch CX).** Batch CX scoped the per-hero relic ruling (a relic assigned to ONE hero at pickup) and stopped: it is a save-format change touching four signatures, both acquisition sites and 13 of the 25 relic descriptions, with four hooks still unruled.

**Fight budget ramp — the 5/14 slope (Batch BK).** The fight budget's slope is 5/14 and not a half because Batch BK's lattice took a zone from 12 slots to 16 and the ramp was re-fitted to keep slot 1 opening at 3–5 and the last slot before the boss topping out at 8–10, rather than running the pre-boss slot into the boss's own band.

**Sim knobs retired at Batch BK; Matrix row comparability.** DOD_SIM_MAP, DOD_SIM_MINIBOSS, DOD_SIM_START_RUNE and DOD_SIM_SPEC_OPENING are retired — the dealt mini-boss row and the opening rune pick they controlled no longer exist, so a Matrix row reads map=branch (Batch BK; map=line is an AN-to-BJ row) and carries no such fields. Rows from before Batch BK are not comparable with rows after it: depth is out of 49 slots rather than 36, and choice= went from a structural 0% to a measured one.

**Rung ladder vs the old talent layer.** The only rung-matched reading on record — 0% at rung 2 and 18% at rung 3, against a clean, monotone power ratio of 1.26 / 0.91 / 0.67 — came from a talent layer with rows and capstones, which the one talent tree does not have, so it does not describe it. Moving a rung was not the first fix — those ratios said the ladder was not what was wrong.

**Provisional magnitudes — Waystone Shard, Horn of the First War, three events.** The Waystone Shard, Horn of the First War and three events were re-specced and carry provisional magnitudes: they were re-pointed because the currency they paid in was deleted, not because anyone priced them.

**Boss-pool abilities owed — Sharpshooter and Survivalist (Batch DS).** Batch DS corrected the list of designed boss-pool abilities not yet written to four, not six. Two entries were stale: Field Dressing was written at BR — as a Hunter class-wide draft card rather than as this pool's, so the name is spent and the boss pool still has nothing by it — and Smoke Bomb's function shipped at BO as Choking Smoke in his draft pool.

**Boss-pool abilities owed — Sharpshooter and Survivalist (Batch DS).** DS deliberately did not spend the three Sharpshooter names on its own two draft cards, which would have paid one debt by opening another.

**Difficulty baseline — the old ~100% figure.** The old '~100% win rate' difficulty figure measured a single fixed unscaled lineup and carried no information; the per-budget sweep (./sim.sh --sweep) is the reading tuning designs against, with playtests.

**Run-level baselines reset (Batch BK).** Batch BK reset every run-level baseline — 48 encounters rather than 36, a route that can be walked well or badly, and elite payouts that are earned rather than issued — so the whole run curve wanted re-reading before anything was tuned against it.

## The seven the census found in the code, and the rename map (Batch IR) — 2026-10-22

**Why the fixed modifier and the bargain never meet, rather than one winning.** On Ruin the mini-boss was both a node that
carries a fixed modifier and a node that offers a bargain, and the two collided — the bargain overwrote the modifier in play,
and the sim's bargain made the arm skip. A precedence rule would have left a dealt offer doing nothing, which is exactly the
shape IQ had just finished guarding against. They are opposite things: a fixed modifier is difficulty with no reward, a bargain
is a twist that pays. Removing the meeting makes the ladder block's sentence true and discards nothing. The cost is the player's:
one offer for each mini-boss a Ruin run reaches.

**Why ten cards were narrowed, not two.** The brief named Fortified Spirit and Undying Vigil, and asked for the family first. Every
ally-target card was sorted by the words that name its pick: ten say *hero*, and each gives a companion nothing for a reason the
companion carries — it takes no turn, holds no resource bar, makes no Block roll, or the effect is wired on the four. Narrowing
the pick moves no magnitude; it takes a wasted (and for Aegis Reversal, a harmful) target off the picker, which the bot had never
aimed at anyway.

**Why a floor of 1 is gated on its share, not removed.** Tithe's floor is right for a blow that lands a little Break — a share of
3 should not round to nothing — and wrong for a blow that lands none. The words say Break, so the payout follows the Break that
landed. The census found the same shape once more, in Sacred Resolve's split, and nowhere else live.

**Why the rename map keeps an unknown name rather than dropping it.** A map that translated or dropped a name it did not know
would hide every typo and every removed card — the loud failure IQ's two-armed rule exists to keep. A removed card (Flash Freeze,
Observance) has no name today to be read by, so it is no row; it stays where the save put it, and the load says so.

## The three documents, and one crash (Batch IQ) — 2026-10-19

**Why a removed modifier owes the save a guard and not a re-ask.** A bargain's offer is rolled once for its encounter and
saved with it, so a run saved on the offer screen carries the three ids it was dealt — and the deck has lost three since GF.
Re-rolling the offer on load would change what the player was looking at when he quit, in a path no seed covers. So the load
drops only the option the deck no longer holds and deals one fewer; only an offer left with nothing is dealt again, because
an empty offer screen has no button to press. The load spends no die, so a seeded run reads the same numbers either side of it.

**Why the guard sits at the load and not at the screen.** A key that comes off a save is a key the code did not choose; a key
the code chose is the code's. Guarding the line that draws would swallow both — and an id the code itself put in an offer
that the deck does not hold is a defect that must fail where it is read, loudly. So every filter runs once, in `load_run`,
and the screen's read stays straight on purpose. The census behind it found 167 such reads in the game and 22 that a save
naming something gone would take down; every one is guarded at the same door, and the ones that only show something wrong
are listed rather than guarded, because none of them crashes.

**Why a save naming a class this build lacks is refused rather than repaired.** Every other stale key has a fallback that
leaves a playable run: an item is dropped, a zone takes its slot's first candidate, an event clears, a lineage is read again
off the hero's engines. A hero's class has none — a party cannot field a hero of no class, and dropping him leaves a party of
three, which nothing in the game is built for. So it goes down the path an unwalkable save already takes. It is the
designer's to confirm, because the alternative — refuse and keep the file — is the shape a newer save gets.

**Why `docs/state.md`'s census asked for a record as well as a settled subject.** This file is the open queue, so most of it is
not supposed to close; a block that does close is often the only copy of a finding. The rubric therefore called a block
CLOSED only when its subject was settled *and* its record stood in a report that was read — and two blocks that passed both
tests stayed anyway, because each carried a practice or a do-not-re-propose ruling no rule file holds. The file came out at
92.5% binding, so the room this cut bought came mostly from closed items inside open sections, not from whole sections.

**Why `master.html`'s figures are now held by an instrument.** EH proved the document's prose was asserted by nothing: a false
sentence put back left every reader green. The census read 5,157 facts against the code and found the false ones in the
corners — counts that moved, mechanisms two re-cuts old, a figure retuned since its row was written. The words moved to the
code. The figures a script can read on both sides — every card's price, the deck, the rewards, the ladder — are held by
`check_iq` §2 so the next drift is red where the census found the last ones only by reading; a figure a handler writes as a
literal has no door, and needs a constant before anything can hold it.

**Why the block index is priced and not built.** The re-measure says the index beats one file with a moving ceiling, for both
files, and by more than HV found; it cannot say a batch will open the right block, and the union of what twenty batches
needed is four fifths of `CLAUDE.md`. That is a project and a ruling, not a section of a batch.

**Why the lane driver asserts a name.** IP restored three scratch copies' tracked files, and with them the live project name,
so their first trace runs ran in the player's own user-data folder until it was noticed — the player's files untouched only
because every gate restores what it finds. A habit failed once; a check refuses every time, for about 20 ms, before Godot
starts.

## The deck's last cut, and the instrument's own defect (Batch IP) — 2026-10-19

**Why the Hungering Dark left the game rather than being re-tuned.** Making it bind both sides was meant to make it fair,
and it made it a gift: a rule that pays out per damage dealt pays whoever deals more, and the heroes deal about six times
what a warband does. No figure fixes that — at a quarter or at a tenth it still feeds the heroes most — so it was removed,
not disabled, and the lesson is written beside AQ's rule in `CLAUDE.md`: *binding both sides* is the floor a modifier must
clear, not proof that it is even. A rule keyed on damage dealt, statuses laid, cards cast or healing received is keyed on
something the two sides do not produce equally, and the side that produces more is the side it helps.

**The Hungering Dark, kept here so it is not re-invented or re-measured** (its row, its door and every word are gone from
the game):
- **The shape.** *Whoever deals damage heals half of it — heroes and enemies alike.* It rode the one damage door every blow
  passes (`_dark_feeds`, called from BL's door), fed the dealer the attribution frame named — a blow's damage, never a
  tick's, since a tick's frame names no unit — and healed through a door of its own: `heal_amount`'s third parameter,
  `unowned`, a heal no unit performed, which met every refusal and multiplier a heal meets (Bloodless, Caught Fast, Miasma)
  and reached no rider (the Covenant's half, Undying Vigil's fork, the Last Word's re-arm) and no healing ledger. IN built
  it to feed enemies only, at a quarter; IO made it feed both sides, at a half.
- **IN's measurement, enemies only at a quarter**: a bargain fight ended at 0.943 of the party's health against 0.952 —
  it cost one point.
- **IO's measurement, both sides at a half**, forced on every bargain of a Ruin run: **0.989** of the party's health at a
  bargain fight's end against **0.951** with no modifier, 55 runs of 60 completed (untalented 0.748 against 0.535) — the
  mildest modifier in the deck by a distance. Over IO's feed probe (twelve forced runs) the heroes were fed 117,266
  health and the warband 19,336 — **6.06 to 1**.
- **And the same lopsidedness inside the party**: over those runs the Cleric, whose heals are not damage, was fed
  **5,349** health where the Pyromancer was fed **17,982**. The rule taxed the party's healer for healing rather than
  hitting — a second reading of the same fact.

**Why severity 5 is three, not four.** The measurement shows a cliff three deep: the three costliest modifiers end a
bargain fight with about two thirds of the party's health left, the next a sixth of the party's health above them, and
the five after that inside a few hundredths of each other. With four slots at the top, the fourth was filled by
whatever stood next — Overgrown — which was never a severity 5; the count reached down and took it. Cutting the top at
three keeps the table's own sizes below it, so the roads keep the means they were built for (Wanderer, Warden and Ruin
deal the same average severity as before), and the cut sits where the costs actually change. The count moved once, to
the measurement's own shape; no count moves to make a road harder.

**Why the sim bot drinks the player's potion now.** The bot drank a flat 40 where the player's potion heals a fifth of the
drinker's maximum, so every measurement that turned on healing measured a different potion from the game's. It was known
two batches ago and left on purpose — an instrument is not repaired in the batch that reads with it — and repaired in the
batch after, with the measurements it could have moved taken again: the modifiers that refuse, halve or call for healing,
and the baseline. The repair moved two of them past their noise, and one of the two crossed a grade line, so the cut was
built on the repaired figures, not on IO's.

**Why the Warden's middle rung is not given its teeth back by moving a count.** Warden's bargains lost their bite at IO
because the deck has no middle: between the cliff and the rest there is nothing, and the old Warden gambles were costly
only because two brutal modifiers were mis-graded down into reach. The answer is four or five modifiers that cost between
the two — the designer's to author — not a count moved or a band widened to reach the cliff.

## The bargain deck, measured and re-cut (Batch IO) — 2026-10-18

**Why nothing in the deck binds one side.** A modifier that binds only one side is a difficulty slider, and the road the
player chose is already the difficulty slider. A bargain is meant to change the fight — what is cheap, what is dangerous,
what a turn is worth — not the odds. Two of Ruin's four had a two-sided reading and were better for it; two did not, and
they are gone.

**Why Wasting is better on both sides, not milder.** A clock on every unit's turn helps the party against a body with a
lot of health and hurts them in a long fight, which is a real decision about how to fight rather than a tax on the heroes.
It still names nobody: a unit it fells was killed by no one, so it pays no kill reward and feeds no rule that reads a
killer.

**Why the Dark's heal is nobody's healing.** Half of every blow coming back to whoever struck it is a property of the fight,
not a heal any unit performed. Heals in this game feed things — a Cleric's ledger, a rune that re-arms when a hero is
healed past a line, a vigil that forks a heal to a weaker hero — and a heal nobody cast must not pay them. So it meets every
refusal and every multiplier a heal meets, which is how a player answers it, and reaches none of the riders.

**Why severity is measured now.** The grades were labels: a modifier's severity said how harsh its words sounded, and
measured, the range inside one grade was wider than the range between them — two severity-4 bargains ended a fight at two
thirds of the party's health and at nine tenths. A severity sets which road deals a bargain and what it pays, so a label
that is wrong sends the wrong bargain to the wrong road at the wrong price. So every modifier was forced on every bargain of
a run and the deck re-sorted by what it cost, then cut back into the same sizes the roads are built on, so the roads keep
their shape and only the contents move. Two consequences are worth naming: the Hungering Dark, once it feeds both sides, helps
the heroes — they deal far more damage than a warband does — and so it is now the mildest bargain in the deck; and Overgrown,
which starts everyone at seven tenths of their health, is among the costliest by the health a party ends with, though not by
how often a run fails. The measure is the party's health at a fight's end, and Overgrown's cost is paid all at once at the
start; that is said in the report so the designer can rule on the measure if it reads wrong in play.

**Why the Thin Veil is the harsh end of Feverish.** "Everyone deals half again as much" is Feverish's rule at twice the
figure. The deck already holds one rule at two severities — Miasma halves healing, Bloodless ends it — and the Veil is the
same shape: the mild version teaches the idea, the harsh one makes it the whole fight.

**Why the Long Silence exempts the basic attack.** A rule that could leave a unit with nothing to do would zero a hand, and
that is the line no modifier crosses. With the basic always free, every card works once and the fight becomes a question of
order — which card is worth spending now, and which to keep for the moment it matters.

**Why the bargain now has a chip.** Something acting on the whole fight should be visible during the whole fight. The line
in the log at the opening scrolls away within two turns; a strip at the top of the screen with the bargain's letters, its
pips and its name — and its rule on the hover — stays where the player can look at it when a number surprises them.

**Why Famine and Cruel Order are kept here and not anywhere else.** They were removed, not disabled — dead code behind a
flag is a liability — but the work and the measurement cost a sim pass, so their shape is recorded for the day a home for a
one-sided rule appears:
- **Famine** — *the pouch is sealed: no item may be used this fight.* One door (`_pouch_sealed`) asked by the Items button
  (dark, its hover the modifier's words), the item picker, the use path and the bot's drink; the map's pouch untouched.
  Measured at IN, forced on every bargain of a Ruin run: **0.952 of the party's health at a bargain fight's end and 59 runs
  of 60 completed** — the same as no modifier, because the sim's bot drinks one Health Potion, below 35% health, at a flat
  40, so sealing the pouch takes almost nothing from it. The instrument could not price it for a player.
- **Cruel Order** — *every enemy acts before any hero, each round.* The game has no rounds, so the timeline was read in
  spans of one basic swing at the average speed (`ROUND_TICKS`), and in each span the warband came first; the loop and the
  turn bar asked one ordering function. The Hunter's opening turn kept its place before the first span — a class passive
  outranks a modifier. Measured the same way: **0.932 of the party's health and 52 runs of 60** — the most runs lost of
  IN's four.

## The severity-5 band, and two blind spots (Batch IN) — 2026-10-17

**Why Ruin needed new bargains rather than a new weighting.** The table stopped at severity 4, so no way of dealing it could
put Ruin a full step above Warden; the step had to come from bargains only Ruin is dealt. Four were authored at severity 5,
one system each, and Ruin's gambles come from them alone. Wanderer and Warden draw exactly what they drew before, card for
card, because their bands never reach 5 — they are the control, and they did not move.

**Why the four bind one side when the twenty bind both.** The twenty are changes to the fight that both sides live under,
which is why a modifier was never allowed to be "your heroes have it worse". Ruin's four are the road leaning on the heroes,
the harshest bargains in the game and the best paid. The line they do not cross is a class's whole kit: a modifier that makes
one hero's hand dead is not harsh, it is unplayable — so the pouch they seal belongs to all four heroes, the clock reaches
every hero alike, the Dark is answered by burst, and Cruel Order changes no card.

**Why the authored ROT is called Wasting.** Rot is already a bargain's name, the severity-4 one that halves maximum health,
and on Ruin both could sit on one offer. A player choosing between two cards called Rot would be choosing blind.

**Why Wasting is a tick and not a cost.** It is damage that is not a strike, so it goes through the door every tick goes
through: no ward, no armor and no Less Damage Taken reaches it — which the word *strike* on Less Damage Taken already tells
the player — and it can fell a hero, which is what makes it a clock.

**Why a round means a swing's length.** The game has no rounds; turns come up on a timeline. "Every enemy before any hero, each
round" is read on that timeline in spans of one ordinary swing at the average speed, so the warband goes first within each
span and speed still decides who comes round again sooner. The loop and the turn bar ask the same question, so the bar never
shows an order the fight does not keep.

**Why severity 5 pays 300.** The gold steps were 40, 60 and 80, not one slope, so the row took the largest step the table
already had rather than an invented figure.

**Why the four were not tuned when the sim found them mild.** At their starting values they cost the sim's bot less than
the severity-4 band Ruin dealt before, so Ruin's bargains ended with the party healthier. A batch that moved the figures toward
a target would be choosing magnitudes nobody ruled, and the bot cannot price Famine at all, so the figures went to the designer
as measured.

**Why the merchant follows the mildest bargain a road deals.** It was meant as a weak reward on a weak twist, and pinning it
to severity 1 broke that on Ruin, which never deals a 1 and so had no merchant at all while paying the most gold. Reading the
road's own bands keeps Wanderer and Warden exactly as they were and gives Ruin its merchant on its mildest bargain.

**Why the bot now reads the real price.** A bot that can pick a card the player's button refuses is playing a different
game, and every figure it produces under a cost-changing rule describes nothing. It now asks the same price the door
charges.

**Why the gates now name what they picked.** A check that picks "the longest rune" or "the first card" silently re-picks when
an unrelated change moves a text, and a failure that does not say which one it picked hides what moved.

## The Ruin rung, and the picker's remainder (Batch IM) — 2026-10-17

**Why two bands and not a better floor.** One number was doing two jobs: it said which bargains count as the safe one and
where the gambles begin. A number like that runs out of table at the top rung — there is nothing left above it — and the code
that caught that case quietly turned the hardest road's bargains into the mildest. No floor value could fix it, because the
fault was the doubling-up, not the number. With each road naming its safe band and its gamble band, nothing has to fall back,
and Ruin can say *there is no mild option* by putting its safe band where Warden's gambles live.

**Why half a step and not a full one.** The designer's target was a full step above Warden. The table stops at severity 4, so
the most any dealing of it can give Ruin is 4.00 a card; with the safe slot at 3–4 it reads 3.83. The rest needs harsher
modifiers that only Ruin can draw, which is new content and the designer's, not a weighting a batch should invent.

**Why Wanderer and Warden were held still to the last offer.** They were the control. Their bands are exactly the split the old
floor made, and the cards are dealt from the same dice in the same order, so their offers come out identical; if either had
moved by a hundredth, the bands would have been mis-specified.

**Why the picker refuses only a pick that does nothing.** A card aimed at an enemy that gives it nothing to work with is not a
choice, it is a misclick the game let happen, so that enemy is not offered and its hover says why. A pick that only does less
is a real decision — Hunt on a clean enemy still strikes and still breaks — so it stays offered. A game that refused every
weaker pick would be playing itself.

**Why the four texts say "strike".** Each of their bonuses is read only where a blow lands, so a Burn's tick, a detonation, a
reflection or a card that computes its own damage was never touched. The honest word makes a smaller promise; for most heroes
it is nearly the whole of their damage, and for the damage-over-time heroes and the Beastmaster it is the part that is not.

## The two measured defects (Batch IL) — 2026-10-16

**Why the Cleric is passed as the source of his own blessings.** The Hierophant's rune says it lengthens each status the
Cleric applies, and the door that lengthens a status reads who laid it. Most of the Cleric's own cards laid their statuses
without saying who laid them, so the rune lengthened his debuffs and almost none of his blessings. The text was the design,
so the code moved. A status the game lays with no hero behind it, an item from the shared pouch, and a charmed enemy's Daze
stay without a source, because naming the wrong source is worse than naming none.

**Why the step did not move.** The rule's events count every status that lands on or leaves anyone, from any source. Telling
the door who laid a status changes how long it lasts, not whether it counts as an event. So the repair could not raise the
events a fight, and the step stands where IG set it, with the measurement beside it.

**Why the Ruin rung was measured and left alone.** Ruin and Warden draw their bargains from the same table. What makes
Ruin's milder is its floor: at severity 4 the floor is the top of the table, so every modifier counts as "mild" and all three
options come from the whole table. Re-weighting an offer pool would not touch that. And the target the designer set, a full
step above Warden's 3.29, is beyond the table's top severity of 4, so no weighting of this table can reach it. Both facts go
back to the designer instead of a guess.

**Why the bot asks the picker's question.** A sim bot that can cast where the player cannot measures a game nobody plays. The
pick's narrowing lives in one function now, and the player's picker, the bot's drafted hook and the Swordmaster's rotation
all ask it. The old bot never aimed where the player could not — 513 seeded casts, none wrong — but the rotation's own copy was
stricter than the player, holding a free Execute back for a Broken enemy; one answer fixes both directions at once, and the
figures that moved are the ones that now describe a player's Swordmaster.

**Why Blood Debt says "the enemy with the most health" and not "the fullest".** The game already uses "the enemy with the
most health" for the Tracker's and the Arbiter's moving marks, and it uses "full" for a share of maximum health elsewhere
(Tithe's "the hero furthest from full"). The payer is chosen by points, so a large enemy at half health pays before a small
one untouched. "Fullest" would have named the small one.

## What the census found in the code (Batch IK) — 2026-10-16

**Why Blood Debt bills the enemy with the most health, and not a chosen one.** Blood Price is a self-cast, and a picker on a
card that has never had one changes the card's shape depending on a rune worn. So the game chooses, and it chooses with no
die, because a rune that moves a cost should not also move the dice every later roll reads. The fullest enemy is the body a
share of current health costs most, which is the rune's whole point. A tie goes to the first in the warband, the same order a
moving mark already uses.

**Why the bill is his damage but not a strike.** If the cost reached an enemy and booked nobody, a Reaver could not count the
kill it lands and the recap could not say where the damage came from. That is the frame's whole job, and the rune deals
inside the cast's own frame, so it needs no new site. But a strike's bonuses are paid for the blow a card lands, and a
redirected cost is no blow. Letting the +25% the same cast lays, or a school relic, raise it would make one rune worth more
the more strike bonuses a Berserker carries.

**Why Execute narrows its picker and the other eight do not.** Execute's own words name the target (*only usable against
targets below 20% health*), so a picker that offers a full-health enemy contradicts the card. Cull, Requiem and the other six
read the board the same way and offer every enemy, but their words do not promise a target. Narrowing them would be a change
to eight cards nobody asked about, so they are named in the report instead.

**Why a strike gets a word and the payouts do not widen.** Widening every strike bonus to ticks and handlers would change
every school and every status at once. It would also move Burn, which IF only just made real. That is a measurement, not a
repair. The wrong word, though, could be repaired today, and one glossary term lets eight texts be true in one word each.

**Why Cairnmoss is suspended and not deleted.** A relic that cannot be drawn costs nothing to keep, and its re-cut is already
ruled: it rides the post-fight recovery. Deleting it would delete the record of what it is meant to become. It waits on the
same ruling as the Cairn of the Fallen: whether a fallen hero stays down between fights.

## Text against its constant (Batch IJ) — 2026-10-15

**Why the words moved and the code did not.** A text that disagrees with its code has two possible repairs. Changing the code
changes the game, and that is a design decision made by accident. Changing the text makes the game say what it already does,
and the player has been playing that game all along. So every repair moved the words, and a case where the code looked like the
defect (Blood Debt, Cairnmoss Poultice, the Ruin rung's bargains) was left for a ruling, not repaired in either direction.

**Why a figure is read rather than checked.** A checked copy is still a copy: the check reds when the two drift, and someone
has to choose which one is right. A text that reads the constant cannot drift, so there is nothing to choose. A check is kept for
the figures with no constant to read, where the number is written inline at the one line that decides it.

**Why a token is resolved at the door and not at the screen.** Each text reaches its many screens through one function: a card
through `Ability.make`, a rune through its loader. Resolving it there means no screen can show the raw token, and no new screen
has to remember to resolve it.

**Why some figures stayed words.** *A quarter*, *twice* and *three bolts* are figures too, but a token prints digits. Turning
them into numerals to make them readable by the code would change what the player reads, and IJ changed only what was false.

## The family's remainder, one kind of face, and the stats sheet (Batch II) — 2026-10-14

**Why a laid status's damage is its layer's, at the last two sites too.** The frame is what the vow, Penance, Judgment, the
marks, the Reaver and the ledgers all read to ask *who dealt this*. A frame that names a bystander does not only mis-file a
recap row: it lets one hero's vow fail to silence his own blight, and lets another hero's Siphon and kill count collect on a
wound the Occultist dealt. Blight the Well and Umbral Sigil were the two places the answer was still *whoever happened to be
nearby*.

**Why a tick is credited by who laid it and not by a name.** The name was bookkeeping from a game in which only one lineage
laid each status. The merge put Burn and Poison in more hands, and a name that is no longer unique is a guess; the status
already carries who laid it.

**Why every lineage wears the shared face.** At the size a plate and a card can give a portrait, a bust reads as a face and
the shared figure as a small man, so a party of two kinds read as two faces and two little men. One kind of face is consistent
today; busts for all twelve are a commission, and the two illustrations are kept for the screen that would show one at size.

**Why ○ is a glyph and not a colour.** The mark sits on the way in to the thing that wants attention, as ◆ does on a card.
Four marks, four meanings, and the player learns each once.

**Why a figure drops its words before it shrinks further.** Resonance has no ceiling, so a font that keeps shrinking has no
floor; at some value it is unreadable. The count is what a glance needs, and the hover keeps the rest.

**Why the stats grew and the talent board did not.** The sheet is a stats sheet now; the board is locked for the run and read
as reference, so room spent widening it is spent on the one thing the sheet does not do.

**Why the rules file archives what a batch closes, and why the first pass moved so little.** The state file holds steady
because closed items leave it; the rules file only grew. The census found the file is almost all live rule — seven closed
blocks in 126 — so the practice slows the growth at the margin and does not reverse it. That is the measurement the
re-measure needed.

## The card, the sheet, and every plate that overlaps itself (Batch IH) — 2026-10-14

**Why the sheet lost three blocks.** The designer's four changes are one idea: the sheet shows what the hero is, and the
panels show what he wears. A card he carries and a rune he wears can change between two fights; his class passive, his
lineage and his talents cannot change inside a run. Reading both on one page made the page answer two questions, and the
answer to the second was already a panel away, where it can be changed. So the abilities, the tag count and the rune list
moved to the panels that move them, and the hover that explained a card went with the card rather than being written twice
— a second copy of a tooltip is how a figure goes stale in one place and not the other.

**Why the Runes button counts both kinds of slot.** It mirrors *Kit n/m*: one number the player can read at a glance and a
panel that separates the core runes from the rest. The core-rune line it replaces was the card's only mark that a core rune
pays nothing; the mark moved onto the button rather than being lost with the line.

**Why nothing may be drawn over anything else, and why a gate.** Four batches in a row a person found text drawn over text
and no check found it once. The cause was mostly one fact of the engine — a box sized before it is on the screen takes a
larger font's size and keeps it — so every plate and card that followed the obvious order of statements inherited it. A rule
stated as a fix is fixed once; stated as an assertion over every plate and card, the next one built the obvious way is caught.

**Why a fight touched by the debug menu prices nothing.** The readout exists to price five rulings from real play. A fight
ended from the menu, or played with every card unlocked, measures the menu. The file has to be able to say so, or the next
person to read it does what IH's brief did: read three ended fights as play.

**Why a conjunction says why it ended.** Whether a Rupture runs its clock or dies with its body is the whole design question
of a conjunction's length, and the two read the same in a count of the turns it stood.

## Every chip, and Sanctity (Batch IG) — 2026-10-13

**Why every chip, and not the nine a run reaches.** A chip is drawn to tell the player something; it is not an event in the
fiction, and Sanctity claims to count events. Laid through the status door, each chip was a status to everything that counts
statuses — the ledger, the floats that spend a die, the cleanse that walks a body's list. The ten no run reaches cost nothing
to convert, and a dormant chip left as a status is a trap for whoever writes its next writer: the day a node writes Endurance
again, it would arrive booking Sanctity events nobody priced. So the subject is closed whole, and the rule that closes it is a
check — every `add_status` left in the game is the status door's or an effect a line reads back for its payout.

**Why the Faith chip was not the big one.** It was expected to churn an event at every release; it does not — a release has
refreshed the chip rather than removing it since the peak began to pay (BI), so it lands once a body a fight — and Faith is a
Devout's, while the ledger is a Hierophant's, and one party holds one Cleric. The chip a Hierophant's count actually carried was
Iron Will: a node every hero of the default build wears, laid on four heroes at every spawn. The designer's own build buys no
node, so on it the fall is Loyalty and Faith, about one event a fight.

**Why the step moved back to FV's target and not further.** The target was ruled at FV and not reopened: about half the cap by a
normal fight's end, on untalented rung-1 fights. The number moves because the count under it was inflated, not because the
target changed — so the same population is read again on the honest count and the step is the one that lands nearest the
target. A boss fight still reaches the cap more often than a normal one, as it did before; that is the boss being long, not
the step being wrong. The designer's play is what confirms it, and the readout carries his steps a fight.

**Why STARTING KIT and not KIT.** CORE names a core rune on three surfaces, and one word may not name two kinds of thing.
KIT was the designer's first word and the bare word was looked at on the real screen: the map card's own button, *Kit n/m*,
counts the starting cards and the carried ones together, so a section called KIT inside it would name the whole and one part,
directly above the Bench buttons of the cards it would seem to include. STARTING KIT says what the section holds — the cards
he opened with, against the ones he earned.

**Why the member carries the true maximum.** A node called *A Bigger Resource Pool* bought twenty points a hero could reach by
regenerating inside a fight and never keep: every door between fights — the Hourglass, a zone's refill, a potion on the map,
an event — read a fixed 100. That is not a tuning question; it is the node doing what its name says. The maximum is built at
the spawn and nothing in a fight writes it, so the fight's end carries it out whole. The save already held the key, and an
older build reads it and writes it back, so no version moves.

## The readout, a card, and two panels (Batch IF) — 2026-10-13

**Why a readout, and why a file.** Five rulings wait on figures no census can produce — Boil Over's rate, Rupture's number,
the vow's worth, Sanctity's threshold and the Cleric's Mana — and every one was measured against the sim's bot, which heals when
hurt where a player heals when it matters, never casts a drafted Fireball, and made a Rupture by accident. The right instrument is
the designer's own play; what was missing was not a screen but a file that crosses between the game and the batch. One line a
fight, appended, so a quit or a crash keeps every finished fight and nothing already written is ever re-read and rewritten.

**Why it may not move a figure, and how that is known.** An instrument that changes the game it measures measures nothing — IE's
engine chips were decoration that spent a die at every spawn and moved three gates. So every hook in the battle is a read behind a
null test, the readout names no autoload and writes nothing the game reads, and the proof is a run, not an argument: one seeded zone
played twice, the readout on and off, compared save by save, log line by log line and die by die.

**Why it is on in the designer's game and off everywhere else.** A readout the designer has to remember to enable is a readout that will be
off. The decision rides the one fact that already tells the player's process from a test's — the save path — so no check and no sim
writes a file into the player's folder, and a harness that asks for it writes its own folder.

**Why Smoulder buys the Burn and not the hit.** IE's repairs left a draft of every Burn reader with no applier just short of having
Burn standing on most of its turns, and Pyroblast could not be the answer — a card that supplies its own prerequisite has none. So
the gap is a card: the cheapest fire card, half Fireball's damage, a Burn one turn longer than Fireball's on Fireball's cooldown so
that a recast every second turn never lets it lapse. It is on the Pyromancer's shelf because a fire card is a lineage's element,
which the class-wide shelf's own rule keeps off it; every Mage draws it because the pool is one. It is also what a Cryomancer needs
to light the body he chills, which is the only way Rupture has ever been reachable on purpose.

**Why the panels are sectioned rather than marked.** ✦ names a rune. On the loadout panel it marked a carried card, which was the
glyph used for the wrong kind of thing; on the crest panel it was the only mark of *worn*, because the section mixed the worn rune
with the bagged ones. The rune panel already answered this at IA: a list sectioned by state does not print the state on every row.
So both panels take that shape, and the rule is finished — no panel states a row's state twice.

**Why the Hourglass reaches the Hunter.** Its card says every hero, and the line that picked the Mage and the Cleric was written
when the Hunter ran on Focus; he has run on Mana since, and nothing ever ruled him out. A skip that is an accident is repaired toward
the card. And a recovery that cuts a bar above the member's cap is a loss, which *recovers* never is — so it never lowers one.

## The resources, and the Mage's fire (Batch IE) — 2026-10-13

**Why a chip is not a status.** A chip is drawn to tell the player something; it is not an event in the fiction. Sanctity claims
to count statuses — things done to bodies — and every engine chip laid through the status door was counted as one, so a
Hierophant opened every fight with free events toward his steps that nobody had earned. The engine chips are drawn the way the rune chips are now:
nothing ticks, dispels or counts them. The other display chips still laid through that door are a census owed the same answer.

**Why the Cleric's Mana rate did not move.** The finding was *the Cleric always has full Mana; his regen is too powerful*, and the
direction — lower one class's number — was ruled. Measured before anything moved, the sim did not show a Cleric who never runs
dry: his base drip is the Hunter's (12; the Mage's is 22), and on the sim's default build he runs dry about as often as the other
two, while on the designer's own untalented build he runs dry more often than the Mage. Lowering his rate moves him away from
the shape the batch was asked to reach (dry sometimes, but less than the Mage and the Hunter); only a higher rate reaches it. A
batch that lowered the number anyway would have shipped the opposite of the pass condition, so the rate stands and the curve goes
to the designer, with the play conditions the sim does not carry (a relic that refills the Cleric and the Mage after every
victory, and no talents) named beside it.

**Why Stoke and Cinderfall were given Burn, and Pyroblast was not.** The Mage's pool held eleven cards that read Burn and three
that laid it without his engine. A card that deals fire and lays nothing is the gap's likeliest cause, and giving such a card its
Burn repairs it without authoring anything. Stoke and Cinderfall did nothing at all on a cold enemy, so lighting one changes only
the case that was empty; their figures are the kit's own — a Fireball's three turns for one enemy, Flamewave's two for an area.
Pyroblast was the third such card, and it was left: its bonus reads the very Burn it would lay and it has no cooldown, so its
repair would also make every repeat cast half again stronger — a damage change, not a supply repair.

**Why ✦ left the hero sheet and the Empower toggle, and stayed on the loadout panel.** ◆ means a decision waits, ↑ names an upgrade,
✦ names a rune. Beside a column that already says WORN the mark said one thing twice, and the Empower toggle is no rune at all.
The loadout panel has no section head and no state column — it is the rune panel before IA sectioned it — so taking the mark off
there would leave its rows saying less; that panel is a finding, not a deletion.

**Why an empty pick is spent and a held-back one is not.** ◆ may not stand on a pick that cannot be answered and cannot become
answerable. A zone boss's offer whose cards all wait on an engine can come back — equip it and they return — so it waits. An offer
with nothing left at all cannot: the re-ask writes the empty list back and never draws again, which was measured before the spend
was built. It is spent in the words the rune cache already used, so one kind of empty pick reads one way.

**Why THE ABILITY.** A zone boss's pick alone read THE DRAFT, and the screen's own section calls that pick *from the zone boss*. The
title names the kinds on the screen, joined; the owed line enumerates them precisely; a draft on the screen still takes THE DRAFT,
the more specific door.

## One surface, and the glyphs (Batch ID) — 2026-10-12

**Why every pick is a section of one screen.** The zone boss's ability and the mini-boss's upgrade opened on an overlay of their
own while the draft and the rune cache opened on the hero's screen — two screens doing one job, chosen by which enemy fell. A
player who owes four things now sees them together, decides them together and confirms once.

**Why the boss's card sits beside the draft's in ABILITIES, not in a section of its own.** Both are *pick a card*. Two sections
would teach that a boss's card is a different kind of thing than a drafted one, and it is not — so the boss's cards are drawn the
way a draft's are, numbers included, and each offer only carries a line saying where it came from. The overlay drew the boss's
cards as bare sentences; side by side with the draft's, two renderings would have taught the same wrong lesson.

**Why the upgrade has its own section.** An upgrade changes a card he already holds rather than adding one, so the section names
the card and shows what the upgrade does to it in the card's own figures — *Damage: 35% → 52%* — not only what it does to any card.

**Why the cap is counted across the two ability offers.** One Confirm takes both cards, so the screen has to know the second card
needs a bench before it is pressed. The draft's card takes the free slot first because it is drawn first and committed first; a
card one offer benches cannot be benched again by the other.

**Why a boss offer with nothing to take does not hold the screen.** A zone boss's award has no decline — it always pays — and every
card in it can be waiting on a core rune he unequipped. The overlay's *Not yet* left that pick owed; on one screen it would have
held the draft and the rune hostage, so it says why and stays owed while the rest confirms.

**Why ↑ names an upgrade everywhere.** ◆ means a decision waits and nothing else; an upgrade held on a button, a chip or a card,
and one on the Blacksmith's counter, are all *an upgrade*, so one glyph names the thing and the player learns it once.

**Why the class passive's chip went.** A chip is for a payout that turns on and off, and a class passive never turns off; it is on
the hero sheet and the class-selection card. Four permanent chips in a row whose job is *what changed* is noise. The chip was laid
as a status, so it was quietly a Sanctity event and a floating label on every hero at every spawn; that went with it.

**Why a rare relic says RARE.** The glyph alone, gone, would have left the picker's rare relic unmarked; the word fits.

**Why the vow's chip names what it silences.** A vowed Occultist gives up his Ruin draught and Suffering's heal to gain healing,
and nothing told him. The chip already warned that the vow silences his own ground; it now names everything it silences that he
holds, with the heal figure read off his rune.

**Why Mirrorbound's card says the floor.** It billed 1 for an attack that dealt nothing while saying *a quarter of the damage you
deal*. The floor is the bargain's — it bills for taking the action, not for landing it — so the card says so, and that the enemies
pay it too.

## The silenced figure (Batch IC) — 2026-10-12

**Why a refused blow now prints and pays nothing.** Vow of Silence says the Cleric deals no damage, and the gate at the two
doors already refused it. But five things read the blow's figure before it reached the door: its floating number, its log line,
the sum that later pays lifesteal, Siphon and recoil, the Occultist's Ruin draught, and every damage tick's label. So a vowed
Occultist striking a Ruined enemy still drank from a blow that never landed, and the screen showed a number beside SILENT. The
rule was already the designer's — a figure printed or paid off a blow is the blow that landed — and this is the strike obeying it.

**Why the strike asks once, before it computes.** Each of the five could have been patched to ask the vow late, which is how the
defect got five members in the first place. The question has one answer for the whole strike — whose frame the blow is credited
to, and whether the body is an enemy — so the strike asks it at the top and makes a silenced blow a zero blow from one line down.
The computation itself still runs: it spends statuses and banks that belong to the cast, and only the figure is withheld. A
retaliation inside the swing is a different dealer's blow and asks for itself.

**Why a silenced hit still marks.** A blow the vow silences was not missed, blocked or parried to nothing — it reached its body,
and its Break still lands. Anointing marks every hit that reaches a body, so it still marks a silenced one. That is the line
between a blow's figure and whether it connected, and only the figure is the vow's.

**Why the log says *silenced* and not *0 dmg*.** A line reading 24 when nothing landed was a lie; one reading 0 would be another,
because nothing was rolled down to zero — the vow refused it. The line names the vow and the Break that did land.

**Why held upgrades read ↑ and not ◆.** On the map card ◆ said both *a decision waits* and *you hold three*, in the same glyph on
the same card. ◆ is the decision; ✦ counts runes held. An upgrade held is neither, so it takes a mark of its own, and the word
itself does not fit the corner. The other places ◆ still marks something that is not a decision are the designer's to re-mark.

**Why the arrival's tail goes on after a pouch offer finds room.** A swap offer that found room was taken quietly and the walk
stopped there, so a rune waiting on a full holding was not offered until the next arrival. The offer is still taken quietly; the
walk now goes on to what is next.

## The draft appears, and each hero drafts alone (Batch IB) — 2026-10-12

**Why every owed pick opens by itself, and a holding never does.** The designer's complaint was that it was hard to tell when a
hero had a rune or ability draft waiting, and HR's nameplate mark was the first answer and not enough. The draft already opened on
arrival; the boss's ability, the upgrade and the rune cache waited behind a card's button. Now every unmade pick opens as the
heroes arrive. The line that keeps it a reminder rather than a nag is the difference between a pick and a holding: a rune held and
not worn is a standing choice the player may never make, and a screen that opened for it would open at every arrival for the rest
of the run. So the trigger reads the four pick counters and nothing else.

**Why dismissing loses nothing, and why it is once an arrival.** A feature that took away the *Not yet* would be worse than no
feature: the player who wants to read his sheet before choosing must still be able to. So Later leaves the pick owed and marked on
the card, and the same pick does not come back until the heroes arrive again — not when another screen closes, and not when he
returns from the hero sheet, because that is a visit, not an arrival. A screen that returns the moment it is closed is a modal loop.

**Why the order is the order earned.** Two heroes can each come out of one fight with a pick, and a pick deferred from an earlier
arrival can wait beside a new one. Each pick is stamped as it is awarded, so they appear in the order the player earned them; the
stamp rides the hero, which an older build keeps, so the order costs no save version.

**Why one screen a hero is a layout and not a reward change.** The four columns were already four picks — each hero's own offer,
pool, ledger and take — so splitting them into four screens moves nothing a fight pays. The brief's own stop clause was there for
the other reading, and the code ruled it out. The rune cache joins the hero's screen because the elite pays both at once: a rune cache
is an elite's spoils (and a bargain's), not a map node, so the looter carries a card and a rune out of every elite. One screen
holding both, with one Confirm, is exactly the case the designer asked for.

**Why the panel scrolls and the bar pages.** A pager is for a row of equal choices the player must find one of under time
pressure; the ability bar is that. The rune panel is a document of three sections read between fights, and the sections are its
navigation — a page break inside one cuts the player's own model of it in half. The panel already spans the screen and is 1.4
screens at its longest. What the scroll owes is to look like a scroll, and its bar is drawn exactly where it scrolls.

**Why the save version stays.** A bump is for a key an older build would write away; the slot count is no save's field, so an older
build reads it generously and loses nothing. A bump would turn a cosmetic *3 of 2 slots filled* into a session that cannot be saved.

**Why an empty slot reads *— empty —*.** The section's heading already says CORE and counts the slots; a row that repeats its
heading is the rot of saying one thing twice, in miniature.

## The third core slot, and the bag (Batch IA) — 2026-10-11

**Why a figure paid or printed off a blow is the blow that landed.** HY spent a batch making the frame name whoever a site
credits, because a frame naming the wrong body moved a magnitude. HZ found the same defect one layer out: Consecrated Ground's
reflect was computed, printed and paid to Lifewell above the vow's gate, so a reflect that never landed still said *reflects N* and
still watered the party. The designer ruled it fixed and named the rule: a figure printed or paid off a blow is the blow that
landed. The two lines now ask the gate's own predicate, under the same frame the door reads, so the log, the heal and the door give
one answer. The rest of the family — every other reader of a figure computed above that gate — is reported rather than repaired,
because each is a different arm owing its own control.

**Why three core slots is one constant and no save version.** The designer ruled three, twice, from play: *I was only able to
equip two.* The cap turned out to be a flat constant that scaled with nothing, read by name at every site, and no save holds it —
a save holds each rune's `equipped` flag, so a save written with two slotted simply opens with a third slot empty, and an older
build opens a three-slotted save over its cap and loses nothing. A version bump would have made the older build refuse the save,
and HL §5's ceiling makes that a decision; there was no new structure to justify it.

**Why the slot ships with the screen.** The designer's words: *it ships with the screen that shows three, not as a loose
constant.* A third slot with no third box is a slot the player cannot see, so the panel was rebuilt around it in the order the
designer gave — the core slots, every one drawn, then the runes worn, then everything held and not worn — and the sections took
over the state marks the rows used to carry. A list sectioned by state that also prints the state on every row says one thing
twice. The empty slot is drawn so the third slot is visible before anything fills it — and that costs height: an empty slot is a
line, so a hero holding many runes with a slot empty outgrows the screen where the same runes with every slot filled would fit. There
the list scrolls with Close pinned, GT §1's shape for this panel; whether a list of buttons that outgrows the screen should page
instead (HU §1) is the designer's to rule.

**Why the kit preview stays flat.** It is read, not used: nothing moves from it, so it keeps its one list and its state column.
The panel is where a rune moves between sections; the preview is where a hero's kit is looked at over a decision — two surfaces,
two jobs, the distinction the designer drew for the crest strip and the chip.

**Why the word is CORE.** HL §2 retired *engine* from what a player reads and kept it in the code. The hero sheet's state column,
and the preview that borrows its words, still said ENGINE: the last of that rename, finished on the surfaces only.

**Why an event's core rune waits unworn.** HL §1 ruled that one choice must never hand over two things with no announcement — a
core rune slotted on arrival brings its card too. The cache and the drop already held a core rune unworn; the event verb could still
slot one through its fallback, and a third slot meant one more free slot to slot it into.

**Why Boil Over's rate stands though its tension is real.** The designer's: the card has never been cast in a real fight, so its
next number, and any Perfect, come from play. The tension is recorded rather than tuned: a full bar converts worse per point than
the median Rage card, because the pass condition compares one dump with two ordinary turns and ignores the five turns the bar took
to fill. The figure it should be read against next is the health of what it kills, and the lever — a rate that rises with the
fraction poured — is written down and not built.

**Why the crest's comeback runes are kept.** Empty Pulpit, Dead Air and Dirge were expected never to pay; they pay after a fall,
which makes them comeback runes rather than broken ones, and they read as a set. The finding is the pool — three of the four live
crest runes are insurance against disaster — and the way out is a condition that is not a death, which the game already reads.
Whether a fallen hero stays down between fights now prices three of the four, so that ruling comes before any re-cut.

**Why the telegraph keeps its band, the mirror its point, and Tithe its chip.** The band is the line every card in the hand already
speaks; a percentage alone would be less, in a unit nothing else uses. The mirror rounds per body because every per-body effect
does, and the alternative is a subtraction coupling two bodies — the shape that once produced 0.09999999999999998. Tithe's chip is
the crest strip's, which shows what the party wears; a chip that came and went at every Break would be noise.

## The eyes, and the Rage dump (Batch HZ) — 2026-10-09

**Why the vow's carried half is the attacker's after all.** The designer ruled HY's first question the other way, for four
reasons. The vow moves where a blow lands, not who swung it, and every reader of the frame asks *who dealt this*. Penance's own
row says *50% of the damage it deals, whoever it hits*, and the built reading made it false — a Cleric's vow taxing a Mage's curse
by half with no text saying so, which is HF's defect one level up. A Devout felled by a blow he absorbed was filed as a suicide.
And under this reading HY's four arms read one function again: the mirror on the whole blow. The two conditions that could have
stopped it were measured first: no rider of the swing fires a second time (they fire in `_resolve`, off its result, and none reads
the frame at the door), and nothing re-enters (the share is billed through a door with no vow block). The one place the reading
pays a point more is rounding: the mirror rounds per body, so a blow whose two halves are both odd mirrors one more than the whole
blow would. That is reported, not engineered away.

**Why the telegraph never names its target.** The designer's: knowing what an attack does is the information a player needs to
decide whether to pre-empt it at all; knowing which hero it will hit turns every defensive decision into arithmetic and retires the
guessing the turn order is built on. The band it shows is the attack's own roll, the line a hero's own card shows — BL's rule
against a predicted number stands, because a band is not a prediction of the blow.

**Why the kit preview is read-only and borrows the sheet's words.** A preview that can equip is the rune panel, which is IA's; a
preview that drafts IA's three sections first would be a layout nobody ruled. So it shows what the hero sheet shows, in the
sheet's words, and frees only itself so the choice under it survives.

**Why a chip is only for a payout that turns on and off.** The chip row answers *what is paying right now*; the sheet and the
preview answer *what am I wearing*. A flat stat in the row would bury the one thing the row is for — a condition seen before it
fires. A party effect is one chip because four copies of it on four plates is the failure HL §4 named.

**Why Boil Over is priced against the ordinary turn.** A dump that is correct at its floor is not a decision; one that beats two
ordinary turns makes every other Rage card a mistake. So the rate was chosen on one board against every Rage card a Warrior can
carry: a full bar beats the best of them and not two, a floor cast loses to Crushing Blow, and the Berserker's core — which
multiplies every strike — is the figure read, since the dump's own spend fills its band. Its floor is a fraction of the bar so it
scales with a bigger one. The rate is the designer's handle; the figures it was chosen against travel with it in `docs/state.md`.

## The attribution frame, and the ceiling moves (Batch HY) — 2026-10-09

**Why the frame names whoever the damage credits, and only while it deals.** Since HF the frame is not bookkeeping: Vow of
Silence refuses what it credits to a vowed hero, Penance bills the dealer it names, and the rule engines, the Reaver and the
marks are paid off it. A frame that outlives the thing it describes hands the next damage to the wrong body — and the wrong
body changes whether the damage lands at all. So the rule is the narrowest one that is always true: a site that borrows the
frame inside another unit's action puts back the one it found, and a site outside every action sets its own. Both halves
were already in the code (Forge Body, the ward, the two mirrors); HY made the rest of the code obey them.

**Why the vow's carried half stays the vow's own price.** The brief prescribed Forge Body's shape for every callback — save,
set its own, restore — and under it the share the Devout carries is billed under his own frame, as it has been since BO. So
Penance's mirror pays on the part of the blow the struck ally kept, not on the half the Devout carried. The other reading —
the carried half is the enemy's wound landing on a second body, Covenant's shape — would pay the mirror on the whole blow and
book the Devout's share to the enemy. It is a ruling, not a repair, and it is left for the designer.

**Why a bomb's frame names nobody.** A bomb is the pouch's, thrown on a hero's turn but credited to no hero's ledger. Naming
the thrower would let his Vow of Silence blank it and pay his Siphon and his Reaver off it — three rulings nobody has made.
Naming nobody makes the frame agree with the ledger, and the DI rule already says where a source is ambiguous: absent
under-pays, wrong mis-credits.

**Why Consecrated Ground's reflect is its layer's.** A status's effect is its applier's — that is DI's rule, read off the
`src_name` the status door stamps — and the reflect's size is already the living Devout's talents. So a Cleric wearing Vow of
Silence silences his own ground's reflect, on whoever stands on it, which is what HF found leaking.

**Why the ceiling moved after HN said it would not.** HN's objection was that raising the ceiling grows what every batch
reads. HX's trim answered it by measurement — the read fell by 124,894 bytes — so the objection no longer holds at today's
figures. The reversal is recorded beside the ruling it reverses, because a ruling overturned by a measurement is the record
doing its job. And the room is finite: both files at their ceilings are a read almost exactly where it stood before the trim.

**Why `docs/state.md`'s ceiling is low.** Its trouble was never one large batch; it was closed items nobody removed. A ceiling
priced against one batch's growth sat above the size the file had already reached when the trouble was met, so it would never
have fired. The lower number is an alarm on the closing practice — reaching it means archive, not split.

**Why claims are re-read by the batch that touches them.** A claim goes stale exactly when the code it names moves, and only
the batch moving the code knows. A census catches the same rot ten batches late at a large cost. And counts go stale seven
times as often as values, so a reference points a count at the instrument that prints it rather than carrying the number.

**Why the doctrine was read off the practice rather than chosen.** Two rules in two files disagreed about a check whose subject is deleted: delete it with the fall predicted (DG §2), or turn it onto the fact that deleted it (HG §2a). Choosing between them on argument would have been a third opinion. The twenty batches since HD had already chosen, 26 times to 3, and the three deletions were each a row of an instrument's own table going with its subject — which is what the practice kept of the older rule, and it is written beside the strike. The older exception is struck where it stands and kept, so nobody derives it again.

## The checks a reference is held by, and the bigger file (Batch HX) — 2026-10-08

**Why the checks come before any further split.** HV re-read both of the rule files split out of `CLAUDE.md` from the day each
was made, and found the same thing twice: the rules themselves held, and the seams rotted — an index row missing, a rule
standing in both files, instrument rules written back into the required read after the seam was taken. Having the file open
protected neither; the only thing that ever held a seam was a mechanical check. So the checks come first, whatever shape the
rules file takes next: they are owed by the two references that already exist, and a third reference built without them would
inherit the same record.

**Why `docs/state.md` before the pilot.** HV recommended a nine-unit pilot of a block index next. The larger file in the same
required read was `docs/state.md` — larger than `CLAUDE.md`, with no ceiling, and more than a quarter of it closed or answered history.
Trimming it asks the pilot's own question — does taking content out of the required read cost anything? — of a far larger
population, and moves no rule while it does, because `docs/state.md` is rewritten every batch and never appended to. The pilot
would have bought about 3% of the rules file for a whole batch of the few left before its ceiling. The block index is not
rejected: the re-measure decides it.

**Why the trim is a triage, not a deletion.** The queue's whole value is that nothing in it is lost. Every item was read
against the code before it moved; an item fixed, overtaken or superseded moves to the archive verbatim, an item still owed or
not settled stays, and a doubtful one stays — a doubtful item is cheaper kept than wrongly archived. The archive sits beside
the changelog's, in `DoD-archive/`, reached through the live file's own header, which is the pattern the changelog's cut taught.

**Why a subject cannot be checked by its words.** Two word-based tests were measured for "is this block an instrument rule"
and both failed: the instrument file's own vocabulary scored a rule about kept content as high as a rule about superseding a
gate, and the seam's own nouns — gate, sweep, control — are game words too. A rule's subject is a judgment. What a check can
hold is the moment a block is written: the file's blocks are a known population, so a new one waits until its author has
said which file it belongs in.

**Why the two rules every brief carried are in the instrument file.** A rule in a file costs its bytes once; a line repeated
in every brief costs them every batch, and the brief that forgets it costs a whole verification run. Both bind how a batch
verifies itself, so they belong in the instrument reference — and putting them there is the placement the new check exists
to hold, because the rules that went the other way are why it was built.

**Why Frostbind's copy is refused and the Covenant half kept.** A Frostbind binds two bodies, and a copy is one body: which
body a copied end binds to is not in the card, so every routing invents a rule the card never stated. Refusing the copy is
the rule's own answer — a binding is a card's bookkeeping, and bookkeeping is not carried. The Covenant half is different in
kind: every hop is a card doing what its own text says, and the chain ends at a guard, so it is bounded; stopping two cards
from combining as written would be special-casing, not a repair.

## Four playtest defects, the merchant's place, and the six card-versus-code items (Batch HW) — 2026-10-08

**Why the merchant is an easy fight's reward.** A merchant is a shop the party still pays at, so as the reward for the
hardest modifier in the game it priced the gamble against nothing a party could keep. Severity 4 now pays what it already
paid wherever the merchant was gated — its gold or a rune — and the merchant sits beside the 40 gold of a severity-1
bargain, where taking a shop instead of a little gold is a fair trade and an easy one to read.

**Why a hero's own pick of three never holds a crest rune.** The elite's cache and the bargain's rune are one hero choosing
from his class: a class rune draft. A crest rune belongs to no class and is worn by all four, so in that pick it was a rune
the hero could not take for himself. The crest's runes still reach the party wherever a roll is the party's — the drop, the
Peddler and an event — which is the routing HO found and kept.

**Why an enemy's click zone is its own body.** A hover is a question about the body under the cursor. The zone was one box
for every unit, much larger than any body, and in every warband of two or more it reached over a neighbour, so the light
landed on whichever box sat on top. Fitting the zone to the body answers the question the hover asks; where two bodies
still crowd each other, the meeting is split down its middle so neither can steal the other's hover.

**Why the six go three ways.** Where the card states a feature and the code never paid it — Mark of the Hunt's reset, read
after the body it reads was cleared; Charge's Daze, gone before the bearer could swing; Blood Debt's killing bleedout,
paid nothing — the code goes to the card, because the card is the design and the code was the defect. Where the code is
obeying a rule of the whole game — a stun costs one turn, however long it is laid — the card goes to the code: Counter
Time's two turns and Snare Line's chilled hold are each that rule, and making a stun's length real would change every
stun in the game, which is a system to design rather than a card to repair. Thin Blood was neither: a price that was
never charged is a bug, and fixing it moves no number the rune names.

**Why Boil Over and the Sharpshooter's core change nothing.** The cause was reported before the fix, and in both the cause
is not the code. Boil Over pays exactly what its text says; the text's opening words name the Warrior's resource while
the card spends Blood Frenzy, which only the Berserker's core carries — so the words are what is owed. A core rune taken
after class selection waits unworn until it is slotted, which is a rule ruled for its own reason (one pick is never two
things); whether the Sharpshooter's should be slotted on the pick is the designer's call, not a repair.

**Why the rite ranks by the chill.** It is the presence rule again: the rite reads the chill, so it ranks by the chill, and
a Glacial Hold's permanent chill is its first pick inside a Rupture exactly as it is bare.

**Why Mana stays.** The Mage and the Hunter run dry and plan around it; only the Cleric is always full, so the fault is one
class's regen and not the resource — and keeping Mana keeps Channel's tempo payout, Mana spent buying speed.

## Nine tags, Downwind's rule, and the shape recon (Batch HV) — 2026-10-07

**Why a case-only difference is a collision.** A chip is read at a glance on a small sprite, not parsed. Snare Line's `SL`
and Slowed's `Sl` are both a Hunter's, both sit on an enemy, and can sit on the same body at once — a player told the two
apart by the case of one letter is a player asked to read where the chip exists to be glanced at. So the rule HU wrote,
that a status's tag is its own, now sets case aside, and nine pairs that differed only in case each lost one member. The
rarer of each moved, HU's rule, so the chips a player reads most stay as learned; two pairs were level on every measure
there is and the newer card moved, because the older chip is the one that has had longer to be learned.

**Why Downwind leaves a card's own bookkeeping alone.** The card copies an affliction: something done to an enemy. A snare
is not only a thing done to an enemy — it is one of the Hunter's trap slots, and a copy that carried his seat counted
against the slot and could refuse his next trap. Vendetta's lock is not only a taunt — it is the one enemy the Warden is
sworn to for the fight, and a copy was a second. In both cases the copy made a second instance of something the card
counts, which no card ever meant. The rule is written as a rule rather than as two exceptions, because the next card that
keeps its own count on a status would otherwise be found the same way these two were: by a player losing something.

**Why a copy that skipped its original's route takes it, rather than being refused.** A copied Ruin stack that landed a
body on the threshold armed nothing, so the detonation it should have caused never came; a copied poison of one that could
not be cleansed could be. Both were the copy skipping the door the original came through, and both were against the player.
Refusing the copy would have fixed the defect by deleting the card's promise; routing it keeps the promise and makes the
copy a real one. A real Ruin stack is seen by Covenant of Ash too, which is that card's own rule applied to a stack it could
not see before.

**Why Frostbind waits.** A Frostbind is a binding — two bodies on one chain, every effect of it read through the partner —
so the rule itself names it, though the brief asked for it to be routed. Routing a one-body copy of a two-body status means
deciding which body the copy is chained to, and every answer authors something the card does not say: a third body on a
two-body chain, or a second chain whose pairing the Carrion rune has no rule for. That is the designer's choice, so the copy
stays the chip it was until it is made.

## The bar pages, Downwind is bounded, and every route a chill or a burn takes (Batch HU) — 2026-10-06

**Why the Abilities list pages instead of scrolling.** The list is a column of discrete buttons, and a scroller puts a card
somewhere different every time the list is opened: a player hunting for Fireball mid-fight finds it at whatever height the
last scroll left it. A pager keeps every card at a fixed place on its page, so the hand that learned where a card sits finds
it again next turn. A page is exactly the rows the hotkeys reach, which makes page one the keyboard's page; the pager exists
only when the list overflows, because a control that is always there trains the eye to skip it, and in normal play it never
appears — the widest bar a hero raises fits one page. It is the debug menu's unlock-all that overflowed it, and that is not
nothing: under it a Mage's Fireball, Frostbolt and Blizzard sat off the top of the screen and past every key — for the
designer's own party, every card that lays a Chill — which is the likeliest reason the designer testing Rupture saw none.

**Why a copied freeze is an ordinary one rather than no copy at all.** Downwind's card promises every affliction an ally
applies; refusing Frozen would be a hole in the card a player can find by reading it. What the copy must not do is carry what
the Glacial Hold engine keeps of a freeze — the hold's length, which is the engine's and is managed by it (one enemy, a
charge, a release). A bounded freeze is the affliction without the engine; the hold stays the Cryomancer's alone.

**Why the copy drops the boss override.** *Hard control lands on a boss only once it is Broken* has one sanctioned exception,
Pommel Strike's Perfect, and an exception is a property of the card that bought it, aimed at that card's target. A copy that
carried it onto a second boss was spending the card's privilege on a body the card never aimed at.

**Why every route to a Rupture was derived, and not one door trusted.** The designer reported not seeing the composition, and
two reports read as if they disagreed about whether anything laid a Burn or a Chill around the status door. They did not —
one spoke of a status arriving, the other of a standing chill's stack count being rewritten — but the only answer worth giving
was the population: every write of either, every carrier and rider driven, every card cast on a burning and a chilled board.
All of them reach the composition. The designer's missing Rupture was most likely the bar, not the door.

**Why a meter state is not a conjunction half.** A conjunction is one status made of two, and a cleanse takes a status whole.
Broken and Bleed are meters with a chip on top: a cleanse would lift the chip and leave the meter, so the body would read clean
and stay Broken, and a carrier would cast a chip with no meter behind it onto an enemy. The Warrior is not left out by it —
Sunder, a Stun and a Taunt are all in his kit — so the re-cut conjunction is built on what he already lays.

**Why Broken stopped counting as a debuff for Iron Will.** The breadth count has excluded Broken by rule from the day it was
written, because Broken is the meter's state, not something anyone laid. The talent's own count did not, so a Broken hero
holding *Mitigation per Debuff You Carry* took a debuff's worth less damage for being Broken — the one state in the game meant
to be a punishment softening itself.

**Why two chips must never wear one tag, counters included.** A chip is the only thing on the nameplate a player reads at a
glance, and a tag shared by two statuses is a lie on screen whichever one it is. A counter owns its letters too: Blighted's
`Bl` reads as a Bleed counter that lost its number, Cripple's `C` as a Chilled with no stacks. Where one of a pair is met far
more often, the rarer one moved, so the chip a player reads most stays what he learned.

**Why a report that has not filled its tokens has not reported.** The verdict is the one line the next batch is built on. HT's
committed report was whole, but the draft that stood in the tree all through the acceptance run was not, and it was read as the
report. A draft that nothing in the tree reads can wait in the scratchpad until it is true.

## Two rulings, and the census that opens the rest of the ladder (Batch HT) — 2026-10-06

**Why the Ritual Chanter's rite thaws the chill inside a Rupture instead of lifting it.** The rite's rule since Batch V is
*Chilled loses one stack, never the pile* — one enemy turn must not erase four turns of the Cryomancer's work. The rite
reads `chilled` to apply that rule, and every other reader that asks for `chilled` finds it inside a composition; the rite
did not, because it took its pick through the generic cleanse door, which reads the top level. So a Rupture — the target a
player spent two turns assembling — was the one body the rite could strip whole, Burn and every stack of the chill. That is
one enemy ability deleting the best play in the game, and it is not a carve-out to stop it: it is the presence rule applied
to the one reader that missed it. The rite ranks and thaws a chill inside a Rupture exactly as it would a bare one; at the
chill's last stack the chill goes as a bare one's does, the Rupture ends by it and the Burn stands alone. A generic cleanse
still takes a Rupture whole — it is one status — and nothing about that changed.

**Why the rite ranks a Rupture by its chill, not by the Rupture's own clock.** The rite takes the longest-lasting debuff.
A Rupture's clock is the shorter of its ingredients', so a Glacial Hold's permanent chill inside one would have ranked by
the Burn beside it and stopped being the rite's first pick — a bare permanent chill always is. "Exactly as on a bare chill"
is the ruling's own phrase, so the chill inside ranks as the chill would. The other reading (rank by the Rupture's clock)
is the smaller change, and it is priced in the report so the designer can choose it.

**Why the screen says degree and the code says tier.** The player already reads *tier* twice — the talent tree's (Tier
Costs, Tier Gates) and the zones' (Zones & Tiers) — and a third meaning is one too many. *Degree* is better than a neutral
word because burns have degrees: a second-degree affliction reads as worse than a first, which is the whole idea. The
identifiers keep *tier*, as they keep *engine* where the player reads *core rune* (HL §2): the words a player reads move,
the code does not, so nothing downstream was renamed to change a word on screen.

**Why each ingredient keeps its own clock — and why the brief's reading was the defect.** Read literally, *the component's
own rule applied to the composition's clock* would let a Glacial Hold's permanent chill, re-applied, reset a Rupture to
permanent — an endless Burn paying endless Break. That is the Shared Ruin's shape (FC): a loop that feeds itself. The build
kept a clock per ingredient and derives the Rupture's as the shorter, so the brief's own lean, as worded, was the thing
that would have broken it, and the build was right. It is written down so a later reader does not take the difference for
drift.

**Why the longer ingredient survives, and why the conjunction works on heroes.** Composing must never cost the longer
ingredient's tail: that is the additive rule applied to time. And one rule for one body: a hero chilled by the Hoarfrost
bargain and burned by an Ashblade is ruptured too. It almost never happens — none in 300 runs — so it costs the player
almost nothing now, and the day an enemy is given a chill the rule is already built.

**Why Rupture's figure stays at 10, and why the sim does not get a vote.** A Rupture lives one to three ticks, so it pays
10–30 Break against a meter of 100 — about one strike's worth for two heroes' turns. The sim's 872 Break over 420 fights is
not a measurement of that: the bot makes Ruptures by accident, because it casts the Mage's fire before his ice, and most
of its Ruptures die with the body. The designer's play is the instrument for this figure, and the watch condition sits
beside the constant so the next tuning pass reads it there.

**Why a census and not five more statuses.** The brief that asked for Cripple, Poison, Bleed, Sunder and Dazed was asking
for five guesses. HR's fire-and-ice table is why Rupture is a real design — it said who lays each, who reads each and what
each is worth. The same table for everything a hero puts on an enemy makes the design space the answer rather than a list.
It proposes nothing: the next conjunction, its halves and its class pair are the designer's, and the census is what they
are decided on.

**Why a meter state cannot be a half as the table stands.** Broken is the Warrior's currency, but it is not a status
anybody lays: the Break meter writes its chip directly, with no clock of its own (the meter ends it) and no applier, so
the status door — where every conjunction is made — never sees it, and the cleanses that take a composition whole would
take its chip while the meter stayed broken. The census prices what accepting it would cost and lists what a Warrior can
lay instead; it builds nothing. And Broken is not alone: Bleed's chip is written by its meter the same way, so Contagion's
Bleed half meets the same door — of the four designed, only Seize is two statuses the door can see.

**Why two of the four names changed.** *Blight* is already a live status (Blight the Well's *Blighted*); *Breach*
near-misses the Break vocabulary by its stem. *Contagion* and *Marrowfire* replace them in the record — and *Contagion*
is reported, not quietly kept: the reserved contagion space (BA §1) is that word's own rule.

## Conjunctions: the mechanism, and one of them (Batch HS) — 2026-10-05

**Why two afflictions JOIN instead of cancelling.** The first idea was a clash: Burn and Chilled meeting on one body
would consume each other and pay something for it. It would have taken away exactly what the game already pays for having
both — Firedraw's deepest draw wants a burning enemy carrying another spec's debuff, Overburn counts burn-turns, every
breadth reader counts the two as two, and Snare Line stuns a chilled target for longer. A cancellation is a subtraction
dressed as a reward. A conjunction is the same meeting made additive: the two become one stronger status that still
carries both, so nothing that read either goes hungry.

**Why the ingredients still count as standing, and as two.** If a Rupture hid its Burn, every fire card's gate, Pyroblast
and Overburn would stop seeing fire the moment it formed, and the player would be punished for building it. If it counted
as one affliction where it had been two, the Trapper and every card like him would pay less for the better board. So the
ingredients are presence, and tier is weight: a tier-two status counts two. That is the designer's tier idea doing the
work that keeps the mechanic additive.

**Why nothing runs twice.** Presence is about what a card SEES. If the Burn inside a Rupture also ticked as a Burn beside
the Rupture's own tick, joining would double the fire for free. The Burn ticks once, as the Rupture's, and the Rupture's
own half — the Break — rides that tick.

**Why its clock is the shorter one, and why the longer one survives it.** The shorter clock is the system's tension: chill
on turn two for three turns and the window to build on it closes on turn five, so the ladder is not "do three things
eventually". Each ingredient keeps its own clock and the Rupture's is always the shorter of them, rather than one clock set
at the moment it formed — otherwise a permanent Glacial Hold chill re-applied would "reset" a Rupture to permanent, and the
Burn inside it would never end. And when the shorter runs out, the longer goes back on the bar with what it had left:
joining should never cost the player the tail of the better ingredient.

**Why a cleanse takes it whole.** It is one status, on one chip. A cleanse that took half of it would be a cleanse that
takes a chill stack off a pile, or a Burn off a Rupture, which no cleanse in the game does. The cost of that is real and it
is recorded: a joined pair is one cleanse from gone, where two chips were two.

**Why a second Fireball still adds its turns.** Re-casting an ingredient follows that ingredient's own rule — Burn adds,
Chill stacks and restarts its clock — because the other answer, refusing it, would make a card dead on a target the
player had just improved. The two rules disagree with each other, and that disagreement is the game's existing one.

**Why Break, for Rupture.** Break is the currency the Mage has no lever for; the Occultist's madness lane waits on a Broken
target and his pool has nothing that grinds the meter; and Bonecracker and Breaking Darkness already pay for Break that
lands. A Rupture is fire and ice cracking a body open, and the meter it fills is the one that says so.

**Why one, not five.** The sim cannot price a conjunction: the bot casts the Mage's fire before his ice and will almost
never build one on purpose. The designer's play is the only instrument, and five at once would be five unmeasured numbers
with no way to tell which is wrong. One ships, is played and tuned, and the next arrive against a number that has been
felt. A tier three is held to a higher bar before it is built: it must do something no card can do, or the ladder is a
damage dial with extra steps.

**Why no draft label yet.** The label that names which conjunction a card touches is what the decision the designer
wants rests on — but with one recipe and four heroes there is nothing to look up. It ships with the second and third.

**Why no event, and no bargain merchant, in the first three nodes.** The first nodes now teach combat before they offer
shopping — that is the better reason. The other is the gold: an event pays none, and the events the generator moved into
those columns were most of the runs that reached their first shop short of 150; a merchant bought with a bargain's gold
is a merchant for the player with the least gold in the game, which is no reward at all.

## The bag splits, the nameplate speaks, and the first nodes sell nothing (Batch HR) — 2026-10-05

**Why a class rune lives with its hero again.** The designer met the shared bag in play as *"I cannot tell whose rune
this is."* One bag of twenty held every rune nobody wore, all four classes together, and the only way to know whose a
rune was, was to read its label. A rune held by the hero it belongs to cannot lose its owner, and the nameplate can count
it. The bag stays for the Crest's runes, which belong to no hero, so the one shared place left holds the one kind of rune
that is shared. This undoes half of what pooling did, and it was pooling that lost the ownership.

**Why eight a hero, and six in the bag.** Eight unworn sits beside a hero's three slots and two core slots, so a hero can
carry a second set of runes for a different fight without throwing anything away. The bag only ever holds crest runes,
and there are four of them; a party can hold one of each, so six is the pool and room for two more before the cap means
anything. Both are proposals, measured in HR's report, and both bind only at intake: a save that arrives over the cap
keeps everything.

**Why a full holding is the hero's own question.** The full-bag panel already asked the right thing — drop one to take
this, or leave it — and with the holdings split, the runes that answer it are the ones that hero holds. A shared panel
would make the Warrior's drop cost the Mage a rune.

**Why the marker is a count and not a flag.** A marker that cleared when a menu was opened would say nothing is waiting
while runes still wait. The count is read off what the hero holds every time the map is drawn, so it can only be wrong if
the holding is.

**Why no Peddler and no Smith in the first three nodes.** A run starts with 60 gold and a rune or the smith's first
upgrade costs 150. The generator put a trade node in the first column of two maps in three, where the player could buy a
potion and nothing else. The gate is on the run's first nodes and not on every zone's, because by the second zone the
gold is there. The positions the shops leave go to events and fights by the generator's own rule, and the events pay no
gold — which is most of the runs that still reach their first shop short of 150.

**Why a rune the game cannot pay is not offered.** There is no reading where offering it is better: the player would
spend a drop, a slot or 150 gold on nothing. The battle's refused line stays for a rune already worn when a build began
refusing it, because an old save can still carry one.

**Why the Break heal says *furthest from full*.** The rule heals the standing hero lowest by share of his health, and *the
lowest-health hero* reads as the hero with the fewest points — a Warrior at 100 of 223 and a Mage at 90 of 173 are
different heroes under the two readings. Tithe and the talent pay at the same place, so they say the same thing.

## One magnitude, one key, and the word the taxonomy is missing (Batch HQ) — 2026-10-01

**Why Dead Air is 75%.** A rune that pays while the Mage is down stands in for the Mage, so its figure is what the Mage
was doing. He deals a bit under half of the four heroes' damage, so the three who are left need about seven tenths more to
do the work of four, and 75% is that figure. At 50% he was half-replaced for no reason. Dirge's 45% rests on the same
logic: three heroes at 1.45 deal more than four at 1.00.

**Why Dead Air's worth over a fight does not move it.** Measured, Dead Air at 75% is still worth less over an average
fight than the other two crest runes, because no Mage stands for only a tenth of a fight. That is how often the
condition holds, not how much the rune pays when it does. Raising the figure to match the others would pay a rune for
the Mage staying alive, which is the wrong thing to reward. Empty Pulpit's small share of the damage taken in a won
fight is the same kind of number, so it is watched, not tuned.

**Why Dirge is not a way to farm a death.** It is tempting to read *the rest deal more while a hero lies fallen* as an
invitation to let one fall. It is not: a fallen hero cannot act, cannot heal, and makes the fight longer, and measured,
Dirge lowered how often heroes fell and carried runs deeper.

**Why the core-rune condition is read as the fight runs too.** It asks whether a hero who stands carries a core rune, and
a hero who falls stops standing. Read only as the fight opened, a rune on it kept paying after its one holder fell — the
same staleness the other four questions lost a batch earlier. Leaving one of five stale would be a trap for whoever
authors the first rune on it.

**Why *Breaking Heals a Hero* says less, and its rule does not do more.** Its words promised a heal for every point of
Break dealt; the rule pays only for Break an attack lands. The same rule is Tithe's, whose words were narrowed for the
same reason. Widening the rule would change a talent every class buys, which needs its own measurement, so the words
were corrected and the rule left alone.

**Why a broken rune's line in the log is in a player's words.** The game refuses a rune whose effect it cannot pay, and
the reason it gives is a programmer's. A player can still meet such a rune — a modified data file or an old save can
carry one — so the line in the combat log says plainly that the rune cannot work as written, and the programmer's reason
goes to the error log.

**Why there is a word for a conditional rune.** The labels that say what gates a rune had one word left, *tradeoff*, and
three runes whose whole nature is that they pay only some of the time had none. Naming the shape makes the rule that
comes with it visible: a rune that pays only some of the time pays more than one that always pays.

## The condition as a fight runs, and the three runes it makes real (Batch HP) — 2026-09-30

**Why the condition is read as the fight runs, and not at the spawn.** Read once, as a fight opens, four of the five
questions a crest can ask about the four heroes had one answer in a run played forward — one of each class, all
standing — so a rune about a missing Cleric or a fallen hero paid only a player who quit a fight and came back. The
designer weighed four answers: let a roster leave a class out, keep a fallen hero down between fights, leave the runes
unbuilt, or read the heroes as the fight runs. The last was chosen because it fixes all three runes rather than one,
keeps HL's whole door instead of routing around it, and makes the runes better than they were written: *while no Cleric
stands, every hero takes less* is a moment in a fight, where *you recruited without a Cleric* was a choice in a lobby.

**Why a switch rebuilds the number instead of taking it back.** Taking 0.25 off 0.35 does not land exactly on 0.10 in
the arithmetic a computer uses. A hero who went through a cycle — the rune on, off, on — would carry a figure a hair
from where he started, and a second cycle would move it again. So each touched stat keeps the value it had before any
such rune wrote it, and is rebuilt from that value and whatever holds now. The same set of runes always yields the same
number.

**Why a live rune may change only what the game re-reads on every blow.** A number the game reads fresh — damage dealt,
damage taken — can be changed mid-fight and the next blow sees it. A number the game has already turned into something
cannot: maximum health built a health bar, Attack was scaled for the run's wins, and a companion copies its Hunter's
armor and speed the moment he calls it. Changing those mid-fight would leave the bar, the scaling or the beast behind, so
a rune that tries is refused when the game loads it rather than failing quietly in a fight.

**Why the three figures are 50%, 50% and 45%, and why each is a proposal.** A rune that pays only while a hero is down
pays about a fifth of a fight, so at the brief's 12% and 25% it was worth a small fraction of what the same effect with no
condition would be, and nothing about a run moved. FN's old finding — a rune with a condition at the flat price is
strictly worse — is answered by the figure: while it holds it pays several times the bare effect. The figures were set
so that over an average fight each is worth a large share of a flat 10% on every hero. Dead Air cannot be brought that
far without an absurd number, because how often no Mage stands depends on which Mage, so it is the one to watch in play.

**Why Fellowship is retired rather than turned down.** The heroes carry about 0.3 debuffs a round. A crest rune that
cleanses covers all of them at any figure — one cleanse a hero a turn is already far more than is ever needed — so no
number makes it a choice rather than a switch that turns off a whole layer of the game (the Cleric's Unburden, a rune,
two talents, a core rune, four cards) for about 2% of damage taken. The shape was the fault, so the rune went.

**Why Tithe's words narrowed rather than its rule widening.** The rule reads the Break an ordinary attack lands, and the
talent *Breaking Heals a Hero* is paid through the same rule on every class that buys it. Widening the rule would have
moved a talent nobody measured for it. The words were what was wrong, so the words changed.

## The supply route, the trap, and the first crest runes (Batch HO) — 2026-09-30

**Why card text and comments do not name a number a constant holds.** One move of Faith's threshold left four kinds of
text speaking the old figure: a card, two handlers' comments, and two rows of the Master Document. The older rule said
to sweep for the number whenever a constant moves, and that sweep keeps missing a copy. The cheaper
rule is to not write the number: a text that says *reaches the cap* is still true after the cap moves. Elevation's card
was the worked case, and its ruled words were chosen over *within two stacks of the threshold* because that wording
still spoke the grant. A card does still state its own effect — *gains 2 stacks* — and this batch reads the rule as
binding a text that quotes another rule's number; that reading is the designer's to confirm.

**Why the trap was closed by having every hero carry his starting values.** A rune, a talent and a crest all work the
same way: they add their figure into the hero's config before the fight builds him. Adding to a value that is not there
leaves only the figure, so a healing bonus became the hero's whole healing. There were three places to mend it — every
effect, the adding function, or the config — and the config is the one that mends all of them at once and needs no list:
the starting values are read off the unit's own declarations, so a stat declared later is carried by doing nothing.
A hand-kept list would have been a second copy of the unit, and it would have gone stale the day a stat was added. Holy
Conduit adds its share for the same reason. Parry is the one stat whose "starting value" was a sentinel meaning *use
the baseline*; the hero's config now carries the baseline itself, and the result is floored at nothing, because a price
that took it below zero would have read as the sentinel again and handed the baseline back.

**Why the saved-run change is reported as a magnitude.** Closing the trap makes two retired runes pay what their words
say where they had been stopping all healing. That is a repair, and it is also a number moving on a run somebody may
hold, so it is written down with its arithmetic rather than left inside a refactor. It was measured on a save carrying
each rune, on the old code and the new.

**Why no supply route was built.** A crest rune belongs to no class, and the fear was that every roll asks for a class
and so none would ever offer one. They do not ask for a class; they ask whether the rune's scope admits the hero, and
the Crest's scope admits every hero. So every door offered one already. What was missing was small and was about words:
a roll asks one hero at a time, so the screen that shows the roll named that hero.

**Why a crest rune wears no marker and its surfaces say whose it is instead.** A core rune wears *(core)* because it
sits in a list of ordinary runes and changes what the hero is. A crest rune is met either in the slot the screen already
calls the Crest, or in a row that now says *for the crest* — and a marker on the name would say the same thing a third
time. The words that needed adding were the ones at the moment of choice: a row in one hero's name offering something
that hero will not wear.

**Why *every hero standing: false* reads its value, and why a rune using it must say when.** A condition nobody can
write the negative of is half a condition. It is read once, as the fight opens, because a crest's effect is stamped on
the heroes at that moment and cannot be taken off mid-fight; so a hero raised during the fight leaves it as it was. That
is only fair to the player if the rune's words say when it looked.

**Why Tithe and Fellowship write counters of their own.** Each pays through a rule the talent tree already has, and the
simplest build would have been to write the talent's own number. The rune charter forbids exactly that — a rune's
figure sits beside the talent's and the two are summed where they are read — because a rune that writes a talent's
counter is invisible to everything that checks the two layers apart, and the log cannot say which of them paid.

**Why Tithe is proposed at 30%.** Its brief asked for the number to be found, not assumed: a tithe that heals 2 is
flavour, and one that heals a third of a bar is the only card anybody wants. Measured, a third of a bar a round is out
of reach at any percentage — the rule it pays through sees about 41 Break a round, not the 47 to 69 the heroes deal —
and *heals 2* is what about 12% does. Between those, 20% could not be seen in how often heroes fall, 40% more than
halved it, and 30% moved it by about a third while changing nothing about how long a fight lasts. It is a first guess
made on a party with no talents at the middle difficulty, with the rune worn from the first fight, which flatters it.

**Why Tithe does not pay on all the Break damage the heroes deal.** It pays through the talent's rule, which reads an
ordinary blow as it lands. Break from a card's own effect, a trap, a companion and the Long Watch's carry are dealt by
other routes that never pass that line, and a blow into an enemy already Broken applies none. Widening it is a
magnitude change on a talent every class can buy, so it is the designer's, and until then the rune's words promise a
little more than the rule pays. The Master Document says exactly what is read.

**Why Fellowship ships at 1 although it clears almost everything.** One is the smallest the rune can be: each hero,
each turn, one debuff. The supply is thirteen times what enemies apply, so the number is not the lever — at 1 it
already clears 96% — and the brief said not to raise it. It ships because what it removes is small in ordinary fights,
and it is flagged because of what it switches off: the Cleric's own cleanse has nothing left to do, and an enemy that
is ever given a stun would find it cleared before it bit.

**Why three of the five crest runes were not authored.** Each pays only when a class is missing from the heroes or a
hero is down as a fight opens. The draft always seats one of each class, and a won fight raises the fallen, so a run
played forward never opens a fight in either state; the only way in is to quit a fight after a hero falls and resume
it. A rune that ships and cannot pay is worse than none, and one that pays only for quitting is worse than that. The
standing answer to a rune like this is to report it, price what would make it real, and let the designer choose — not
to ship it and not to bend it into something else.

**Why the no-Warrior and no-Hunter crests were cut.** The designer's reasoning, recorded so they are not proposed
again: a missing Cleric can be paid in mitigation and a missing Mage in damage, because healing and burst are things a
number can stand in for. A Warrior tanks by being the one enemies aim at, and a Hunter works through marks, Focus and
companions; neither hole has a stat that substitutes for it, and a number standing in for a mechanic is a rune that
reads nothing about the heroes at all.

**Why the blacksmith test buys a pairing that can answer its question.** The test bought whatever the counter put
first and then asked whether that kind of upgrade could still be offered on another card. For the one kind that fits a
single card there is no other card, so about one run in fifty-four it failed without anything being wrong. Fixing the
dice would have kept it green and blind; widening what it accepts would have stopped it asking. Buying the first
pairing the question can be asked of keeps the question and removes the accident.

**Why a batch clears the last batch's test copies and not its own.** Each isolated copy leaves a folder beside the
player's saves, and nothing ever removed one. A batch's own copies are what it would go back to if something it shipped
looked wrong the next day, so they stay one batch; the one before that has no such use. Clearing is a move to the
Trash, so it can be undone.

## The ceiling, seven rulings, and what a crest payload can write (Batch HN) — 2026-09-29

**Why the ceiling moved a third time, and why a fourth is not the answer.** `CLAUDE.md`'s ceiling exists because every
batch pays the full read of that file. Re-deriving it off the file's own size buys ten record batches of room each time
and nothing else — which is why the third run was taken now (the file stood two record batches from 410) and why the
next arrival is answered by a recon on the file's shape instead: an index with subjects read on demand, weighed against
one file whose ceiling keeps moving. A ceiling that only ever rises is measuring nothing. Splitting the reasoning out
stays rejected, for the reason GY gave: the reasoning is what stops a settled question being argued again, and a batch
only meets it by reading it.

**Why Guard Change is the swap the Stances bring.** It is the one unconditional swap. Precision Strike, Feint and
Wheeling Cut each cost Rage, sit on longer cooldowns and switch stance as a side effect of a strike, so carrying one of
them would hand every Stances holder a damage card the engine does not need. With it comes Battle Poise's free pivot
firing for every Stances holder from the first fight; that turns a conditional card into a real one for that engine.

**Why the stances read +30% dealt and −15% taken.** The ruling named two numbers and they are the two headline ones:
Aggressive deals 30% more, Defensive still takes 15% less, both downsides stay 10%, and Formless — defined as both
stances' upsides — deals 30% more too. The other reading (every upside 30%, every downside 15%) would make Formless
deal 30% more and take 30% less with no downside, and would halve what the Bared Guard's price takes back; nobody has
priced either. It leaves Defensive the weaker stance, and whether that matters is for play to say.

**Why Faith pays on the full peak.** An ally's count caps at the threshold and pays on the highest it held, so at eight
the top is 16% less damage taken and 12% more dealt. Capping the paid peak apart from the threshold would be a second
number for one idea, and it would make the rune that lets allies hold one more stack pay nothing. The Devout's own
count never releases, so once he tops out he keeps the top for the fight; that is the thing to watch in play.

**Why the Fourth Stack is Forbearance.** Its old name counted stacks, and eight made the count wrong. Forbearance says
what it does — the release is held back — in the Cleric's register of rites and virtues. It ships as the one word, the
way the pool's other one-word runes (Clarity, Abundance) do, because the live runes are bare-named.

**Why the empty pouch says core runes are found in play.** The old line said they come with the other runes, which
reads as though a core rune arrives attached to another rune — the very confusion the playthrough's Fireball report came
from. The new line says where one is found and nothing about arriving with anything.

**Why a party condition counts the heroes standing, not the roster.** Counting the roster would make "every hero
standing" mean nothing and turn every condition into a choice made once, at recruitment. Counting the standing means a
fallen hero switches a conditioned crest off for every fight until he is revived, on top of the party being a hero down
— a real cost of losing someone, chosen rather than overlooked.

**Why a core rune taken from a cache goes to the bag.** Slotting it on the pick is exactly what produced the playthrough's
complaint: one choice handed over a rune and a card with nothing said. A core rune changes what a hero drafts for the
rest of the run and takes one of his two core slots; that is a decision for the rune panel, not a side effect of a cache.

**Why the census comes before any crest rune.** A crest rune can put a stat on every hero, but "a stat" hid three shapes
that do not do what a stat says: a field the hero does not have is dropped without a word, a field the spawn does not
give every hero replaces its default instead of adding to it (a healing bonus would cut every non-Cleric's healing to
the bonus itself), and a party-wide stamp takes the best holder once, so four copies are one. Writing crest runes against
that list, rather than discovering it rune by rune, is the reason the census ran first.

## What the playthrough found, and the party condition (Batch HL) — 2026-09-29

**Why a core rune taken from a cache waits in the bag.** A core rune brings the ability its rule cannot work without —
the Rune of the Cryomancer brings Razor Ice. When the cache slotted one the moment it was chosen, the ability appeared in
the kit with no act of the player's, and a pick that hands over a rune and a card reads as two things from one choice,
which is what the designer met. Equipping is already its own act everywhere else since the bag; the cache was the last
door that did it for him. An ordinary rune is still worn at the pick while a slot is free: it brings nothing with it.

**Why the Peddler sells no core rune.** A core rune is dealt at class selection and found in play. Selling one turns the
second core — the biggest decision a hero's run makes after the first — into a purchase, and it was also how a core rune
used to arrive slotted from the counter. Drops, caches and bargains still carry them.

**Why the Rune of the Swordmaster brings Guard Change again.** The test for what an engine brings was *does it pay
anything without the card*, and the stances do — Aggressive pays from the first blow — so Guard Change went into the
draft. But the stances are a toggle, and the designer took the rune and could not toggle it. A rule that is a switch
nobody can press is missing, whatever it pays untouched. Guard Change is proposed because it is the one unconditional
swap; the others cost Rage and sit on cooldowns.

**Why ten cards stopped asking for a target.** Each of them works on its caster, the whole party, or picks its own
targets, and none reads the enemy it asked for — the choice was a click that did nothing. They were missing from the
list of cards the turn treats as self-cast, which a new card joins when it is written.

**Why "(core)" and no "Engine:".** The designer renamed them for the player: the word on every screen is core rune, and
the rune's card shows its rule without scaffolding in front of it. The code keeps saying engine, because renaming
identifiers buys nothing a player can see.

**Why the Bastion banks only what is blocked, parried or absorbed.** Those are the three things a guard does. Armor
works on every blow whether the Warrior guards or not, so banking it turned a passive stat into a steady income, and the
rune stopped being about guarding.

**Why Mercy's damage cut needs no new cap.** Mercy's bar already holds five, so at 5% a stack the most it can cut is a
quarter — the premise that it was uncapped was not the game's. A rune or node that raised the bar would raise the cut
with it, and nothing does today.

**Why Faith at eight moves more than the release.** The count caps at the threshold, and Faith pays on the highest count
held, so the deeper bar lets an ally's held benefit — and the Devout's own — climb to eight stacks, where three used to
be the ceiling. The ruling was about how often a release comes; the depth moving with it is its consequence, and it is
reported with its numbers so it can be ruled on its own.

**Why the run save refuses a newer save and keeps it.** An older build that reads a newer save misreads what it does not
know and writes it away on its next save. A build cannot protect its own saves from older builds — they have no refusal
— but it can refuse the saves of builds newer than itself, from now on, and keep them whole for the build that can read
them. The refusal deletes nothing, because a run is still a run the player was in the middle of.

**Why a party condition is read once, as a fight opens.** Who is in the party and which core runes they carry cannot
change inside a fight, so an effect stamped on the four as the fight opens stays true to the end. Whether all four are
still standing can change on any turn, and an effect stamped at the start that the fight made false would be a rune
telling a lie — so that half waits for a way to take an effect off a hero mid-fight.

## Runes drop, and there is a bag (Batch HK) — 2026-09-28

**Why the bag holds only the runes nobody is wearing.** Four heroes wear three ordinary runes and two engine runes
each, and the crest wears one more: twenty-one slots in all. If a worn rune counted against the bag's twenty, the party
could never fill every slot it has. So a rune is either worn (on a hero, or in the crest) or in the bag, never both,
and equipping takes it out of the bag while unequipping puts it back.

**Why a drop is drawn flat over runes, not a class first.** The ruling is that a drop is always for a class in the
party, and that a crest rune drops from the same source as any other rune. Drawing a class first and then a rune would
give each class a quarter of the drops — and would give the crest, if it were a fifth choice, a fifth of every drop even
with one crest rune in the game. Drawing one rune flat from everything the party could be offered keeps a crest rune at
its fair share and still only ever drops a rune for a class the party holds.

**Why only a normal fight drops one.** The ruling names normal fights. An elite already pays gold, an item, a draft and a
rune cache; a mini-boss pays an upgrade pick; a zone boss pays a relic, an ability pick and a slot. Adding a drop to
those would change what they are worth, and that is the designer's to decide, so it is reported rather than done.

**Why a full bag is a choice for a drop but a wall for a purchase.** A drop is a reward the player did not pick, so it
should never vanish without him seeing it: it waits, and the map shows it beside the twenty so he can drop one to take
it, or let it go. A purchase is something he starts himself, standing at a counter that buys runes back — so the honest
answer is "not until there is room", and the room is one Sell away. That is the same split the item pouch already makes.

**Why an Unequip into a full bag is refused, and why there is a Swap.** A bag that let one more in whenever a rune came
off a hero would not be a bag of twenty. But a hero with full slots and a full bag must still be able to change what
he wears, so a swap moves one rune each way and leaves the bag's count where it was.

**Why selling returns a third, and why the price is read live.** Selling is meant to be a decision rather than free
money: a third back means a rune sold is mostly a rune lost, and the Peddler becomes the place a player fixes the luck
of drops they cannot choose. The price lives in each rune's data and is read there when it is shown, so a rune bought
before the price moved — a save carries every rune it holds — sells at today's price. The shop discount cuts the sale
exactly as it cuts the purchase, so the two can never be played against each other.

**Why a rune bought goes into the bag, even an engine rune.** Equipping is its own act everywhere now. The counter used
to slot an engine rune on the spot; now it goes into the bag like any other, and the hero's panel slots it.

**Why the screens call the party slot the Crest.** The word "party" is kept out of everything a player reads, because
it can mean the four heroes or the heroes and their companions, and that confusion once paid the wrong number for a
whole project. The rune scope keeps the name `party` in the code, as the ruling gave it; on the screen the slot needs a
word that means "one thing the whole group carries", and a crest is that. It is a proposal.

**Why a crest rune reaches the heroes and not the companions.** It is applied as the fight builds the four heroes, and
no companion exists at that moment. Little in the game reads the group as a whole — two talent stamps a rune can feed,
and relics — so "every hero, as the fight starts" is the door there is; a crest rune that wants more needs new
machinery first.

**Why the save moved a version, and why nothing new refuses an old save.** The bag, the crest and the waiting drops are
three new pieces of run-level state, which is what moved earlier versions too. An old save is not refused: whatever a
hero was wearing he goes on wearing in the same slot, and whatever he was holding without wearing moves into the bag —
even past twenty, because a migration that dropped runes to fit would lose the player's things. The cap simply applies
from the next rune that comes in.

## The last twenty-three (Batch HJ) — 2026-09-25

**Why the award floor is measured per class and per set of engines, not per lineage.** A zone boss that has nothing
left in its own pool pays out of the hero's class pool, and the engine gate keeps the cards that need an engine he does
not hold out of that offer. So how deep the payout can go depends on his class and on which engines he has slotted,
not on which lineage he took — he can drop and swap engines, and a lineage outlives the engine it was chosen with. The
old measurement read one lineage's shelf and assumed no engine gate, which counted cards the hero could never be offered
and skipped the other shelves he draws from. Measuring every class with every combination of engines he can slot (none,
one, or two of his six — eighty-eight cases) is the smallest population that is the real one.

**Why a "guaranteed" status is only what the class basic and kit lay.** The talent checks ask whether a talent reads a
status the hero might not be able to apply. Since the merge, every hero of a class wears the same talents, keeps his
class basic and kit whatever he picks, and can drop any engine to nothing. So a card he drafted, an engine he could
drop, or a talent node that has been deleted is not a guarantee — only the basic and the kit are. The old table was
kept per lineage and credited all three; the new one is kept per class and a check makes sure every card it names is
one every hero of the class holds.

**Why some repaired checks had to be proved in both directions.** A repair that moves a check from one shelf onto the
whole class pool looks at more cards (stricter), and at the same time now accepts a card in the pool as long as the
gate keeps it from the wrong hero (looser). A single injected defect can only show one of those halves, so each got
its own: one where only the repaired check goes red, and one where only the old check goes red.

**Why the debug toggle grants the class pool and keeps the boss cards.** It exists so a tester can try a hero's cards
without earning them. When a hero was a lineage, "his cards" were the lineage's; now they are his class's whole draft
pool, which every hero of the class drafts from. The zone-boss pools were not merged, so the boss cards a hero can earn
are still his lineage's, and the toggle keeps granting those; a sibling's boss card his class cannot draft stays out.
It does not ask the engine gate, because a tester is better served by seeing a card on the bar and refused than by not
seeing it at all.

**Why a check that something is absent carries a check that it looked.** A check that a card is in no pool, or that no
hero falls short, passes when it looked at nothing — an empty pool, no seats, a comment where the code was — and it
prints exactly like one that looked and found nothing. So each is paired with a check that fails when what it looked
at is not the real thing. A check of the form *every card that costs Mercy carries its row* is the same shape: it
passes when no card costs Mercy, so it is paired with one that the walk met such a card.

## Half the re-points, and a check nobody ever wrote (Batch HI) — 2026-09-24

**Why this batch did half the list.** Fifty checks were left asking the merged game a question in the old vocabulary.
Each repair is small, but each one also has to be proved: a defect is put into a copy of the game on purpose, the
repaired check has to go red, and the old version of the same check has to stay green — the second half is what
shows the repair was needed and not just a rewording. Measured against the last two batches, fifty of those is two
batches' work. The split is by file, so no test file is left half-repaired: this batch took the sixteen test files
(twenty-seven checks), and the next takes the eight gates and the two remaining test files (twenty-three), which is
where the two largest re-derivations sit.

**Why most repairs say "the class's one pool" instead of "the lineage's shelf".** Since GP a hero draws from his
class's whole pool, and a shelf is only where a card was written down. A check that asked "is this card on the
Berserker's shelf" was answering yes for a card no Warrior could actually be offered, if the pool ever stopped
reading that shelf. The repaired checks ask the pool the game actually draws from, and each was shown to go red when
the pool and the shelves come apart, while its old version stayed green.

**Why two repairs could not pass that test, and why that is the finding rather than a failure.** Two checks called a
sibling lineage's shelf "foreign" to the hero. Under one pool it is his own. The repair takes those cards out of the
"foreign" list, which makes the list smaller — so every defect the new check can see, the old one saw too, and the
old one goes red on the same injected defect. What proves the repair was needed is the defect run the other way: let
the hero be offered his own class's cards, and the old check goes red (it calls his own pool foreign) while the new
one does not.

**Why a check that a name has one definition had to be written.** The game looks a card up by its name through a
chain of tables, and takes the first one it finds. If a card were ever written into two tables, the second copy
would be silently ignored — and every check that reads the pools would read the first copy and see nothing wrong.
Nothing asked this of every card until now. The new check counts where every card is written, off the source, so it
sees even an exact duplicate, which no comparison of what the game hands out can see. It finds nothing today.

## Twenty-one checks retired, and one that could not be (Batch HH) — 2026-09-24

**Why a retired check still asserts something.** Deleting a check leaves a hole nobody can see. Retiring one is a
statement about the game, so every retired check still works out what it used to ask and prints the answer, and its
assertion becomes the fact that made the old question stale: a class's shelves are one pool (since GP), a lineage
opens with its engine's enablers alone (since GS), there is one talent tree (since FX), and no lineage takes a slot.
If one of those facts ever stops being true, the old question matters again, and the retired check goes red and says
so on its own.

**Why one of the twenty-two was not retired.** It was marked "another check asks this better", and that had never
been tested. Tested three ways, the check itself stayed green every time, because it has never asserted anything: it
loops over the four classes where it meant the twelve lineages, a class has no list of its own abilities, and so its
inner loop never runs. A check that guards nothing cannot be replaced by a better one. It goes to the repair batch to
be fixed to what it was for, the way Batch HD fixed the identical loop in another suite.

**Why the dependency is written at both ends.** Six of the retired checks now rely entirely on a check that lives in
a different file. The note at the retired site says where its question went; the note at the other site lists what
stands on it. Without the second note, someone tidying that other check later would silently remove a question they
did not know they were answering.

**Why one helper instead of fourteen copies.** Fourteen retirements rest on the same fact — a class's shelves are its
one pool. Writing that check fourteen times would make fourteen copies that could drift apart, so it lives once, in
the suite fixture beside the pool floors, and each retired site asks it and names itself.

**Why the repair batch gets forty-nine, not forty-eight.** The count was worked out again, arm by arm, rather than
by subtracting: forty-eight re-points, plus the one check that turned out never to run. Every one of the forty-eight
was also checked to actually fire, so the repair batch will not meet a second one like it.

## The remaining stale assertions, derived and sorted (Batch HG) — 2026-09-22

**Why the number was re-derived instead of taken.** Two figures were on record — HA's 110 and `state.md`'s
seventy-three — and both were right about different things: HA's counts the thirty-five pool floors HD later
folded, and the seventy-three still counts three that HB and HC repaired in passing while doing something else.
A repair batch that trusts either one spends its first hour finding out which arms are already done. The number
is seventy.

**Why a line number is not enough to re-verify a census entry.** `check_fk`'s assertion reads today exactly as it
read the day HA recorded it, and it was repaired two batches ago: HC re-pointed the four lines that build the set
the assertion tests, and never touched the assertion. So the check is not *is the line still there* but *has the
code that feeds it moved* — which means diffing the enclosing function, comments stripped, for every entry. Twenty-nine
of the seventy-one surviving arms sat in code that had moved; one of them was a repair.

**Why a retirement gets a control even though nothing is being built.** Three of the seventeen arms marked
"another check asks this better" were marked wrong, and the only way to find that out is to break the thing and
watch. In one case the replacement gate read zero failures. In another it caught one of two leaked enablers and was
silent on the second, because that enabler is the Hunter's own basic attack and the gate exempts it by name — so
retiring the three siblings together would have quietly stopped anyone asking about the Sharpshooter. One is kept.
A supersession is a claim about the instruments, and this project does not take a claim on its own word.

**Why the batch stopped at the price.** The rule is FZ's: if repairing a population in one batch means hours, report
the count, the sort and the method and stop. HD did 56 arms in 23 targets with 26 controls and needed a full battery;
this is 70 in 34, and every re-pointed assertion owes a control that reds it beside one proving the old version did
not. Splitting it by disposition rather than by file means each batch does one kind of thing, which is easier to
check than three. The retirements go first because their controls are already run.

## Fifteen class runes, and the boar (Batch HF) — 2026-09-22

**Why these fifteen read no engine.** After the status runes followed their engines, a hero who took no engine was
offered almost nothing: two Warrior runes, four Hunter runes, and none for a Mage or a Cleric. The fifteen read only
what every hero of the class already has — his three kit cards, his resource, the statuses his own kit lays — so
every class now has at least five runes a hero with no engine can use from the first fight.

**Why "he deals no damage" is read off who the game credits a blow to.** A list of the Cleric's damage sources would go
stale the first time he drafted a new one. The game already records who dealt every point of damage, for the recap and
for three engines that pay on it, so Vow of Silence refuses exactly what that record would credit to him. Break damage
is left alone because this game treats it as its own word.

**Why a bad pairing sits out instead of being refused.** Vow of Silence makes Burning Ground useless. Refusing the
second rune would hide the choice; letting it sit out, with the same sentence every other idle rune uses, lets the
player see the waste and decide. It is the same answer Pack Bond beside Lethal Aim got.

**Why Abundance's shield adds up.** The rune says the extra healing becomes a shield. If a new shield only replaced a
smaller one, most of that healing would become nothing. How fast it stacks under Consecration is measured and reported
so the designer can decide on a ceiling.

**Why Returned Burden sends an effect back to whoever cast it.** The rune says "returned". Sending it back to its source
also makes the card an answer to the enemy doing the damage. An effect with no known source goes to a random enemy,
because nothing says which one it should prefer.

**Why Seeking Missiles spreads.** Each extra missile is counted for one weakened enemy, so that enemy is where it flies.
Paired with Unravel, which weakens every enemy, the volley reaches the whole field. That makes the two runes a build,
as the brief wanted, instead of a single-target spike that grows with the number of enemies.

**Why Aper's stun never speeds up.** A stun that came faster as the bond deepened would end with a boar that locks a room.
A fixed rhythm the player can see lets them hold Powershot for the charge that stuns. That is the point of pairing it
with Opportunist.

**Why Mark of the Hunt is offered again without Pack Bond.** The earlier gate rested on the claim that the card paid
nothing without Pack Bond, but the companion's half never needed it. A card that half-works is a fair offer, so it goes
to every Hunter with a pet. Beside the Sharpshooter's engine it still sits out, because there both halves are dead.

**Why Long Poison is back for every Hunter.** Snare Trap is in every Hunter's kit and its snare lays exactly the Poison
Long Poison reads. The earlier census missed it because the snare springs on the enemy's next turn, not when it is cast.

**Why Venom Coating waits on Trapper.** Every Poison it promises is paid inside the Rune of the Survivalist's own on-hit
rule, so without that engine the card spends a turn and does nothing. It is offered only while the engine is equipped,
the same rule every other card that needs an engine follows.

## Gates and doors (Batch HE) — 2026-09-22

**Why six runes follow the engine that lays what they read.** Long Fuse, Killing Cold, Deep Cold, Long Poison, Mirror
Guard and Slaughterhouse read a status or a stance that no class kit lays, so after the runes moved to their classes
they were offered to heroes with nothing that could pay them. Gating each on any source of its status — the engine or
a drafted card — would be more accurate, and it needs a fourth kind of gate for six runes. Gating each on the engine
that authored the status is one table everybody already reads. The cost is accepted on purpose: a hero who drafts a
Burn card without the Pyromancer's engine cannot use Long Fuse.

**Why the runes also stop paying without the engine, not only stop being offered.** A rune held without its engine is
shown as sitting out, and that sentence is only true if it pays nothing. These six (and Bared Plate) had always paid
whenever their status was present, so the gate had to reach the line that pays them as well as the offer.

**Why Bared Plate belongs to Heavy Plating.** Its price is the Block roll, and a Warrior without Heavy Plating has almost
no Block to give up — the rune was a free +25% Break damage for most of them. A tradeoff whose cost exists for one
engine's holder belongs to that holder.

**Why Mark of the Hunt sits out with Pack Bond.** Half the card pays only under Pack Bond and the card never said so,
and it still paid beside Lethal Aim, where Pack Bond is supposed to do nothing. Gating it on Pack Bond, and letting it
sit out whenever Pack Bond does, makes the card honest and makes Pack Bond's "sits out" true in one move.

**Why the zone boss asks about engines now.** It was left off because it would move every engine's boss offer. But the
lineage a hero chose stays with him after he drops the engine, so the boss kept offering cards that need an engine he
no longer holds. Every other door already asked; this one does too. Two boss cards that already sit out without their
engine had never been gated only because the gate had never been asked there, so they are gated with the rest.

**Why the draft asks again when the card is taken.** The cards are rolled after the elite and chosen later, and an
engine can be unslotted in between — the same gap the rune cache and the boss offer already close. The held card is
kept rather than thrown away, because putting the engine back is one press, and the draft screen shows no button for
it: a button that refuses when pressed is a screen lying about what it offers.

**Why the scope label went.** Every rune a hero can be offered is his own class's, so every one read "[Class]". A label
on everything distinguishes nothing.

## The twenty holes, and the pool floors folded (Batch HD) — 2026-09-21

**Why the stance pieces are the Stances holder's.** Guard Change and Lunge are the two cards a Swordmaster's stances
are built on: one swaps the guard and the other is sold on which guard it is thrown from. After the merge every
Warrior drew the Swordmaster's shelf, so every Warrior was offered both whether or not anything he held read a
stance. Neither is useless without the engine — the swap still lands its Break damage, the thrust still hits — which
is why the cast test GP used to build the card gate never gated them. The designer ruled that they belong with the
engine anyway, so they are rows of the same gate, marked as rulings so nobody mistakes them for what the cast test
found.

**Why the "weaker" rule is gone.** Class-wide cards were written weaker because they were a fallback: the card a hero
drew while his engine was not online, and a fallback at equal power is the default everybody takes. The merge put them
in one pool beside everything else and took the fallback away, so the reason is spent. They are still weaker as
authored, and whether to lift them is the rebalance the merge already recorded as owed.

**Why a floor per class, and why two halves.** A shelf is where a card was written, not what a hero is offered, so a
floor on a shelf could go red on a card moved between two shelves of one class — which changes nothing a player sees
— and stay green while what he is offered thinned. The class pool is what he draws, and what a hero holding no engine
can be offered is the half that thins, because every new gated card comes out of it. Asking both keeps the two apart.

**Why the floor sits at the reading.** A floor set well below today's depth only notices a pool that nearly empties.
Set at the reading, the batch that removes a card from either half has to change one table and say why, which is the
point of the check.

**Why the brief's numbers went to the runes.** They were HC's measured rune table, not the card pools; applied to the
cards they would have asserted almost nothing. What the designer wanted from them — the no-engine case watched per
class, and the Cleric's zero treated as owed rather than as correct — is exactly what a rune floor does, so that is
where they went.

**Why a hole is retired by asserting the fact that retired it.** A check with no subject left is tempting to delete, and
deleting it loses the reason it stopped mattering. Keeping it, and making it assert the thing that dissolved its subject,
means the day that thing stops being true the old question comes back on its own.

## The runes leave their specs (Batch HC) — 2026-09-21

**Why a rune is scoped to its class now.** A spec was the one thing a rune could still be tied to once the talent
layer merged, and the scope did its tying through the lineage — the engine a hero took at class selection. That
worked while every hero had a lineage. It stopped working the day a hero could take a spine or a rule engine instead:
he had no lineage, so every ordinary rune in the game was out of his reach, and three of the four heroes in the
designer's own run were that hero. The cards had the same problem and GP answered it by merging the pools and letting a
gate decide what a hero can use. This is the same answer one layer over: every rune reaches every hero of its class,
and the gates — the engine it reads, the card it names, the companion it needs — keep a rune away from the hero it
cannot pay.

**Why the gates and not the scope.** A scope says who a rune was written for; a gate says who can use it. Those were
the same people while a lineage and an engine could not be separated. Since GK they can: a Warrior can take the Berserker
at class selection and slot the Warden's plating second, and the Warden's runes were no use to him only because of a
label. Reading the engine is the honest version of the same question, and it is the one the game already asks
everywhere else.

**Why the retired runes moved too.** A retired rune is kept so it can be read. If the retired half kept a spec scope,
the file would carry two scope vocabularies and a reader would have to know which one is live — the same defect the
tags avoided when the retired rows followed the live ones.

**Why one rune became an engine row.** Layered Aegis names Divine Shield, and Divine Shield is only ever in a kit
because the Devout's engine brings it. Its requirement was an engine gate that only the offer's roll asked; the cache's
answer and the sitting-out tell ask the engine table instead. Making it a row asks the same question at all three.

**Why the six status runes are named rather than gated.** Long Fuse, Killing Cold, Deep Cold, Long Poison, Mirror Guard
and Slaughterhouse read something a card lays — a Burn, a Chill, a Poison, a bleedout, the Defensive guard — and no
class kit lays any of them. Before, the lineage that could be offered them usually brought the source with its engine;
now any hero of the class can be offered them before he has drafted one. Gating them is a design choice (they are also
the runes a player drafts around), so this batch names them and leaves the choice to the design pass.

**Why the pity meter counts attacks.** The designer's reason: it mirrors Heavy Plating, the model it was built from,
which answers the attacks that come at the Warden (an enemy's area attack reaches him once; its multi-hit climbs him
once a blow, which HC §0 records). Counting hits made an area attack climb the Sharpshooter's meter once per enemy,
which rewarded the one kind of play the lone marksman is not about. Per attack, and the reset on a crit still bounds
it, so it needs no cap.

**Why Pack Bond beside Lethal Aim says it sits out rather than being refused.** Holding both is a decision a player may
make, and refusing it would take a choice away. A dead engine that looks alive is a trap, so it says so in the same
words and the same places a rune that is not paying already does.

## Every Hunter has a pet, and the lone marksman sends his away (Batch HB) — 2026-09-21

**Why the companion moved into the class kit.** The three summons were the one exception to the rule that an engine
brings only what it cannot run without: Pack Bond needed a living companion, so it brought one. That made the
companion a Beastmaster's thing — and the companion is the most distinctly Hunter thing in the game. Putting it in the
kit makes it what every Hunter is, and it turns Pack Bond from the engine that makes a companion exist into the engine
that makes one matter: Loyalty, its conversion, the boons. A Hunter without Pack Bond still has a wolf at his side; a
Hunter with it has a bond that grows.

**Why one card and not three.** Three cards for one decision spent three names, three definitions and three rows of
text on what is really a single verb — call a companion — with a choice inside it. One card that asks which companion
at the cast keeps the choice exactly where it was (the in-battle picker already grouped the three) and gives the kit a
single slot to hold it. What made three summons a decision was the swap, and the swap did not change: the same three
swap options at the same price, each companion on its own cooldown, and the same rule about what comes across — the
bond survives a swap, the body does not.

**Why Tripwire gave up its slot.** Tripwire only pays when enemies come to the Hunter, and a companion is what brings
them. The pet does Tripwire's job better than Tripwire did, so the wire went back to the pool it came from, where a
Survivalist who wants to stand in the fray can still draft it.

**Why the companion now fights for everyone.** Until now the only way a Hunter without Pack Bond could have a companion
was an earned Call the Wilds, and that companion stood beside him and never struck with him, because the
strike-alongside sat inside Pack Bond's check. A pet that never attacks is not a pet. The strike is the companion's;
what Pack Bond adds is the Loyalty that makes the strike grow and the boon that makes the companion's presence change the
fight, and those stay Pack Bond's.

**Why only the Sharpshooter sends it away, and what he gets for it.** The lone marksman is the one Hunter whose identity
is being alone with his target. Dismissing the pet frees a slot, so he drafts one card deeper, which is its own reward;
the bigger crit multiplier makes each crit land like one precise shot; and the new meter is the part that changes how
he plays. Focus rewards staying on one target and punishes switching. The new meter counts every hit he lands without a
crit, whatever the target, and only a crit resets it — so when the fight forces him off his mark he loses his Focus
and keeps this. It is the first thing in the game that rewards him for doing what Focus punishes.

**Why the meter counts hits, and why it has no cap.** The combat rules already say what counts: effects that ride a
blow count per hit, and a blow that is missed or blocked does not count. Using that word rather than inventing one
keeps the meter predictable — an area attack is one landing per enemy struck, a multi-hit card one per hit, and his multi-press basic is one blow,
because the presses pay Focus and the blow resolves once. No cap was written because the reset is the cap: the
lower his chance, the longer the streak certainty needs, so the meter is worth most where a streak is least likely to
finish — and the hit that reaches it crits and starts the meter over (the report prices both ends).

**Why the gate had to learn a negative.** Every gate the merge built asks whether an engine is equipped. The
Sharpshooter's question is the opposite — is anything equipped that takes the companion away — and a table that holds
the one engine a card needs has nowhere to write the engine that kills it. So the companion cards got their own small
table and the same two doors ask it: the offer never shows a Sharpshooter a card that needs a pet, and one he already
carries sits out rather than sitting on his bar doing nothing.

## The last stage is a census before it is a repair, and a readme that says nothing that moves (Batch HA) — 2026-09-21

**Why the census stopped at the price.** The question was never how many gates are red — the battery is green bar the
two reds it carries on purpose. It was how many are green for the wrong reason, and that can only be counted by
reading what each assertion is for. The answer, forty-two gates and a hundred and thirty assertions, is more than a
third of the battery, and repairing them honestly means breaking each one on purpose to prove the repair bites. A
batch that tried to do all of that at once would either run for days or cut corners on the proving, and the proving is
the whole point. So the census is written to be transcribed: every assertion with its line, its reason and its fix,
and the repair split into two batches, holes first.

**Why the holes come first.** Most of the forty-two ask a stale question whose answer still happens to be right — a
floor on a spec's shelf when the hero now draws his whole class's pool. Those are debts. Twenty are worse: they cannot
fail at all, or they pass while the game does the opposite of what they say. A check that can never go red tells
everyone the thing is guarded when nothing is watching it, and that is more dangerous than no check.

**Why the readme holds nothing that changes.** Nothing in the project reads it, so nothing can ever tell anyone it is
wrong — which is how it came to describe a three-hero party, rest nodes and a changelog boundary three cuts old. A
file no instrument reads will always drift, so the only safe content is content that cannot: what the project is,
where things live, and which file to open first. Everything else is one pointer to the file that is rewritten every
batch.

**Why a ceiling needs an answer.** A limit on a file is only worth stating if crossing it has a remedy the rules
allow. The changelog's remedy is to move old entries into the archive; the rules file's is to split. The archive
itself has no remedy but deleting history, which the same rules forbid — so it gets no ceiling, only a reading. A
number nobody can act on is a warning nobody can obey.

## The ceiling moves again, and a word that sent six entries to the floor (Batch GY) — 2026-09-20

**Why the ceiling moved rather than the file.** `CLAUDE.md` had 3.37 KiB of headroom, which is less than half the
largest batch on record, so something had to give. Splitting it again was the alternative and the measurement says
not to: what is left in the file is card law, engine law and rune law, and rune law — the one subject that would come
away cleanly — is the subject batches write into MOST, ten of the thirty-eight commits since FF against combat law's
four. The test GR left behind is *split the subject a batch reads least*, so splitting rune law is that test run
backwards. Every other move is spent too: three audits have read this file for dead weight and retired nothing, and
two seams have already been taken. **When there is nothing to cut and nothing to move, the number is the only thing
left that can honestly change** — and because every audit finds nothing dead, the file's rules-only reading is simply
its reading, so the same arithmetic re-runs whenever it is needed. That is a cheap move, which is exactly why this
batch wrote down what it costs rather than only what it buys.

**Why the reasoning stays, though it is the biggest seam in the file.** Almost thirty per cent of `CLAUDE.md` is
reasoning recorded beside a rule so a later batch does not re-argue it — 97 KiB, larger than any subject seam anyone
has measured. It is the obvious thing to move and it must not be moved. A rule without its reason gets re-litigated;
that is already a rule in this file, learned the hard way. A batch only meets the reason by reading it, so putting it
behind a pointer leaves the rule standing with its *why* one file away, which is the same as not having written it.
And it is the half no citation count can see: nobody quotes the rule they are obeying, so the seam that looks
cheapest by reference count is the one that costs most.

**Why the design-notes drift was a rule and not a slip.** Six batches wrote their rationale to the bottom of a file
whose header says *newest first*, and it would be easy to call that carelessness. It was not. The working agreement
listed four steps, and step (2) said *newest first* while step (4) said *append* — read together, the contrast is an
instruction, and the merge table said *Append-only* for the changelog *at the top* and *Append-only* for this file
with no position at all. Two documents said append and one header said top. **When two batches in a row do the same
unexpected thing, the thing to fix is what told them to**, or the file drifts again next batch; moving the entries
without changing the words would have bought exactly one batch of order.

## A rune sitting out says so (Batch GX) — 2026-09-20

**Why a tell and not one of the other three things.** GV left four options on the table for a rune whose engine has
been unequipped: leave it alone, sit it out with a note the way a card does, unequip it automatically, or let it be
sold. The last two both take a decision away from the player. Unequipping it for him means a state he did not choose
and did not ask for, and it would silently free a slot he might have been keeping; letting it be sold is a new economy
for a problem that is only ever a missing sentence. Leaving it alone is what was already happening, and it is the one
reading a player cannot recover from on his own, because nothing tells him anything is wrong. **The note is the only
option that changes what he knows without changing what he has.**

**Why it is GT's sentence and not a new one.** GT solved this exact problem one layer down for a card that cannot be
cast without its engine, and it wrote one sentence for two screens on purpose. A rune sitting out is the same fact
about a different object, so a second phrasing would be a second thing to keep in step — and the project has watched
that go wrong often enough to have a rule about it. The opening clause is byte-identical; only the nouns move, because
a rune is worn where a card is carried and unequipping frees its slot where benching frees the card's.

**Why the map's rune slot carries a marker rather than the words.** The slot button is 92 pixels wide and the three
slots sit 96 pixels apart, so a face that grows overlaps its neighbour rather than clipping. Measured over all
thirty-five gated runes at the size the button draws, the widest name alone is 74 pixels and the widest name with a
marker is 82 — both fit; every wording tried runs 99 pixels or more and does not. So the face carries the marker and
the tooltip carries the sentence, and the sentence is the same one the other two screens show.

**Why the Peddler and the cache got nothing.** Both are offer surfaces, and GV's gate means neither can offer a gated
rune while its engine is out — a tell there would be words that never render. A cache already says which rune it is
waiting on, because GV built that. The gap was never the offer; it was the rune he had already paid for.

**Why the Shared Hide still costs a hundred gold.** GW wired it and it went from paying nothing at all to the largest
single damage swing a companion build can buy. The measurement invites a raise and the ruling is that it stands, to be
judged in play. The deepest of the three readings is +138%, and it needs four separate damage effects standing on the
companion at the same time — three party buffs and a stance-switch status —
that is a party built around the companion rather than something a hundred gold bought. The thin reading, one buff, is
+26.5%. And nobody has ever felt any of it: until GW the rune multiplied a companion's blow by exactly one, so there is
no player experience of it being too strong to weigh against.

## Batch GW — three runes, and a gate that wrote what it tested

**Why the Shared Hide never paid anybody.** The rune writes its flag onto the HUNTER, the way every rune writes onto
the hero who wears it, and the code that reads it reads the COMPANION. Nothing carried it across, so for every hunter
who ever spent a hundred gold on it the beast's blow was multiplied by exactly one. It is wired now, at the one place a
companion is built.

**Why the gate said it was working.** The check written for the rune set the flag on the BEAST by hand and then read
the multiplier back. That is the one path a real run never takes: the game never writes that field there. So the check
could not fail no matter how badly the rune was wired, and it read green for batches. A second gate drove the same rune
through the real door, found it paid nothing, and wrote that down as the expected state — two instruments looking at
one rune and disagreeing, with nothing comparing them.

**Why a cost with no payout is the one shape a player cannot reason about.** The Martyr refuses every ally's heal and
Thin Blood stops his own poison biting, and each buys something the engine pays out: a Mercy stack, a barb on every
strike. Unequip the engine and the price still lands while the payout does not — so a hero holding either was worse off
than a hero wearing no rune at all, and nothing on any screen said why. A price you can see and a benefit you cannot is
not a trade, it is a bug wearing a trade's clothes. No engine, no cost and no payout.

**Why the other runes needed nothing.** Every other costed rune's price is already written inside its engine's own
block, or is paid out of a meter only the engine installs — take Overburn out and there is no refund for Pyre Debt to
tax, take Glacial Hold out and the Glass Prison's cells were never prisons to shatter. Those prices are not gated; they
are simply not reachable. Only two were written where the engine could not see them.

**Why the sweep is a report.** Ninety-two places in the battery arrange a rune, an engine or a talent field by hand
rather than letting the game write it. Ninety of them set it on the same body the game would have, so they still ask a
real question about the code that READS it — what they cannot see is the field failing to arrive. Two set it somewhere
the game never writes it at all, and those two are the ones that hid a dead rune. Sorting out the rest is its own
batch: it is a change to ninety checks, and a batch that changes ninety checks while changing the game is a batch
nobody can read.

## Batch GV — the runes that read an engine

**Why the gate reads what he has EQUIPPED rather than what he owns.** A rune is offered by lineage, the lineage is the
engine taken at class selection, and nothing in the game sells or discards an engine rune — so every hero who can be
offered one of these runes owns its engine for the whole run, and a gate on ownership would withhold nothing at all.
Equipped is also what the fight reads: an unequipped engine pays nothing in a battle, so a rune that reads it pays
nothing either.

**Why a queued cache keeps a rune it cannot hand over yet.** A retired rune and a rune he already owns can never come
back, so the cache repairs them away and stores the repair. An unequipped engine is the player's own choice and he can
undo it with one press, so a cache that threw those runes away would turn a moment's experiment into a permanent loss.
It holds them instead, says which rune they wait on, and offers them again when it comes back.

**Why the half-working runes are not gated.** The card gate settled this shape already: a card that still does most of
its job is a legitimate offer. Killing Cold still bites a boss sitting on four Chilled, Glass Prison still freezes a
second body for a turn, and Blood Debt still sends the bill to the enemy. What they lose without the engine is the
deeper half, and losing the deeper half is what a build decision is.

**Why nothing was retuned.** Two runes are worth less than nothing to a hero whose engine is out — the Martyr's price
and Thin Blood's are read with no engine at all, while their payouts are not — and one, the Shared Hide, pays nobody
anything. Both are reported rather than repaired: changing what a rune pays is a magnitude, and magnitudes are the
designer's.

## The last three cards under the baseline, and the sweep for the shape (Batch GU) — 2026-09-19

**Why Arcane Explosion and Shadowrend keep their price.** Both were a lineage's basic attack until GS, and a basic is
free by construction. Each still costs exactly what the basic it replaced costs, and neither class kit holds a card
that does its job — the Mage kit has no area card, and the Cleric kit has no damage card by ruling — so there is no
kit card for either to undercut. Pricing one against a card of another job would be inventing its baseline. A former
basic is a change of job rather than a bad price, and the designer asked for that group reported, not ruled.

**Why Guard Change keeps its price.** It is under Crushing Blow and Pommel Strike on all three axes, but those are
strikes and it is the stance swap; its fields call it a damage card only because of its 15 Break damage, and its
tag is not theirs. The kit card nearest its price, Mocking Blow, costs the same and comes back as fast, and Guard
Change is quicker than it and nothing else. That quickness is what the card is for: it was priced a bargain on
purpose when it opened the Swordmaster's kit, and Battle Poise's free pivot respects its one-turn cooldown.

**Why Sweeping Strikes is the one that moved.** It does a kit card's job — a Warrior strike at Crushing Blow's cost and
initiative — and nothing pays for its missing cooldown: no second currency, no condition, no limit of its own, and a
Daze it could keep up for good at a net 10 Rage a cast. That is a genuine mispricing, and the method for one is GT's:
take the kit card's cost and cooldown and nothing else. Only the cooldown differed.

**Why the sweep is kept as a named table rather than asserted empty.** Without EB's equal-initiative control the
comparison finds cantrips beside nukes, and a rule that no card may be cheaper on any axis would forbid the cards
whose cheapness is their point. So each card below a kit card is a named row with its group, and a new one is sorted
by the batch that adds it — the same shape as the cards that sit out.

**Why the gate pairs by class now.** A lineage's shelf is where a card was written, not what a hero is offered: since
the pools merged he draws from his class's whole pool, and a zone-boss pick fills a slot under the same cap. Pairing a
shelf with its own lineage's cards left the class-wide cards and the boss picks out, and the one inversion the game
had was in a boss pool. The class basic stays out of the pairing: nothing can be cheaper than a free card, so a pair
against it could only swell the ratio the gate prints.

## The pouch never traps the player, three cards at the baseline, and a card that sits out (Batch GT) — 2026-09-19

**Why the pouch's Close is pinned rather than the text made shorter.** The rule text is the engine's own words, the
same the class-selection card shows, and shrinking or cutting it would hide what the rune does on the screen where
the player decides to drop it. The fault was the shape — a stack whose height was its text, with the only way out
at its foot — so the shape is what changed: the text lives in one scroller, and Close sits below it where no text
can reach. The panel was made wide enough that every combination a hero can hold, up to his class's six engine
runes, fits without scrolling; scrolling is only the fallback for a long pouch of ordinary runes.

**Why pairs, and then six.** A hero slots two engine runes but can hold all six of his class's — a rune he buys
past two is kept in the pouch — and the pouch lists every one with its rule. Measuring the one engine a hero opens
with would have missed every case that trapped the most players.

**Why the Peddler got the same fix.** Its offers were laid at a fixed pitch whatever their text, so a long rule ran
under the next hero's panel and took its Buy button with it. Same cause, same cure: the offers stack at their own
heights in one scroller that ends above Leave, and Leave stays where it was.

**Why the baseline is the price of the kit card each one undercut.** EB ruled that the protected core is the
baseline and a drafted card pays for the slot it takes. Fireball, Frostbolt and Aimed Shot were cheaper AND quicker
to come back than the kit card beside them, at the same initiative in the same role, which is the one shape EB
said a drafted card must never have. Taking that card's cost and cooldown is the baseline read off the game rather
than a number picked for it, and it moves nothing else — damage, Break damage, initiative, the status and the
Perfect stay what they were.

**Why Fireball's and Frostbolt's move is large.** They were basic attacks until GS, and a basic attack is free by
construction; GS put them in the draft as they stood. So the size of the move measures the change of job the merge
gave them, not a price that was wrong before it. Aimed Shot, which was always a costed card, moves by five Mana and
one turn of cooldown.

**Why a card sits out rather than leaving.** A drafted card is something the player spent an offer on, and an earned
card is never lost. A card the game will never let him cast without its engine is not useful in hand, but it is his:
so it steps out of the fight while the engine is gone and steps back the moment the engine is equipped again, with
nothing written anywhere but the engine's own slot.

**Why its slot stays counted.** A card that sits out is still carried. Freeing its slot would let the player fill
it, and then the engine's return would leave a kit over its cap with no good answer; keeping the slot means the
return is always clean, and benching the card is already the free, reversible way to take the slot back.

**Why the seventeen were found by asking the game.** A card's text and its fields say what it does, not whether the
game will let it be cast; the only reliable answer is the usability check itself, asked with no engine on a board
dressed to allow everything an engine does not give. Ten more cards are refused on a bare board but open with
another card or a board state — a drafted Guard Change, a heal landed, a low enemy, a companion from Call the Wilds
— and a card the player can open without the engine must always fight.

**Why Battle Poise and Shatterpoint are a separate case.** Both are cards, and both cast and do their main work with
no engine at all; only a second clause — a free Guard Change, a free Overpower — needs the hero to own another card.
That is a card that half-works, the shape GM left alone, not a card that cannot be cast; making the free cast work
without owning the card would change what the card gives, which is the designer's to decide.

## An engine brings only what it cannot run without (Batch GS) — 2026-09-18

**Why the rule narrowed.** GK sent every card an engine "needed" with it, and a hero who took a rune at class
selection also opened with his lineage's whole kit — the Pyromancer took Fireball in place of Magic Bolt,
Detonation, Wildfire and Flamewave. The designer found it in play: an engine that brings four cards IS choosing
a spec, and the merge exists to dissolve the spec. What a rune should bring is the least that lets it work; the
rest of the lineage's kit is ordinary cards, drafted from the class pool like any other.

**Why the test is "does it pay anything at all with the class basic and the class kit".** Every hero now opens
with his class's basic and three kit cards whatever he holds, so an engine's minimum depends on what those
already supply. Resonance builds on every damaging cast, and Magic Bolt is one; Mercy pays on every heal, and
Ministration is one; the stances pay from the first blow of a battle that opens Aggressive. Those engines bring
nothing. Burn, Chilled, a divine shield and a debuff of the Cleric's own are things no basic or kit card lays,
so those engines bring one card each — and a companion is the whole of Pack Bond, so its three summons travel.

**Why one card, and which one.** Where several cards would each serve, the one that travels is the one that
produces what the engine reads: Flamewave lays Burn on the whole field Overburn counts (the designer's pick);
Razor Ice puts three of Glacial Hold's four Chilled on one enemy in a cast; Divine Shield is what Conviction's
own rule says builds Faith; Hex of Ruin curses three enemies at once for Wrath of the Old Gods. The last three
are the batch's derivation and wait on a ruling. The Berserker's Bloodlust is the designer's ruling rather than
the test's answer: Blood Frenzy reads only health lost and Rage spent.

**Why the four basics went to the pool rather than away.** A card that stopped travelling and landed nowhere
would be a card deleted by accident. Fireball, Frostbolt, Arcane Explosion and Shadowrend were each a lineage's
basic attack; now every hero opens on his class's basic and those four are free attacks he can draft beside it.

**Why Bloodlust left the Warrior's kit, and why Pommel Strike took the place.** The kit is what every Warrior holds
whatever engine he takes, so a card in it has to be worth holding to all of them. Bloodlust heals by what it deals and
feeds the band Blood Frenzy pays on: it was a Berserker card wearing a class card's slot. As the Berserker's enabler it
goes where the engine goes and nowhere else. Pommel Strike was a Swordmaster card that reads no stance, pays any
Warrior in Break and control, and so needs no engine to be worth its place.

**Why a card that stopped travelling was cast both ways before it entered the pool.** A card that reads an
engine is offered only to its holder, and that table was derived by casting every draft card with and without
the engine. The 29 returning cards had never been in a draft pool, so they had never been through it: three of
them are refused without their engine (Death Ray, Hymn of Hope, Resurrection) and joined the table; the other
twenty-six work without one. Kill Command needs a companion, and an earned Call the Wilds brings one with no
engine, so it is offered to any Hunter — conditional on a card, the way Battle Poise is.

**Why an engine rune's text is read live, at one door.** Every rune's `desc` in the data was a placeholder, and
GK wrote the rule after it on every instance, so a buyer met "The Occultist's engine." first. Writing twenty-four
shop strings would be twenty-four second copies of a rule; reading the rule off the engine where a surface draws
it leaves one source, and a saved instance cannot go on showing the day it was built.

**Why the fit is reported, not repaired.** The brief asked whether the rule text fits and, if not, by how much.
The Peddler's rune rows and the rune pouch were sized before engine runes existed, and neither fitted the rule
text before this batch either — the placeholder made it longer. Resizing them is a layout decision with its own
trade-offs, so the measurement goes to the designer with its numbers.

## The subject seam (Batch GR) — 2026-09-18

**Why a split again, and not a prune.** The ceiling is a ceiling on the read, not on how many rules the
project may hold. Two audits read every uncited block of `CLAUDE.md` and found none dead, so cutting rules
would have been choosing which true rules to forget. Moving a subject out keeps every rule and shortens the
file a batch must read.

**Why by subject, and why this subject.** The first two splits moved the rules about how a batch checks
itself, and FF measured that nothing of that kind was left: three quarters of the file is rule about the
game. The only cut left moves some rules about the game out of the required read, so the question is which
subject a batch can best do without meeting there — the one it reads least. Counted by what batches wrote
into since FF, combat law is that subject. Card law is the largest, and almost every content batch writes a
card, which makes it the worst candidate rather than the best.

**Why half of combat law stayed.** A rule about a fight that is also about a card, a rune or an engine stays
where a batch working on that card, rune or engine will meet it. A batch writing a rune must still see that
only a rune may raise the Sharpshooter's cap; a batch writing a card must still see which cards run the
skill check. What moved binds nothing but the fight's own machinery.

**Why the old tiebreak had to be retired in writing.** It said every rule about the game is in the required
read, and that sentence is exactly what a later batch would cite to refuse or undo this split. Left standing
beside a split that contradicts it, the file would contradict itself — the fault CW's split produced — so it
is marked retired where it stands, in both rule files, with the reason.

**Why a new file rather than the instrument reference.** `docs/instrument-rules.md` says it holds no rule
about the game, and a batch opening it for an instrument rule should not wade through the battle engine. A
third rule file costs a place in every instrument that names the rule files, and paying that is the price of
a seam that is real.

## The engine cards say only what differs (Batch GQ) — 2026-09-18

**Why the kit moved rather than shrank.** Every card repeated the class basic and the three class-kit
abilities, because the kit is guaranteed whatever rune is taken. A thing true of all three choices is not
information about any one of them, and printing it three times makes the player do the diffing. It belongs
where it is true — once, below the cards — and the cards keep only what a choice changes.

**Why the kit's figures are a hero's holding no engine.** One listing has to pick one Attack, and the
repeated figures had been the misleading part: the Warden's card priced Strike at 75 Attack and the others
at 100, which was accurate and read as a difference between the runes when it was a difference between
stat blocks. The hero before he takes anything is the only basis that belongs to no card. Where a dealt rune
would move a figure the kit shows, a line says so — and the line is derived rather than listed, because
"this rune changes Attack" is not the same claim as "this rune changes a number on this screen": the
Occultist raises a Cleric's Attack and changes nothing shown, since his Shadowrend replaces the only kit
card that has a figure.

**Why a lineage rune's card names what it adds.** The brief took the kit to be the whole of what repeated,
and for the twelve runes with no lineage it was. The twelve that carry one each open with one to five
abilities no other card offers — the Pack Bond summons, the Pyromancer's Fireball in place of Magic Bolt —
and removing those with the kit would have removed exactly the difference the screen exists to show. The
designer ruled that the card names them, by name only. Named, every difference is on the screen once and
nothing repeats; written out in full, five abilities were most of why the Beastmaster's card scrolled 877
pixels. Where a rune's own basic takes the class basic's place, the card says so, because the kit below
shows the class basic that hero will not hold.

**Why the subtitle and the blurb went and the data did not.** A one-word role label adds nothing a player
can use at this choice, and "Warrior engine" on a Warrior's engine card says nothing at all. Neither
rendered anywhere else, so both are gone from the game's screens. The fields stay: the archetype sets a
lineage's Attack through its role, and a field that a stat reads is not a display string to delete with
its label.

**Why the card's window is fixed rather than fitted.** At 280 pixels no rune's text scrolls and the kit still
fits the screen, and every screen puts the kit and the buttons in the same place. A card fitted to its own
text would make three short rules look finished and three long ones look cramped, and would move the buttons
from deal to deal. The text is never shrunk to fit; a text that outgrows the window scrolls in it, and the
gate prints which.

## One pool a class, and the gate that keeps it playable (Batch GP) — 2026-09-17

**Why the shelves survived the merge.** The three lineage lists and the class-wide list are one pool
now, and the obvious edit was to author a fifth container holding all 149 names by class. It was not
taken. Those lists carry the authoring rules for their content — why a class-wide card is untied and
general, why the Swordmaster's pool gained four axes on three cards, which seven abilities came out
of the vault and why — and a new container would have orphaned all of it while adding a second thing
to curate, which is exactly the shape DY §3 spent a batch deleting. So the pool is a FUNCTION over
the lists that exist. What the merge cost them is their meaning, not their contents: they are
shelves, and a reader who takes one for a hero's draw is wrong and still passes. That is why the
gate asserts the draw reads `draft_pool` and nothing else.

**Why the class-wide cards lost their share and kept their weakness.** One card in four was
class-wide because a six-card shelf sat beside a twelve-card one and would otherwise never be seen.
One pool has nothing to ration, so the seam went. The cards did not: they were authored deliberately
weaker and unconditional, on the reasoning that at equal power an always-on card that feeds no
passive is a safe default that dilutes every build. **The merge removes the reason and keeps the
cards**, so six Warrior cards, six Hunter, five Mage and three Cleric are now simply the worst in
their pools. Retuning them is a design decision with a content bill, and this batch authored
nothing; it is recorded so the reader who finds them does not read deliberate weakness as a defect.

**Why a card that reads an engine is gated and a card that half-works is not.** A pool three times
deeper is three times as many chances to be offered something that does nothing. The line is drawn
where the card stops doing its job at all, not where it stops doing all of it: Boil Over without
Blood Frenzy still deals 22 damage and is a real pick; Threshold without Resonance says *"he holds
no Resonance to set"* and is a wasted offer. A stricter line would take working cards away from
heroes who could use them, which is the narrowness the merge exists to remove arriving through the
gate instead of through the pool.

**Why the population had to be driven and then read as well.** A field-level test misjudges 137
abilities because they resolve inside a special handler, so every one of the 149 was cast twice.
That found 28 of the 34. **It could not find the other six**, and the reason is worth keeping: a
card whose payout is a LATER blow or a LATER death lands its status and moves the board identically
on both arms. Unslaked changes one term inside `frenzy_bonus()` and every reader of that function's
value sits inside a Blood Frenzy block; Intercession stamps a promise that is paid in Mercy when a
hero would die. The drive is the instrument for most of the table and the read site is the
instrument for the rest, and a batch that trusted either alone would have shipped a table that was
wrong in one direction or the other.

**Why the control had to change.** The gate's test is that a card casts differently with the engine
and without, and its control is a card that must cast identically. The first control separated:
Chastise under Conviction deals more damage, because Faith raises every cast. That is the ENGINE
reading the card, which is the thing the whole section exists to tell apart from the card reading
the engine — so a control may not be a card the engine buffs in passing, and the controls are now
six cards no engine beside them can touch.

## The final fight is measured, and no rung softens the last boss (Batch GJ) — 2026-09-15

**Why the end boss takes no discount from the rung.** The first rung exists to teach, and it teaches by letting a
mistake cost less, not by never asking the question (EO). The end boss is the last question a run asks, and the rung's
discount reached it too: at half damage, heroes at 1 health beat it. A discount that reaches the final fight means the
run ends on a question asked at half volume, so the end boss meets the first rung at the second rung's strength and the
first rung keeps forgiving everywhere before it.

**Why a floor, not the rung taken off.** The ruling came with its own test — the second and third rungs must not move —
and taking the rung term off outright would have taken the third rung's x1.30 off its last boss: the hardest rung's
final fight 23% weaker, which nothing asked for. The floor, EO's own shape for health, removes exactly the discount and
nothing else. Which of the two the ruling meant is still the designer's to confirm; either is one line.

**Why it did not answer what the floor test found.** Heroes at 1 health still beat it on the first rung — 7 of 7
drives — because the fight is short: the Crown opens with a ward, is Broken within a couple of rounds, and a Broken
boss can be frozen out of its turn. The multiplier doubles each blow it lands, and it lands one or two. So the lever
for a last boss that can kill a party on the floor is the fight's shape — its opening, its health, what a Broken end
boss is open to — and that is content rather than a scale. It is recorded, not tuned: the end boss is a placeholder by
decision.

**Why the simulator prints both completions.** A completion figure that quietly changed meaning is the exact fault DJ's
rule is about: the old figures stop at the third zone boss and the new ones at the end boss, and one number cannot be
both. Printing both off the same runs keeps every old figure readable and makes the gap between them — the end boss's
fight — a measurement rather than an argument. It measured a gap of zero: no untalented run that reached the end boss lost to it, at any rung.

**Why the check turns the enemy's attacks off.** What the check is for is the road and the end: that every board draws
its buttons, that the end boss can be pressed, and what its death and its victory write. Whether the bot can win a run
is a balance fact that moves with every number the designer touches, and a check that went red on it would go red on
ordinary design work. The switch is the battle fixture's own, and the defeat the check reads is built down the path a
quit after the last fall already takes.

**Why MINI-BOSS.** One word was naming four things — the mini-boss's node, the Withered Warden, the Warden spec and the
second rung — two of them on the same screen. MINI-BOSS says what the node is, in the voice END BOSS was confirmed in,
and nothing else in the game is called it.


## The end boss has a button, and a zone boss is its zone's own (Batch GI) — 2026-09-14

**Why the map widened rather than the end boss moving.** Three shapes were on the table: draw the final board's
seventeenth column like any other, keep sixteen and carry the heroes from the third zone boss straight into the end
boss, or put the end boss in the sixteenth column in place of the third zone boss. The board already had seventeen
columns — the end boss was appended there when it was added, and the save, the resume, the run's 49 and the rewards
all agreed — so the first is the only one that changes nothing but the drawing. The second loses the map step in
between, and that step is where the third zone boss's ability pick and its new slot are spent: they would arrive
after the fight they were for. The third is not a layout question at all. It removes an encounter, and with it the
third zone boss's point, relic, pick and slot, which is a decision about what the last encounter is — the designer's.

**Why the zone's name decides the boss, and not the creature.** Each zone names one boss, and everything a player
reads agrees: the readout, the profile's tally of bosses killed, the zone itself. The mismatch came from the escort's
`boss` role being filled from every boss-tagged enemy the zone's roster allows, and the end boss is tagged into all
three rosters. Relabelling the node to follow the creature would have made the words honest and left the end boss —
the one fight built to be learned and met once — turning up as an ordinary zone's boss. So the role is filled with the
zone's own boss, and the roster tags are left as they are: whether the end boss belongs in them is content.

**Why the label reuses END BOSS.** It is what the glossary, the framing card and the run summary already call this
node, and a new word would be a second name for one thing on the one screen where the player meets it. The tooltip
copies the zone boss's two sentences — what it is, then what to expect — and where the zone boss's says the player will
not know which boss waits, the end boss's says the opposite, because it is always the same one.

**Why the readout names what waits.** Past the third zone boss, "the Withered Warden waits" named a boss the heroes had
just killed. The readout names the next fight's boss now, so the words and the fight agree at the moment the player
chooses it.

**Why the two quit consequences are accepted.** Closing either needs the whole fight saved, which GG priced as a
project of several batches, and a quit already costs health, Mana, items and a death, which is the part that mattered.

## A quit fight restarts, but the heroes' losses do not (Batch GH) — 2026-09-14

**Why the losses are saved as they land.** Nothing in the game hooks a closed window, so what comes back after a quit
is whatever the save held when the game went away. GG's recommendation wrote the heroes' state between turns, where
nothing is paused. That would have left a turn's worth of losses refundable — an enemy's killing blow taken back by
quitting before its animation finished — which is the exact thing the ruling closes. Writing a handful of fields is
safe at any moment; only capturing the fight is not. So every place the game already books a loss writes the save
too: the one damage door every hit and tick passes, the direct costs, the line every cast pays at, the pouch and a
companion called in. Between turns the save takes whatever else moved.

**Why a gain waits for the next door.** A heal that lands, followed by a quit before anything else happens, loses the
heal. Writing every gain as well would be possible, but the ruling asks that a quit can only cost, and this way it can.

**Why Rage resets although the ruling listed it.** The ruling's own test for everything it did not name was whether a
thing outlives a fight today, and its reason for resetting the meters was that carrying them rewards the quit. Mana
outlives a fight and is spent down; Rage does not outlive a fight and is built up. Carried, a Warrior who quit at 90
Rage would open the restart at 90, where every other fight opens him at nothing. That is the reward the reason forbids,
so it was built by the reason and asked about.

**Why the fallen are laid down after the opening.** The restart replays the fight's opening, and the opening reads the
heroes as they were when it first ran — auras, hooks and the bargain's terms all stamp before anyone falls. Laying the
fallen down last means no stamp sees a hero dead that it saw alive the first time, and nothing of a death fires twice:
the death happened in the fight the heroes walked away from.

**Why a standing companion returns without its arrival.** It is the same body the summon built, so it comes through the
same door. But its arrival — a taunt, a Bleed across the warband, a dive — happened in the abandoned fight, and played
again against a fresh warband it would be a gift for quitting.

**Why a quit after the last fall is decided when the fight opens, not by clearing the save at the fall.** Clearing the
file at the last death would also end the run, but it would skip the defeat screen and the profile's count of wipes.
Writing the fall and letting the resumed battle decide it sends the run down the one path a wipe already takes.

**Why no version.** Everything written is a field the save already carries, plus one key on a hero's record, which is
how several per-hero records already travel. An older build reading it restarts a fallen hero at 1 health, which is the
softer restart it gives today.

## A mid-fight save is a project, and two glossary entries retire (Batch GG) — 2026-09-14

**Why the resume stopped at a report.** The brief said to cost it before building it and stop if it was large.

- **A fight can only be picked up between two turns.** Everywhere else it is paused in the middle of code that cannot
  be saved.
- **Picking it up there still means rebuilding every unit without re-running the opening of the battle.**
- **A fight changes far more on each unit than the brief's list.**
- **The dice cannot be put back.**

Any of those alone is a batch, and together they are several. Building a quarter of it would have left a resume that
works in a fixture and fails the first time a new card adds a field nobody listed.

**Why the middle is the one recommended.** The restart's fault is not that it restarts; it is that a quit costs
nothing. Carrying the heroes' losses through a quit keeps the restart — the one thing the save can honestly reproduce —
and removes the reason to quit, because the warband's losses reset and the heroes' do not. It writes only at the one
point where nothing is paused, and only fields the save already holds.

**Why a glossary entry is retired rather than annotated.** The designer's reason: a player reads the glossary to learn
what the game does, so an entry that says *this exists but nothing produces it* teaches something about the code and
nothing about the game. Rune retirement already had the right shape. The entry stops being shown and keeps everything
else, so the day something applies Decay again, bringing it back is one deleted line.

**Why the link goes with the entry.** Resists & Vulnerabilities pointed at Elemental Weakness. A link to a page the
list no longer carries would have shown the retired entry anyway, one click in. So the panel asks one question — is
this retired — in both places it reaches an entry.

**Why the entries stay in the file.** The suite that counts the glossary counts it as a list of decisions, and its own
comment says each entry is one. Retiring an entry is a decision about showing it, not about whether it was ever
written.

**Why the design document says "nothing applies it" rather than dropping the row.** Its status table already keeps
several statuses nothing applies, each saying so. Decay was the one row still describing itself as live, and the fix
was to make it read like its neighbours rather than to decide, in passing, a question about that table the ruling did
not ask.

## A quit puts the heroes back where they were standing (Batch GF) — 2026-09-14

**The fix is the save, not the step.** The map marks a node visited and moves the party onto it the moment it is
pressed, and the save written there already has the step in it. The other shape was to hold the step back — save the
position before the node and move only on a win. It was not taken, because the step is the commitment: the route is
chosen at the click, the fight's own scaling reads the position, and a step held back would let a quit take a
different road. What the save lacked was a record that the step was unfinished. With it the position stays where the
player put it and the resume knows something is still standing there.

**A quit inside a fight restarts it rather than resuming it.** The battle's own state — the timeline, every status and
meter, the turn in progress — has never been saved, and saving it would be a far larger change than this defect. A
restart from the step is what the save can honestly reproduce: the same warband, the same terms, the heroes' health as
they stepped on. It does let a player abandon a fight that is going badly and start it again. That is strictly less
than before, when the quit skipped the fight outright and kept the heroes' health, and it is the answer most
roguelikes give; whether a quit should cost more is the designer's.

**The win is marked in `claim_reward` because the inverse was the danger.** An encounter that survives a quit could
survive a win and be fought, and paid, twice. Every victory in a run calls `claim_reward` before its first save — it
is already where the bargain stops applying — so the mark reaches the disk ahead of any save that carries the victory's
rewards. Erasing the encounter would have been simpler and wrong: the completion summary still reads it.

**The bargain is frozen on the encounter because the screen used to roll it on every open.** Nobody could see that
while a quit on the offer threw the fight away; once the resume brings the player back to the offer, a roll on every
open turns a quit into a reroll of the terms — the elite cache's fault from FD, one screen along. `roll_offer` stays a
pure roll, because the balance suites sample it hundreds of times and a remembered roll would read as one sample.

**The Peddler and the forge are not re-entered.** Both roll their stock inside their own screens, so re-entering one on
resume would make a quit a reroll of the shop. Freezing their stock is a change to two screens, which is the shape the
brief ruled out, so a quit there still loses the visit, and it is queued.

**A zone boss beaten on its card descends on resume, from an old save too.** The card's button is the only way off
that board, so a quit on the card left the heroes on a map with nothing to press. The resume does what the button would
have done. A save written by an older build cannot say whether the boss fell there; descending is the safe answer,
because fighting again a boss that did fall would bank its talent points and its relic twice.

**Two of the texts lost a figure rather than gaining a correct one.** The zone boss's and the mini-boss's award lines
said *"one of three"*, and both awards can offer fewer. Each line names every hero paid at once, each with an offer of
its own size, so no single number is right for the line; the count is on the hero's card, where the choice is made.

## Long Draw's miss costs Focus, and no permanent layer is spec-specific (Batch GE) — 2026-09-13

**The drain is sixteen because a missed press was never earned.** Taking back eight would charge the player for a
press the chain had already not paid him for; taking back the whole sequence would make the rune unplayable at depth,
where the chain is longest and he has the most to lose. Twice the per-press figure is the smallest number that is a
cost: the press he missed and one he had banked. It is written as that relation rather than as sixteen, so the day the
per-press figure moves, the cost moves with it.

**It lives where partial credit is decided, and it is one net figure.** What a broken chain is worth is one question.
A second site that took Focus away after the payout would be a second answer to it, and it would let the chain's gain
reach the conversion signature and the deepest-Focus ledger on the way up before the drain took it back down. One
call carrying the net means the meter moves once, by what the chain was worth.

**A miss is recorded where it happens, not inferred.** A cancelled cast also leaves the chain short of full, and a
player who withdrew a cast has not missed a press. So the bar and the bot write the miss at the moment it happens, and
the payout reads that rather than "not full".

**It did not make the rune a trade on the model the project uses for the bar, and that is reported rather than
tuned.** At the live sweep the bar lands a chain almost every time, so a cost charged per miss is charged rarely: at
150 Focus a five-press chain breaks about one time in twenty-five, and the added press pays on the other twenty-four.
The sim bot misses about one press in seven and prices the same rune as a loss. The two models disagree about the rune
because they disagree about the player, and which one the rune should answer to is a design question rather than a
number to move.

**No permanent layer can know the spec, and that is what FX was for.** A relic is chosen before a spec exists and
reaches every hero. The talent tree is one tree every class buys, and a node that paid one spec would pay the rest of
its class nothing, which FX made the rule rather than the exception. So the rule that sent spec-specific effects to
the talents had been pointing, since FX, at a layer that could no longer hold them. The only layer that still can is
the rune: one hero buys it for one run, and it is scoped to a spec or a class. Saying so in the rule closes the
question rather than leaving the next author to rediscover it from the tree.

## Six rules whose facts moved, and a ruling recorded before it is built says so (Batch GC) — 2026-09-13

**The four retirements are marked, not corrected, because a rule corrected to describe a dead feature is still a rule
about a dead feature.** BH's fifteen-point test read a lane's headline, and there are no lanes; the honest edit was to
take the rule out and say where it went. Two blocks already disagreed about it: BM §2's said it had retired with the
lanes, and BH §2's, further down the same file, went on stating it as a rule. A reader who meets the second block first
has no reason to go looking for the first. BA's contagion reservation keeps its point, that a disease spec is planned
and its idea is not to be spent early, and loses only the clause that reserved a tree nobody has. CN's relic was the
purest case: named as an opt-in exception to the difficulty rule, and never written. A conditional ("if such a relic is
ever authored") would have kept a sentence about something that does not exist, and the next sweep would have had to
find it again.

**The skill-check cap is amended rather than dropped, and the reason it keeps is not quite the reason it was given.**
CS capped the Sharpshooter's chain at four because Focus has no ceiling, and a chain that followed it would tighten past
what a player without the reflexes can hold. That argument had two halves and EY's slower bar split them. At four
presses the chain now lands almost every time on the project's own timing model, so "four is hard enough" is no longer
true and no longer needed. Past four it is still true, because each press is narrower than the last and nothing widens
them, so a chain long enough to follow Focus collapses however slow the bar is. What the cap protects is the bound, not
the number. That is also why a rune may raise it and a batch may not: a rune is a choice the player buys, by a fixed
amount, and a batch raising the constant changes the most-used action of every Sharpshooter at once.

**Working the arithmetic for the amendment turned up something about the rune itself.** Long Draw's card says the press
it adds buys no widening, so the chain is harder to hold. That is true at the top stage only. Below 150 Focus the added
press takes the widening the table gives a longer chain, a table solved to make a longer chain exactly as easy to hold,
so at three stages of four the rune costs nothing at all. Whether the card's words or the rune's shape should change is
the designer's, and it is surfaced rather than decided.

**`RULED, NOT BUILT` is a category and not a correction to one line, because the fault is in how rulings are written
down, not in any one ruling.** FT recorded that Focus "is the Hunter's". That was the ruling, correctly transcribed, in
the tense the rule file uses for everything it says. The file has one tense because it describes what the game is, and a
decision taken ahead of its build is not yet part of the game; the marker is what lets the file say both kinds of thing
without the reader having to know which is which. The census before the marking found ten claims of that shape among
881, all in the merge's two unbuilt halves (whose core is attached, and whether the engines have moved), and none in the
design document or the source. That is what should be true of documents that describe the game rather than the plan for
it. It also found the opposite fault nearly fourteen times as often: text still describing what the merge had already
changed. That half is a different category and is queued rather than fixed, because the brief that ruled this one did
not rule those rules.

**Deflection stands because the sweep picked it before anyone did.** The designer's own label contains the glossary's
word for the mechanic and shares a word with four other names a player can meet; the precedent's name collides with
nothing and is already the word the combat log prints. Recording the sweep beside the ruling is what stops a later
session reading "a noun among phrases" as an inconsistency to tidy.

## Deflection takes the cell, and three files are swept for what they state (Batch GB) — 2026-09-12

**I proposed the precedent's name over the brief's label because the name sweep said to.** The brief's label is the
recon's, *Parry ranged blows*. Swept against every ability, node, status, rune, tag, relic, item, enemy and
glossary term, with a near-miss treated as a hit as the brief asked, it contains the glossary's own *Parry* and shares
a word with two abilities (Mocking Blow, Crushing Blow), the node Parry More and the status Parry Up. *Parry Ranged
Attacks* loses the two abilities and gains the node More Attack. *Deflection* collides with nothing. It is also the node's own precedent, the name of the field it writes, and the word the read
site's log line already prints when a ranged blow is turned. The other twenty-six names are phrases and this one is a
noun, which is the cost. Both alternatives are in the report, and the name is the designer's to confirm.

**The text had one job, and it is the one the old node failed.** *This hero's Parry works against ranged attacks
too.* The read site asks one question of one unit, the defender, so the sentence is true for every hero who holds it
however many others do. Enemies Look Past You read the same way on the card and paid by moving the blow to somebody
else. I dropped the precedent's *"arrows and spells alike"*: a spell that strikes an area is still not parried, and
flavour a player could take as a rule is cut under the text standard.

**The magnitude is the precedent's because the read site leaves nothing else to choose.** `deflection > 0` is a
switch, and the deleted Swordmaster node wrote 1. Before inheriting it I checked the one thing that disqualified
Overpressure: whether the value could ever reach the site. It could. The spawn copies every config key onto the unit,
the site reads the holder's own field, and eight enemy kinds attack from range. The precedent was also never FX's to
take, because FP's survivor list for the Swordmaster leaves it out, and FX drew its precedents from that list.

**A new id rather than the old one, because an id is a name code keys on.** Keeping `tn_look_past` would have carried
any owned cell straight across, and it would have left a parry node wearing a targeting id, the kind of trap `CLAUDE.md`
keeps a section for. A cell whose id leaves the tree already refunds itself: `cells_spent` skips it and
`worn_learned` drops it. The designer's file is still v2 on disk and owns no cell of the one tree, so nothing was
carried or lost.

**The glossary was the one surface the swap made false.** Its Parry entry said ranged attacks cannot be parried,
which stopped being true for a holder the moment the node existed. `master.html` said the same, and its two card
rows that stacked Camouflage with the retired node describe a node that no longer exists. The field and its read site
stay: `_evade_chance` still combines the two, and the next thing to write `ghillie` pays through it.

**The suites were repaired to the question each was asking, and one question had lost its subject.** `test_batch_ba`
asked whether the node that owes Ghillie Suit's 65 pays it. No node owes it now, which is exactly the case FX deleted
twenty-one of its siblings under, so those two checks went the same way with their count at the site.
`test_batch_br`'s comparison is kept on the read site. It first asserts that a Survivalist wearing all twenty-seven
nodes carries no Ghillie field, then sets the field to measure the stacking. `check_fx` drives the new node on all
four classes as the defender, with a melee blow proving the forced parry was on the table and the log line counted
as the payout happens.

**Three files, swept the way GA swept the fourth, and the census came first for the same reason.** A correction made
while the claims are still being read shapes what is found next, so every present-tense claim was tabled against
HEAD's snapshot before a word moved. The rules were GA's and were not re-argued: what is gone is deleted, what moved is
renamed, and a stale figure is deleted rather than replaced, because a replacement is the next stale figure. A deleted
node cited as the reason a rule exists stays, because FX's block tells the reader to take it that way. Where a fix
would have rewritten a rule rather than a fact inside one, it went to the designer instead.

## The list ran out before the ruling did, and a rule file stops describing what is gone (Batch GA) — 2026-09-11

**I stopped at the list because the brief said to, and because both ways of not stopping were worse.** The ruling was
to replace Enemies Look Past You. The brief gave five alternates and a test: take one that pays every class, or say so
and stop. **Three of the five were already in the tree**, because FX took them as alternates for its own four.
Taking one again meant one of two things:
- a second node on a field the tree already writes, which is the re-skin `CLAUDE.md`'s one-tree rule forbids;
- a new effect under an old name, which is authoring.

The other two pay the party once, which the brief named as the same defect in a different shape. A node from outside
the list would have been my choice of content, and content is the designer's. So the node stays, still false when
other heroes hold it, until the designer names its replacement. The report gives the recon's rows to choose from and
does not rank them.

**The crit ruling is recorded here because the recon is where it would otherwise be misread.** FW's counting rule is
*one trigger paying in two currencies is one thing*, and it is a rule for counting what a page can say. FY applied it
to the tree and found three nodes on one idea. It was right to report that, because nobody had asked the question.
The designer's answer is that the rule counts the recon's things and does not limit the tree. **The limit on the tree
is the field rule**: no two nodes write one field, and `check_fx` §1 asserts it. A player meets the three as three
purchases.

**The brief named two different nodes as the other two of the three.** More Crit Chance and Armor Penetration are
SR-CRIT's other rows and count as separate things. They sit at tiers 1 and 2, beside A Crit Pays at 3, which is where
"three different depths" comes from. FY's three sit at tiers 2, 3 and 3. I recorded the ruling against FY's three,
because that is the question it answers, and I kept the brief's reason as it was given.

**In the instrument rules I deleted what was gone and corrected what had moved, and the file's own rules decided which
was which.** The brief carried DR's rule: where the thing a claim describes is gone, delete the claim. The same file's
EB §2 rule says a claim about something that only moved is corrected, because deleting it throws away something true.
- The archive did not stop existing when FH brought it into the repo.
- The redirect did not stop existing when FI moved it from `_ready()` to `_init()`.

So those, and two more like them, are corrections. The five figures went because the file's DJ §3 rule says a live
number in prose is a copy that rots. I wrote the list down before touching the file, because the brief asked for that
and because every sweep of this kind so far has come back short.

**The relic redirect is deferred with its measurement beside it, so the day it matters is not a surprise.** Nothing
writes the player's relic file today, only because every relic is unlocked. The first locked relic changes that, and
every battery then becomes up to fourteen random unlocks in that file. It could come from a reset, a fresh profile, or
a relic the merge adds. The ruling puts the fix after the game can be played. The queue item is where the next person
will look before locking a relic, so that is where the number lives.

## TODAY was a costing for four trees, the floor sits on the rune, and a retirement says why now (Batch FY) — 2026-09-11

**The costing FX drew its twenty-seven from was right about what it measured and wrong about the
question FX asked of it.** FW's TODAY says a field exists and a system reads it. It never said
*every hero*, and it did not need to: FW was pricing four class trees, where a Mana-only idea simply
goes in a Mana class's tree. The designer then ruled one tree that every class buys, and under that
shape a TODAY is only as good as its reach. So I did not treat §1 as "four bad nodes". I treated it
as a missing column, and I wrote the column into the recon itself, because the recon is what the
next author will open. I did not write a rule. The brief said to report and rule on nothing, and
whether a party-wide node or a relative one belongs in a tree every class buys is a design question.

**Only two of the four failures were the class shape, and both were already written in FW's own
cost cells.** The other two were never the item FW costed: one had been marked SMALL, and the other
was FW's item with its trigger reversed. The finding I most want kept is about that reversed item.
Its TODAY twin, "Elusive when you afflict", pays only the Survivalist. Every path into its read site
is his own, and the recon says nothing about that. Had the brief transcribed it correctly, the node
would still have failed. The costing's blind spot is real; it just was not where the brief placed it.

**The floor went to 8 because the ruled method gives 8.** FO set the floor at the deepest the live
tree could reach. Today nothing lowers the base step, and the rune takes two off it, so the deepest
reachable is 8. The brief also had a second clause: if nothing lowers the threshold, the floor is
only an arithmetic guard and goes to the designer. I read that clause as the case where nothing at
all reaches below the base step, and the rune still does. I recorded that reading so it can be
overruled in one line. **The consequence is the part I wanted written down.** A floor sitting exactly
on the rune's own result meets the next thing that lowers the base at once. Below 8 it raises the
step, so the rune would make detonation later, which is the fault EZ's `mini` existed to stop.
Nothing does that today, and `check_fo` goes red the day anything could.

**A retirement string is a reason, so it has to be the reason that still holds.** FO's string was
true when written and became a pointer to a collision that FX deleted. I kept the old reason in the
string, marked void, rather than erasing it. FN's zero measurement is the kind of history a future
author needs. But the sentence that leads is the current reason: the Shared Mark holds the place.

## One tree, and the two decisions that came with it without being asked for (Batch FX) — 2026-09-11

The shape is the designer's, and FW's arithmetic is its reason: under the line nothing left is
class-specific, so four trees of 81 would have been one list of about fifty ideas dealt four times.
**What the batch owned was everything under the shape**, and two of those decisions were never in
the brief as decisions at all.

**The first is that buying became wearing.** BM's equip step existed to price one real choice: one
node of three per row, so owning all three cells of a row made the row an argument. The one tree
has no rows and the designer ruled no node exclusive, so an equip step would be a click that can
only say yes. I did not simplify the loadout away because it was convenient; there was nothing left
for it to choose between. I wrote that into `CLAUDE.md` as the reason, because the thing most
likely to happen next is somebody re-adding an equip step as a "restoration" of BM, and without a
constraint to choose against it restores nothing.

**The second is that four of the brief's twenty-seven had to be swapped out, and the reason is the
tree's population rather than any one node.** A class tree is bought by four classes, so a field
read for one currency pays three quarters of the game nothing. *Regenerate more resource* pays no
Warrior (Rage has no regeneration field) and no Mage (Evocation assigns over the field at the
spawn, so the node is overwritten before turn one). *A Perfect pays* paid Mana, and only Mana.
*Debuffs expire sooner* and *Elusive while afflicted* each have one field nearby, and each of those
fields does something else: one moves buffs as well, the other pays when the hero afflicts. **A node
that attaches and pays 1.0000 is this project's most common shipped defect**, and the brief said to
build no hooks, so each place took an alternate from the brief's own list. The node that pays in
the resource pool shows the other way through: it writes both the Rage field and the Mana field,
and each hero is paid in the one he holds.

**I took the precedents' numbers wherever a surviving node already said the thing** (18 of 27), and
took four more from live nodes that FW's re-sort had not counted among the 43, calling those
references rather than salvage. A precedent's number has been played against; a proposed one has
not. **The five with no precedent carry a number and the thing it was priced against**, and each is
the designer's to re-rule. I did not want a reader to mistake one for a tuned value.

**The spend minimum is a candidate, and 3 was derived rather than chosen.** It is the three nodes a
hero used to wear in a tier (one per row, three rows to a tier), and it is exactly what one
completed run banks. At 1 the gate is decoration. At 9 a class must buy tier 1 out before tier 2
opens, and its first tier-3 node needs thirty points, about ten runs. **And none of it binds on the
designer's own save**, which is the observation I would most want in front of me in their place:
after the max fold the four purses are 65 to 68 against a 54-point tree, so every class can buy
everything on the day the build lands. That is what taking the max of four debug grants of 60
does. It is not a defect, but it means the playtest save cannot feel the gate the batch just built.

**The thing I would keep from this batch is about the freeze, not the tree.** Two scene gates had
re-saved the player's profile on every battery for many batches, with bytes identical to what was
already there, so every md5 freeze read unchanged and every one was right to. The day the profile
learned to fold on load, the same idempotent write replaced the designer's twelve purses with four
in the reconnaissance run. The backup was taken and verified first, so nothing was lost, and both
gates now write a scratch file. **But a hash proves the bytes did not change. It cannot prove that
nothing wrote them**, and a write that has been invisible for a long time becomes destructive the
moment the format under it changes, which is exactly the batch that most needs the file left alone.

## Two things that read like nothing, and one of them was a gate being cut in half (Batch FS) — 2026-09-09

The brief called §1 a battery defect and said it was worse on a branch. Both halves are right, and
the second one is the reason it was worth a batch rather than a note.

**The fault is that `--quit-after` counts FRAMES.** FR used it as a hang guard on a pre-check,
picked 900, and three gates printed no summary line. That reading nearly went into a report as
*"these three report no readable count"* — which is a true and unremarkable property of seven
targets in this battery. They were being cut in half. **What makes it a defect rather than a
mistake is that nothing anywhere could have told the two apart**: both exit 0, both leave a short
log of ordinary progress output, and the battery printed `checks=?` for each. I measured the exit
code rather than assuming it, because that assumption is exactly the kind this project has been
burned by.

**The branch is what turns an annoyance into a real hazard.** For roughly eight of the merge's
fourteen batches, 52 targets carrying 71.6% of the project's asserted checks are red. In that tree
a silent gate reads as one more thing the merge broke. It is the one condition under which nobody
would go looking, and it is the condition this fault was waiting for.

**The fix I did not take was a new mechanism.** The obvious move is to make every target print a
completion line, which is 105 files. The obvious second move is to detect truncation from the
outside, which cannot be done — I checked. What the project already had was `baselines.json`'s
`expect` field: a per-row string that only a complete run prints, asserted by `check_de`, written
at DE and set on exactly one row out of the seven that needed it. **The mechanism was five years
of good judgement away from being enough and one field short of being applied.** So the change is
that field on the other six rows, one printed line each in the two gates that ended with no
terminal output at all, and — the part that makes it stick — an arm in `check_de` refusing a
`checks: null` row that carries no marker. A future no-count target cannot join the table silently
now, which is the difference between a fix and a repair.

**A count is its own marker, and that is why this is small.** Every counting target prints its
tally in its final summary, so a count present already proves the target reached its end. The rule
therefore binds only the seven targets an absent verdict says nothing about. Writing it any wider
would have been ceremony.

**And the control found a defect I had just written.** Folding the two scene runs into `run_one` —
so that `check_ct_map`, the only target in the battery under a frame budget, would get a watchdog
and a completion test — I wrote `target=(${SCENE[$name]:---script $name.gd})`. zsh does not
word-split an unquoted expansion, so the default arrived as one token, Godot never saw a `--script`
flag, and the target sat until the watchdog killed it. **That is the same fault as the flags STRING
at the top of that very file, which cost a battery and has a comment nine lines long explaining
it.** Reading the diff did not find it. The two-armed control did, in the arm that exists only to
show the fix does not fire when it should not. I have come to think that arm is the whole control:
the first arm proves a message can be printed, and the second proves the machine still works.

## The pairing check, and what a document can be wrong about (Batch FS) — 2026-09-09

FR's answer to *"can this be an instrument?"* was mostly no, and the reasoning is the interesting
part: 1,265 mechanical comparisons of every number `master.html` states against the constant it
names returned three raw flags and **zero** true defects, and would have caught **none** of the
fourteen defects that batch found by reading. The part of the document that names a constant is
already right. That is a strong argument against a large gate, and the recommendation that came
with it was for a small one that looks nothing like it.

**The largest defect FR found needed no code at all.** Eight of the twelve §7 talent headings sat
above the wrong tree's table — the Holy heading over the Pyromancer's tree, the Devout's over the
Cryomancer's — while every one of the 324 cells was correct, name for name and figure for figure.
A document can be right line by line and still tell a reader something false. **No check that
compares a value against a constant can see that. A check that compares two parts of the same
document can, and it is about forty lines.**

It found one on its first run: the Arcanist heading naming CONTROL over a table listing Entropy.
The lane was renamed at Batch AT and `talents.gd`'s own comment records the reason — *"Control" is
the Cryomancer's identity word* — so the heading has been three specs' worth of batches out of
date, and it survived a batch that read every number in the document. It is the same shape as FR's
Sharpshooter TEMPO/Pace finding, one spec along, which is the argument for the instrument in
miniature: **a person reading carefully found eleven of twelve, and a comparison finds twelve of
twelve every battery from now on.**

**The first draft of the gate was wrong in the way this whole shape is dangerous.** It read nine
headings of twelve, zipped them against twelve tables, and printed four confident mismatches — all
four false, and all four naming real specs with real lanes. Three headings wrap across a line break
in the source and a line-anchored match dropped them; the comparison then slid three places out of
step. **It did not look like a broken instrument. It looked like a finding.** Everything is matched
on a whitespace-flattened copy now and the population is asserted at twelve, which is the arm that
turns a wrong answer into a red one.

**What the gate cannot see is written in its header rather than in a report.** It asserts that two
parts of one document AGREE. It cannot assert that either is TRUE: a heading and a table that are
both wrong agree, and it is silent on them. That boundary is the price of the shape, and stating it
at the site is what stops the next batch reading a clean run as more than it is.

**And the same batch closed the other half of FR's recommendation.** `check_es` §4 has PRINTED the
per-spec core-kit tag census on every battery run since ES and its own comment said *"It is a
REPORT."* FR found *"DEBUFF for seven"* — the census says five, and seven is the OFFENSE column —
in three documents, corrected them, and reported the sweep clean. **One arm comparing the sentence
to the number the gate had just computed found two of those three documents still saying seven.**
One of them wrapped `DEBUFF for` and `seven` across a newline, which is why a line-anchored sweep
had read it clean. A number a battery already computes and asserts nothing about is not a
measurement; it is a decoration that happens to be printed near one.

## The cut was the easy half; the finding was that nobody was looking (Batch FG) — 2026-09-06

The brief said the changelog cut was mechanical and its procedure already written, and that the
finding was that nothing watched the threshold. **Both halves turned out to be true, and the second
one is worth more than it first reads.**

The cut is genuinely mechanical. CW §4 wrote the procedure, CX and DV had both executed it, and the
verification — headings two ways, counts summing with zero overlap, bodies rejoining byte for byte,
never a size — is written down well enough that following it takes an afternoon. What made it worth
doing carefully was the third control arm. Dropping an entry and duplicating one both change the
file's size, and a batch tempted to "just check the sizes agree" would have caught both. **Misspelling
one word inside a kept entry changes the size by zero bytes and is invisible to every heading count
in the procedure** — only the byte-for-byte rejoin sees it. The rule's own warning is that two sizes
agreeing is consistent with a duplicated entry and a dropped one; the sharper version is that a
size check cannot see an EDIT at all, and an edit is the failure a cut is most likely to produce by
accident.

**The real question this batch had to answer was warn or fail, and I do not think it is a choice
between them.** The brief put it precisely: a check that reds on an unrelated batch trains people to
ignore it, and a check that only warns can be ignored anyway. Both are true, and both were true here
in the concrete. Every batch writes a changelog entry, so every batch contributes to the crossing —
but the *answer* to a crossing is a whole batch of work, and this project's own rule says two
byte-for-byte splits do not share a diff. **A gate that reds on the crossing batch is therefore
asking for the exact thing the rules forbid.** That is not a hard call to make; it is a call that
looks like a compromise and is not.

What resolved it was reading CW's own words again: *cut at the NEXT batch boundary*. The rule
already contains the deadline. So the gate does not need a margin anybody chose — it measures the
file **without its newest entry**, which is the file as the previous batch left it. Over the bar with
that entry is a warning; over the bar without it is a failure, because you are the next boundary and
the cut was not taken. **It fires on exactly the batch the rule blames, it cannot be ignored twice,
and it invents no magnitude.** I would not have found that shape by arguing about margins; it came
from re-reading the sentence the bar was written in.

**The other thing I would not have predicted is how much of the gate's design went into refusing to
hold a number.** The obvious gate is six lines: read the file, compare to 400,000, fail. It would
also be a second copy of a number — the defect this project names as its oldest — and the copy that
goes stale is always the one nobody is looking at. Parsing the bar out of the rule that states it
costs about twenty lines and buys two things: the rule stays the authority, and **a half-edited rule
goes red** rather than leaving an instrument quietly measuring against the wrong bar. The gate
asserts that every statement of a bar within its own file agrees, which is a check the project has
never had and which one control armed in about a minute.

**And the smallest thing here is the one I will remember.** `String.length()` in Godot is a character
count. `CLAUDE.md` carries nearly two kilobytes of multi-byte punctuation against a ceiling whose
entire remaining headroom is twenty-six. A gate written the obvious way would have reported the file
two KiB under its true size, every battery, with nothing to announce it — **an instrument off by
almost a batch's worth of growth, in the direction of never firing.**

### The four false claims, and why two more were sitting beside them

FF reported four and left them. Correcting them took an hour; **finding the other two took a sweep,
and the sweep is the transferable half.** Both extras were in the same blocks as the named ones —
one two sentences above a claim I was already fixing, the other in the very rule that overturned the
claim I was fixing. That is EH §2's lesson arriving for the third or fourth time: **a batch sweeps
the section it is writing in, and the mechanism does not respect section boundaries.** If a document
was wrong about the rune pool in one place, it is worth reading every sentence in that document that
mentions the rune pool, not the paragraph the brief pointed at.

The sixth one is a different species and worth naming separately. `A RUNE IS 100g, FLAT` gives the
retired pool's price breakdown as `100g ×27, 120g ×6, 160g ×5`. The file held `×41`, `×3` and `×6`
**on the day that sentence was written**. The total beside it was right, and has since gone stale by
one in the ordinary way. **So the total was measured and the breakdown was not** — someone counted
the entries and then wrote a plausible split of them, in the same sentence, in the same voice. A
reader has no way to tell those two halves apart, which is exactly why a document that carries a
derived figure should say what derived it.

### `check_es` §1 is the one I would have missed

It printed `DORMANT` and said it would wake with the first authored rune. Twenty-one were authored
and it did not wake, because its sample member was a Berserker and the Berserker has no runes. **The
gate was not wrong. Its sample was.** A sample is not scaffolding around an assertion; it is part of
what the assertion is about, and this one silently changed what the check measured without a single
line of the check changing.

But the reason it went four batches is smaller and more general: **`DORMANT` was a `print`, and a
battery cannot go red on a print.** ET wrote that print for exactly the right reason — a vacuous
check prints like a clean one — and then stopped one step short. The condition that made the check
vacuous was known, stated, and expressible as an assertion, and writing it as prose instead meant
the tree stayed green through the whole period the check was asleep. **If you can say why a check
cannot fail, you can assert that it can.**

The repair also had to answer a question the old arm never faced. Awake, the flatness band would
have flaked one run in seven — the old 4.5-point tolerance was sized for a distribution that never
existed, and the moment the arm started measuring anything it would have become a coin flip. The
project's rule covers it: if the noise is wider than the band the question needs, the band is not
available, so seed the pair and assert exactly. **Widening it to 8 points would have been the
tempting move and would have deleted the check.**

## The seam was measured, and the measurement said there is no next one (Batch FF) — 2026-09-06

The brief asked for the next seam and told me not to take one from it. That instruction is what the
batch turned on. **Every seam I could propose was one I had already ruled out by EF's own test**,
and the useful output was not the 21 KiB that moved — it was the classification that says nothing
else can.

**EF's rule is that the seam is what a rule BINDS, and that where a rule does both, it stays.** That
tiebreak is a one-way valve, and twenty-five batches of writing rules about the game have pushed
about three quarters of `CLAUDE.md` behind it. Classifying all 105 blocks made that visible for the
first time: the card law and the combat law are 126 KiB between them and neither is movable by any
argument the project has. **What was left was the residue — six blocks written into the required
read after EF split it, plus one four-bullet run — and it is the residue precisely because the seam
had already been taken.** A second cut of the same kind is a cut of what has leaked back, and that
refills at about a block a batch.

**So the honest answer to "where is the next seam" is that the question changes at the ceiling.** A
later batch does not need a cleverer classification; it needs a ruling — a ceiling derived per half,
or a tiebreak that runs both ways. Both are the designer's, both were costed by EF, and neither was
taken. Writing that into the ceiling block is worth more than the bytes, because the failure mode
here is a batch at 289 KiB spending itself looking for a seam that measurement already says is not
there.

**The other thing worth keeping is a negative result about a prediction.** EF measured the
instrument half growing nearly twice as fast as the main one over five batches, and said in terms
that it was composition rather than a law. It was composition: over the twenty-five batches since,
the required read grew thirty-seven times faster than the reference. **EF was right to distrust its
own most recent number, and the cheapest thing a later batch can do with a five-point trend is wait
for twenty-five.** That is also why the residue went into the file that already exists instead of a
third one — a file that has grown 2.83 KiB in twenty-five batches is not a file with a capacity
problem, and three instruments name the two halves by path, so a third file digs the same hole in
three places.

**And §3's three stale claims all sat a hundred lines below a passage stating the current truth.**
Not in a forgotten corner — in the same section, under a different heading, in a document a batch
had edited two batches earlier. **The section a batch writes in is the section it sweeps**, and the
mechanism does not respect section boundaries. Sweeping for the mechanism found a fourth the brief
had not named, one line above the sentence I was already fixing.

## The bar slows and the target does not grow (Batch EY) — 2026-09-05

### Why `sweep_time` and not the half-widths

The designer's ruling was that the checks feel too hard. Difficulty in this
system is `half * sweep_time` seconds — CN's own standing rule read as an
equation — so there were two ways to buy the same tolerance, and on paper
they are interchangeable. `SC_PROFILE_DEFAULT.sweep_time` moves 0.72 → 1.00
and `PERFECT_HALF` and `GOOD_HALF` are untouched at 0.045 and 0.16.

They are not interchangeable in what else they move, and the zone rects are
why. The half-widths are **fractions of the track**: widening them redraws
the thing the player is aiming at, so an easier bar becomes a visibly
easier bar. Slowing the sweep leaves every zone the width it has always
been drawn at and pays the tolerance out in seconds instead. The Perfect
window goes 64.8 ms → 90.0 ms and the Good window 230.4 ms → 320.0 ms with
the gold band on screen exactly where it was.

The second reason is the Sharpshooter. His opening Good half at four
presses is already 0.350 of the track; the same tolerance bought by
widening the base half would have taken it past 0.5 and made his four-press
opening window the whole bar with nothing outside it. Slowing the base
takes it to 0.487 — which is 97.3% of the track and is quite far enough,
and is the number a later batch should look at before spending any more
tolerance on him. **The alternative was priced and not taken; it is written
down here so it is not re-proposed later as a discovery.**

### What one constant reaches, and why it is a difficulty change rather than a pacing one

It is one constant and it is under every skill check in the game. The five
gated abilities — Death Ray, Requiem, Reckless Abandon, Boil Over, Unleash
— lose the whole cast on a Sloppy, so a slower bar is a direct difficulty
reduction on the five most decisive cards in the game and not a cosmetic
one. The Warden's defensive check runs on qualifying incoming attacks and
is the highest-volume bar in the game: 6.6 a battle against 10.9 ordinary
casts, measured. And every ordinary cast in the game is the rest of it.

The pacing cost is real and it is small: a player aiming at the centre
presses at half a sweep, so a bar costs +0.14 s and a Warden party's
17.5 bars a battle cost about **+2.4 s a battle**, roughly two minutes
across a 49-encounter clear. That is the price of the ruling and it was
known before it shipped.

### The one hero the change reaches without slowing him down

The Sharpshooter's basic carries its own profile, and reading which fields
it restates is the whole question. It restates `sweep_time` — his bar is
`SS_SEQ_SWEEP`, a flat 0.52 s, and it does not move. But both of his
half-widths are derived through `SC_PROFILE_DEFAULT["sweep_time"]`, so his
tolerance in seconds moves by exactly the same factor everyone else's does:
his Perfect window goes 55.1 ms → 76.5 ms, still exactly 0.85 of the
default's, still flat across all four press counts.

So he is the only caster in the game who takes all of this change's
difficulty and none of its wall-clock. **"His profile restates the field,
so the change misses him" is the wrong reading**, and it is the reading a
key-by-key look at the dictionary gives you. The derivation is where the
inheritance lives.

## The surplus rate is 0.50, not Focus's 1.00 (Batch EX) — 2026-09-04

### Why the two rates were never obliged to agree

EW shipped `CRIT_EXCESS_STEP` at 1.0 because that is what Focus already
trades at, and because a rate the game already uses is the one value that
is not an invention. That was the right thing to ship and the wrong thing
to keep. Focus is one meter, that one spec builds, on one target, by
staying on it — the rate was tuned against a resource a player has to earn
and can lose in a single target switch. The surplus rate prices something
else entirely: a total assembled over twelve statements in the strike
loop, carrying thirteen terms, fed by the whole party, and pushed past a
certainty mostly by a boon that belongs to a different hero. Writing the
derivation would have asserted that those two answers must always be the
same number. Nothing has ever tested it, and shipping 1.0 was not a test —
it was a default.

### Why the tail is what the rate is actually for

The honest description of this change is not "a buff of about a percent".
It is: **a ceiling nobody wrote down was acting as a clamp on the one term
in the game that has no ceiling of its own**, and the rate decides how much
of that clamp is handed back. Aguila's boon rides an uncapped Loyalty
meter. The surplus is linear in it. So the question is not what the mean
does — it is how much of an unbounded quantity is allowed through.

Half is a defensible answer to that question in a way that "all of it,
because Focus does" is not. It keeps the mechanism, keeps the deep build
rewarded, and keeps the certainty ceiling doing half the work it was
silently doing before anyone noticed it was there. 0.25 was priced and
rejected as too timid: at rows 1–3 and rows 0 the conversion is already
under the noise floor, and a quarter rate puts the deep arm close enough
to it that the mechanism stops being worth its own machinery.

### Why the number the choice was argued on could not be quoted back

The brief chose 0.50 partly on the worst blow EW measured: ×12.74 at 1.00
against ×7.12 at 0.50. Re-measured over three more independent hundred-run
sets, the worst total crit reads 18.09, 11.12 and 7.20 against EW's 12.24.
That is a 2.5× spread, and it is not a defect in either measurement — **a
sample maximum of an unbounded term grows with sampling instead of
converging.** The figure is a fact about a hundred runs, not about the
game.

This makes the ruling better founded rather than worse. The reason to
halve the rate was that the tail has no ceiling; the evidence that the
worst blow will not hold still is the same fact, said again. What should
be quoted instead is the ratio — 0.50 buys exactly half of 1.00, at every
arm, because the conversion is linear in the rate — and the aggregate
band, about +1.2% live at a fully-talented loadout against a ±0.11% floor.

## Crit chance above a certainty becomes crit multiplier (Batch EW) — 2026-09-04

### Why a ceiling nobody wrote down was still a ceiling

`randf() < crit_chance` has no `minf` anywhere near it, so nothing in the
project ever *clamped* crit chance — and yet everything past 1.0 bought
exactly nothing, because a certainty cannot be improved. That is the
quietest kind of ceiling there is: it does not appear in a constant, it
does not appear in a diff, and every instrument that looks for clamps
walks straight past it. EV found it by measuring the boon rather than
by reading the code.

The conversion is the same answer the project already gave for Focus,
one door along. Focus stops buying chance at 100 and starts buying
force, and the reason it works is that chance saturates and force does
not. The surplus rule generalises that from one meter to the total: the
moment the assembled number stops being able to buy certainty, it buys
force instead. Nothing new is invented — the shape was already in the
game and it was applied to one spec's resource.

### Why it converts the total and not the source

The obvious cheaper build converts each source as it is added: the
eagle's boon knows how much of itself landed above 1.0, and so on. It is
wrong, and the reason is that **the ceiling is not a property of any
source**. Whether Aguila's +180% is wasted depends on the base rate, on
`crit_bonus`, on whether the target is Broken, on which talents the
attacker holds and on which ability is being cast. Measured across every
arm, **on zero rolls was the total already at 1.0 without the eagle's
contribution** — so the eagle is never the wasted term, it is the term
that pushes the total over, and only the part above 1.0 is lost. Any
per-source accounting has to pick a source to blame, and there is no
principled way to pick.

Converting the assembled total sidesteps the question entirely: one
number goes in, one number comes out, and no source has to be told what
share of the ceiling belongs to it.

### Why the rate is a named constant that is not derived from Focus's

`CRIT_EXCESS_STEP` shipped at 1.0, which is Focus's own exchange rate —
0.005 of chance below the split for 0.005 of multiplier above it.
(**Batch EX ruled it to 0.50**; the section above is why.) It
would have been tidier to write it as a derivation. It is deliberately
not, and the reason is the open question rather than the arithmetic: the
Focus rate was tuned against one meter that one spec builds on one
target, and this one prices a total assembled over twelve statements —
thirteen terms — across the whole party. Writing the derivation would assert that those two
answers must always be the same number. They may well be; nothing has
tested it. A constant with a comment can be moved in one line, and a
derivation cannot be moved at all without also making a claim.

### Why the mean is the wrong statistic to price this on

The party-level swing is small and it is worth being plain about that:
at EW's rate of 1.0, about +1.7% of crit output at a fully-talented
loadout, about +0.3% at rows 1–3, and nothing measurable untalented.
(EX re-measured all three: at 1.0 the deep arm reads +2.2% on fresh
seeds, and rows 1–3 turns out to be below the noise floor at either
rate. Rows 0 is a near-zero rather than the structural zero this
paragraph assumed — the conversion fires there about twice in forty
thousand strikes, because Aguila's boon needs no talent.) Read as a balance change that is nearly nothing, and a first
reading of the finding — a party at "nearly double a certainty" — makes
it sound enormous. Both are true of different populations: the 1.93 is
the mean over the rolls where the eagle's boon is live, and those are
2.6% of the party's rolls.

What the mean hides is the shape. The blows that do land past a
certainty go from ×1.5 to a mean of ×3.0, and the worst single blow
measured went to ×8.28. The surplus is linear in a term with no ceiling
on it — Aguila's boon rides an uncapped Loyalty meter — so the tail is
not bounded by anything, and before this batch the certainty ceiling was
acting as a de facto clamp on it. **Removing a clamp that nobody knew
was there is what this change actually does**, and that is the sentence
a rate should be chosen against.

## Loyalty converts at 8, and why the point is not the nominal (Batch EU) — 2026-09-04

### Why a split point is a design object and a cap is not

ER ruled that Loyalty converts rather than flattens, and the reason is
worth restating because it is easy to read as a technicality. A cap
says *this meter stops mattering here*. A conversion says *this meter
starts mattering differently here*. The first one takes a decision away
from the player — past the ceiling, depth is not a choice any more. The
second one keeps depth a choice and changes what the choice buys.

The practical difference is what happens to everything else in the
tree. A cap on the accrual reaches every reader at once, including the
four cards that count stacks and the six nodes that seat or gate on a
threshold; Kindred at 8, Lone Bond at 6, None Left Behind at 5 all sit
inside the range a cap would have to bite. **A conversion writes
nothing into the accrual**, so none of them move — not because the
batch was careful, but because there is nowhere for the change to
reach them from. That is the property the ruling was chosen for and it
is the one to protect.

### Why 8, when everything for four batches has said 5

The 5 was never a live number. It is a literal in `CY_METERS` meaning
*where the boon reads x2*, and the whole "over-arrives against a
nominal of 5" conversation has been quoting an instrument's reference
point as if it were a game constant.

Measured against it, the meter arrives at **10.08 ±0.12** with the
three talent rows a single rung-1 clear opens, and **6.64 ±0.09**
untalented. So a split at 5 would convert most of an ordinary meter:
the median first-clear Beastmaster would spend most of his bond in the
converted phase, and the phase change would stop being a thing that
happens to deep bonds and become the default. **A split at 8 bites the
tail.** At the untalented loadout it is nearly inert; at first-clear it
takes a stack or two off a typical blow; at rows=9 it is continuous.
That six-to-one asymmetry is the same one EQ found for the shapes this
replaces, and it is the honest shape for a mechanic that is supposed
to reward depth rather than punish it.

There is a second reason and it is structural rather than numeric.
**Kindred is a row-8 node keyed to 8 Loyalty.** Any split below 8 puts
a node the player deliberately bought on the far side of a phase change
they did not choose — they would reach Kindred's threshold already
inside the converted phase, having stopped buying strike damage before
the node that rewards the depth fires. At exactly 8 the two coincide:
the stack that arms Kindred is the last stack that pays the strike.

### The half that receives, and the sentence the rule made us write

`CLAUDE.md` required whoever built this to say which way the two
existing clamps went, because the two available answers are opposites.
Capping `_bond_mult` at nominal would have put `BOND_MITIGATION_MAX`
(0.75) and Savage Presence's taunt clamp (1.0) permanently out of
reach at every talent depth, which by AR §4's rule turns a governor
into a dead constant. **Feeding it makes both bind harder.**

That is the branch we took, and it should be read as a cost rather
than a bonus. The receiving half is the steepest term in the system —
`_bond_step` is raised by Absolute Devotion and doubled by Ancient
Pact — and Canis's wounded bonus multiplies it by the number of
wounded enemies with no clamp at all. ER named this as option 3's
price and it is still the price. What makes it the right trade is that
the two halves already existed as live payout readers, which is the
property that makes Focus's conversion cheap and un-drifting, and the
alternatives each needed a new field, a new read site, or a decision
already refused in the code.

### What a raw-stack reader is, and why the distinction had to be built rather than documented

The split changes what a stack **pays**. Four cards **count** stacks —
Unleash, Primal Surge, Last Howl and Bring It Down — and three
companion gifts do too. Those are not exceptions carved out of the
conversion; they are a different question, and the conversion never
had an answer to give them.

The reason this needed a gate rather than a comment is that getting it
wrong is silent. An Unleash re-pointed at the paid half still fires,
still logs, still empties the meter, and simply pays less — nothing in
the tree goes red, and the game's largest single Loyalty payout would
have been changed with nobody ruling it. `check_eu` §2 casts all four
on a live board at two depths that straddle the point, because that is
the only assertion the broken version cannot also pass.

Two functions turned out to hold **both** kinds of read in one
variable. `_ghost_hit` used a single `l` for its strike step and for
Aguila's armor pierce; `_companion_strike` for the strike and Canis's
Bleed. A single conversion at the top of either would have converted
the gift as a side effect. That is the shape to look for the next time
this meter is touched: the read site is not the function, it is the
line.

### An instrument that measured the wrong term, twice

The gate's damage measurement was wrong in its first two drafts and
both are recorded in the file because both are general.

The first drove Canis and read a ratio of 1.5000 where the strike step
was provably flat — Canis's blow also lays Bleed at +2 per **raw**
stack, and against a body with 1e8 max health the bleedout (a
percentage of max HP) dwarfed the strike. **The instrument was
measuring the one term the section exists to keep raw.** The second
switched to Ursus and still read 1.0315, because the bear also mauls
adjacent enemies and an adjacent raider that dies in one arm and
survives in the other consumes a different number of draws from the
seeded stream. Narrowing the field to one standing body fixed it, and
the arms are now exactly equal as integers rather than equal within a
tolerance — a tolerance is where a real one-stack slip in the split
would hide.

## Retiring a pool whole rather than patching it entry by entry (Batch ET) — 2026-09-03

**Newest first, so read this before the Batch ES entry below** — that
entry records the decisions this batch supersedes. It is left standing
because it is why the shape was chosen, and a design journal that edits
its own history stops being evidence.

### Why the pool went whole rather than one rune at a time

The 53 offerable runes had been patched four times without being
re-authored once. They were written to a one-rune-per-talent-lane rule
that was replaced. They were keyed to talent counters that DO and DP
rebuilt underneath them. EM re-keyed 56 of their clauses onto
rune-owned fields, and EN took the last three. ES stripped rarity, the
Scarred label and the offer odds off them.

**Every one of those passes preserved the magnitudes, and the
magnitudes were the part nobody was defending.** Read as a roster the
survivors are stat sticks with a spec's name on them — *"+4% Block, +4%
max health, +10% Break damage"* is three numbers sharing a card, and
five of the twelve splashes read exactly like that by construction.
Patching a fifth time would have preserved the same thing again.

The argument for retiring whole is that **the next pool is authored
against a charter that now exists and did not when these were written**
— threshold-gated clauses reading archetype tags on cards the hero
actually drafted, which is a question the machinery can ask since ES §4
and no rune asks. Fifty-three entries written against the old rule are
not a head start on that; they are fifty-three things to argue with.

### Why they are kept rather than deleted, and why the string matters more than the flag

`eligible_ids` reads one key. A bare `"retired": true` would have emptied
the pool exactly as effectively as a paragraph does — **so the paragraph
is the entire point of the retirement, and the mechanism is incidental.**

EO set the standard at §3 and it is the right one: *"LOST: the only item
pairing Chilled's slow with a crit window on HELD enemies."* That
sentence is what a future author reads before re-covering the ground, and
a string saying "flat stats" for a rune that did something specific
throws away the one thing worth keeping. Writing 53 of them was most of
the work in this batch and it is the half that will still be worth
something in a year.

**What that forced was a derivation rather than an impression.** Asked
what each rune "really did", the honest answer for a third of them was
*nothing another rune did not also do* — and the only way to know which
third was to derive field ownership across the whole file rather than
read the descs. That derivation is what found the four sharpest losses,
three of which the brief either missed or had backwards.

### Why a branch that cannot fire is the dangerous residue

**72 of the 84 stat fields the retired pool writes have
`data/runes.json` as their only writer in the project.** Their read
sites in `battle.gd` still stand and can never fire.

This is a worse hazard than dead code, because it is *indistinguishable*
from dead code by every instrument here. A later batch sweeping for
unreachable branches finds 72 of them, all genuinely unreachable, all
correct to delete on the evidence available — and deleting any one of
them deletes a mechanic the pool is explicitly meant to come back to.
`check_dp` §4 asserts the forward direction (every field a rune writes
has a live read site) and **would go on passing while the fields were
deleted from `runes.json` alongside their branches**, which is why ET
owes an assertion on the population itself.

The ratchet is asymmetric on purpose: it may grow and it may not shrink.
A rune authored onto a new field raises the floor by doing nothing; a
batch that wants to delete a branch has to come and say so.

### Why three green assertions were more dangerous than three red ones

Three checks asserted the pool was non-empty. All three went red at ET,
and **red was the easy case** — the hazard was the shape of the repair.

Each had a one-line fix that produced a green file: skip retired
entries. `test_runes._reachable` would then have looped over nothing;
`_rich_grant`'s grant loop would have run zero times; `check_es` §2
would have watched an empty set. All three would print exactly like a
clean run, and the coverage would be gone with no diff to point at.
This is EO's own lesson from `test_rune_battle`, arriving one file over
and three times at once.

**The two-armed form is what keeps them:** derive whether the pool is
empty, assert one thing if it is and the original thing if it is not.
The day a rune is authored, all three original arms come back with no
edit and nobody has to remember. And one of them came back *wider* —
`check_es` §2 now asks its question of all 65 entries rather than the
five it was written for.

### And the one that went green and stopped meaning anything

`check_es` §1 measures that the offer is flat across zone slots, which
was ES's own ruling. With the pool empty it reads 100% / 100% / 100%:
**flat, passing, and unfalsifiable.** Nothing about it is wrong and
nothing about it is evidence.

A check that cannot fail prints exactly like a check that passed, so it
prints DORMANT beside its reading and names the condition that wakes it.
That is cheaper than deleting it and honest in a way that leaving it
silent would not be.

## The rune layer's new shape, and what a label was hiding (Batch ES) — 2026-09-03

**Newest first, so read this before the Batch X entries below** — two of
them ("Why rarity means kind rather than magnitude" and "Why scarred is
a flag, not a rarity") record decisions this batch reverses. They are
left standing because they are why the shape was chosen, and a design
journal that edits its own history stops being evidence.

### Why rarity went entirely rather than being simplified

Rarity was three things wearing one word, and only one of them was
load-bearing. It **meant kind** — an authoring convention that lived in
the payload, so removing the label removed nothing. It **set the price**
of the generated stat family — 50/100/160 by tier — where every authored
rune has always carried its own price. And it **drove the offer odds**,
which is the half that mattered: 60/30/10 at zone 1 deepening to
25/45/30 by zone 3.

**That third one is the reason the ruling is "entirely" and not "mostly".**
The zone-slot weight shift was the *only* thing making a late rune differ
from an early one — the Batch X entry below says so in as many words —
and once it is gone the tiers are a vocabulary with nothing under it.
Keeping the label without the odds would have been a grade the player
could read and the game could not act on.

**And the cost of removing it is measurable rather than notional.** Half
of every zone-1 offer used to be a generated stat stick and only a fifth
of every zone-3 offer. It is a flat ~30% at every slot now: **the early
game gets better and the late game gets worse**, which is what "no zone
progression in rune quality" buys. That is the ruling's price and it is
paid on purpose.

### Why the Scarred label went and every cost stayed

A cost clause is a *number*. The label was a second, hand-maintained
record of the same fact, and the moment there are two records of one
fact they disagree — which is exactly what had happened, unnoticed, for
the whole life of the flag.

**Both sets were 17 and they were different 17s.** The Rune of
Exsanguination carried the flag and has no payload cost term at all: its
whole payload is `blood_pact: -15`, and at its one read site that single
field opens enemy veins early (its promise) *and* makes the bleedout tear
15% of max health instead of 20% (its price). One field, two behaviours,
nothing for a sweep to find. Going the other way, the Anchor Rune carries
a real −10 Speed and never carried the flag — because the schema forbade
a "scarred common" and it is the one common in the file. **A rarity rule
was hiding a cost**, which is a small argument for §1 that §1 did not
have to make for itself.

**What recognises a cost now is `Runes.is_cost`**, which reads a field
name and a sign and is the same function that holds a cost at its
authored value under the sim's power probe. There was never a second
mechanism; there was a second *record*, and it is gone.

### Why a rune reads EQUIPPED cards and not owned ones

This is the whole design and it is one sentence: **a pool only grows.**
Nothing ever leaves a hero's drafted pool, so a threshold read off it
turns on once, late, and never off — a flat increment with a delay, which
is the shape the rune charter spent three batches getting away from. A
loadout is capped and freely swapped, so counting it makes the loadout a
**lever**: you can bench a card to switch a rune off, and that is a
decision a player makes with information in front of them.

**Which is why the count is on the screen.** A silent threshold is a stat
nobody knows they have. It is drawn where the swap happens and on the
sheet where a whole loadout is read at once, and both are driven by a
gate, because a count that never recomputes passes every static check
there is.

**The protected core is in the count, and measuring that immediately
found the trap.** The cores alone already meet a 2+ threshold on BREAK
for ten of the twelve specs and on DEBUFF for seven, while MARK is zero
for all twelve. So a rune asking for 2+ BREAK would be on from the first
fight for almost everyone and no swap could turn it off — the flat
increment again, arriving through the cores instead of through the pool.
**The per-spec table is printed on every battery run** rather than
written down, so the day a core kit moves nobody has to remember this.

### Why a splash pays for breadth

EJ's finding was that with the talent lanes severed, *"a little of every
bond"* had nothing left to reach across. **Tags are the thing to reach
across.** A normal rune pays for depth in one tag; a splash pays for a
loadout spanning several — the inverse shape, and the pick for a hero who
is spread rather than deep. It gives the category an identity again
instead of leaving it as three unrelated numbers in a bundle.

**Seven of the twelve splashes are live and five were retired at EO**,
and the retirements fell unevenly: **the whole Cleric class has none**,
while all three Warriors keep theirs. Nothing is authored here.

### What was deliberately not done, and why the list is short

No rune was authored, re-authored or retuned; no pool was expanded; no
pricing rule was invented. **Price is the open question rarity leaves
behind** — the 53 offerable runes carry 50 / 75 / 100 / 120 / 160,
written against a tier table that no longer exists — and it is a design
decision. And **the five universals are re-scoped rather than retired**,
with the class each lands on left to the designer: they are 5 of every
spec's 9–12 offerable runes, so whichever way it goes it is the largest
single movement the pool has taken.

## The last three clauses, the rung that is a door, and what a relic is for (Batch EN) — 2026-09-01

**Three things were decided here and one was refused, and the refusal is
the one worth reading first.**

### The charter finishes at 59 of 59

EM left three clauses on their nodes because there was nothing beneath
them to re-point onto: `divine_presence_pct`, `entropy_ranks` and
`pleasure_pct` are per-turn drips that exist *only* as their node — no
passive, no stat, no core ability, no draft card. Re-keying one meant
inventing an effect, which AR §4 forbids, so EM priced four options and
authored none.

**EN took option A, and the shape of it is smaller than the option's own
description.** EM described A as *"three new fields and three new
per-turn read sites, each a small copy of the node's own tick"* — but a
second tick is exactly wrong. A hero holding the rune AND the node would
be paid twice, and a magnitude moving is the one thing a re-key forbids.
So each clause got a field of its own and the drip's **existing** tick
sums the pair, which is the same shape all 56 of EM's took. Owned by the
rune, paid once.

**All three are payouts and all three guards are presence tests, and
that was read rather than assumed.** The brief said not to take it by
analogy from EM's 56, and it was right to: `divine_presence_pct` is a
percentage of max HP, `entropy_ranks` a flat Break figure, `pleasure_pct`
a percentage per unique enemy debuff. Three magnitudes; three `> 0`
tests that ask *does this hero have the effect at all*. AL's MAX rule
has zero applications across all 59.

**The measurement is the part that could not have been argued.** A drip
that stops dripping passes every static check — the field exists, the
type is right, the gate is green, and the rune quietly pays nothing.
So the three were driven live on seeded autoplay battles, before and
after, on a hero holding the rune and no talents at all: 81 fires for
255 health, 130 fires for 694 Break, 76 fires for 166 health.
**Every reading reproduced exactly after the re-key** — not
approximately, exactly, which is the resolution at which a dropped
clause hides. And then the control: with the read sites reading the
node's half alone — the mistake a re-key makes — all three went to
**zero** while the node-only arm did not move a single fire, and the
hero holding both lost precisely the rune's share of the sum
(17.18 → 13.39, 26.48 → 21.37, 12.55 → 10.66).

### The starter rung was asked for and is a door

The brief ruled the lowest difficulty rung removed, with a stop clause:
report first if it gates meta-progression. **It does, and it is the only
thing that gates the first of it.**

`Profile.note_end_boss(Run.difficulty_rung())` sets `talent_tier` to the
rung the end boss died on; `Talents.TIER_ROWS` is `[0, 3, 6, 9]`, so a
fresh profile at tier 0 can buy **no talent cell in any tree**. Clearing
rung 1 is the only thing in the game that opens rows 1–3, and it opens
them for every spec at once.

**The case for removal was made on a population that is not the one
playing the rung.** The 100% bot completion is a sim party at
`rows=9 of 9` — fully talented, which is to say already through the door
the rung is. Re-measured at EN with BN's own instrument
(`DOD_SIM_ROWS=0`, n=30 a rung, live tree): **untalented completion is
97% at rung 1, 3% at rung 2, 0% at rung 3.** Removing the rung moves a
new player's first talent row from a one-attempt clear to roughly a
thirty-attempt one — which is the state BN §2 measured at ×0.70 (13%)
and deliberately fixed by choosing ×0.50.

**Relics would have survived it and talents would not**, which is worth
recording because it is the half a reader would guess wrong:
`Relics.unlock_random()` fires on every boss kill at every rung, so the
relic ladder is difficulty-independent. Only the talent ladder reads the
rung.

### What a relic is for, which nothing said

Both relics and talents are permanent meta-progression, and the only
difference anyone had written down was in how they are acquired — earned
and automatic versus chosen and paid for. That is a difference in
acquisition, not in job, and the job is what a future author needs.

**The code answers it cleanly, and the answer is the read site.** Every
one of the 19 relic hooks is read at exactly one place, and the places
are: run start, battle *spawn* (base stats, written before turn one),
the victory screen, gold awards, rest nodes, shop prices, elite spoils.
**Not one is read while a turn is resolving** — swept over all 25 read
sites. And `relics.gd`'s own "needs plumbing, declared out for now" list
— on-kill and per-turn procs, revive-on-death, enemy auras, DoT and
Break multipliers — is precisely the in-combat category. A talent
counter is a `BattleUnit` field read inside the combat math, and the
trees are the only meta layer that reaches a turn as it happens.

**The second axis falls out of when each is chosen.** Relics are
assigned at the draft, *before specs are chosen*, so a relic cannot be
about a spec; it is party-wide by construction rather than by taste.
Talents are copied off `Profile` the moment a spec is confirmed. So: **a
relic sets up the run, a talent changes what a spec does in a fight**,
and a rune — run-scoped, per-hero, bought — is the layer between them.

That last point is also the honest answer to whether per-hero relics
ever landed. They did not: `Run.active_relics` is still a flat list of
ids with no hero key and both accessors still take a hook and nothing
else. The ruling stands and is unbuilt, and it is worth noticing that
the draft assigns relics at the one moment when "which hero" has the
least information behind it.

## The runes come off the trees, and what that deletes (Batch EM) — 2026-09-01

**The charter is the designer's and it is one sentence:** runes are
disconnected from talents and are run-specific items only — they modify
stats and resources, and the mechanics and values of core abilities,
draft abilities and passives. EJ measured what that removes: **59 of the
135 clauses, in 32 of the 65 runes**, wrote a live talent node's own
counter. This batch re-keyed **56** of them onto rune-owned fields.

**Mechanically it was a re-key and not a rewrite, and that is the whole
reason it fits in one batch.** Every one of the 56 already modified a
passive, a stat, a core ability or a draft card *at its read site* — the
node's counter was the address, not the effect — so each needed a field
of its own and nothing else. Batch AL had shipped exactly this three
times before anybody wrote the charter (`rune_grudge_bonus`,
`rune_vigil_bonus`, `rune_on_edge_ranks`), and its rule travelled with
it: **a threshold takes the MAX and a payout SUMS.** Getting that
backwards is silent — a summed threshold fires early and a maxed payout
underpays, and neither throws. **All 56 turned out to be payouts.** The
only threshold any rune shares is still On the Edge's, and it is still
AL's.

**The half that is actually dangerous is not the arithmetic, it is the
guard.** `if occ.spread_ranks > 0` is false for an Occultist holding the
Rune of the Whispering Dark and not the node, so a 100g rune's clause
pays nothing and nothing throws. Driven live before the guards were
widened, that hero spread a mark **0 times in 400**; with the pair
summed, 55–66. **DP found this exact dud arriving through a re-pointed
NODE — the repair for it opens the same door from the other side**, and
that is why `check_em` §2 asserts that every statement reading `X` also
reads `rune_X` rather than merely asserting that `rune_X` exists.

**What the charter deletes is not code, and it is worth naming because
it was measured rather than overlooked.** 48 of the 65 runes — 36 lane
runes and 12 splashes — were authored to *"one rune per talent lane,
plus one splash"*, and the reason that rule existed is two sections
below: **a rune was worth more to a hero whose points went elsewhere.**
A rune with its own field is worth the same to every hero of its spec,
which is the power increment the rule was written to prevent. **The
splashes lose most**: a splash "carries a term from every lane and pays
for reaching outside one", and with no lanes to reach across it is three
unrelated numbers in a bundle — **six of the twelve are among the sixteen
the charter empties, against ten of the thirty-six lane runes.** The `lane` fields are still authored and
still shown; they now describe where a rune came from rather than what
it reaches.

**Three clauses had nowhere to go and were deliberately left alone.**
`divine_presence_pct`, `entropy_ranks` and `pleasure_pct` are per-turn
drips that exist *only* as their node — no passive, stat, core or draft
card underneath them — so re-keying one means inventing an effect, which
is the guess AR §4 forbids. They still write the node's counter,
`check_em` §4 names all three as an EQUALITY, and the options are put to
the designer in `docs/reports/EM.md` §2 rather than taken here.

**And sixteen runes were WHOLLY talent-keyed**, so the charter does not
trim them — it empties the reason they exist. Every one is mechanically
whole after the re-key and every one has lost its argument, because each
was nothing but *your lane, but more*. They are listed with what they
do, what they cost and which is Scarred in `docs/reports/EM.md` §3.
**The distribution is uneven and it matters to any retirement pass**:
all 59 clauses sat in the 48 spec runes, the 5 universal and 12
class-wide carried none, and the **Warden is 0-of-7 against the
Beastmaster's 8-of-9**.

## A rename is cheap on the side nobody reads (Batch EL) — 2026-09-01

EK had to choose between calling a tag what it is and calling it something free. It chose free:
WARD became SHELTER and TEMPO became CLOCK because both words were already live status chips, and a
tag reading the same word as a chip is CJ's Iron Will collision. That was the right call under the
constraint. **It was the wrong constraint.**

**The collision was never between two mechanics. It was between two labels**, and a label is one
string. `Tempo` the chip is one entry in `STATUS_INFO`; the three nodes are three `"name"` fields.
The tag was on 292 rows. **The expensive side was being protected from the cheap one**, and the
answer was to move the six strings and take the word.

**What made this batch bigger than six strings is the thing that always makes a rename bigger: the
sweep did not know where the word lived.** `Tempo` was also the Sharpshooter's third talent LANE,
in nine nodes and one rune, and the gate that swept for it reads `"name"` keys — a lane is a
`"lane"` key, so it was invisible. **A sweep is only as wide as its population, and a population
that was written down once is a population that stopped growing when the tree did.**

**The instrument was wrong in a second, quieter way.** The status-label arm asked whether
`battle.gd` contained `["Ward",` — an exact whole label equal to the tag. That catches `Ward` and
`Tempo`, whose labels ARE the word, and it is blind to every label that merely contains it. The
chip for Hunter's Mark is labelled "Hunter's Mark". **A check written against the two examples in
front of it passes on both and answers no general question**, and it reported the MARK sweep clean
while a chip rendered the word.

**MARK's population was the other lesson, and it is CN's rule one turn further.** EK derived the
candidate by reading card texts for the phrase *"one mark at a time"* and found six. The game had
already written the list down — `DISPEL_NEVER`'s comment names *"the five MARKS the party
applies"* by id, because Dispel had to be told not to strip them — and off that list the answer is
ten. **Three cards lay a mark and say so nowhere a reader would look**: Covenant of Ash, Snare Line
and Feint. A vocabulary derived from what cards SAY will always be the vocabulary of the cards that
were written well.

**Eight of the ten had a primary that was wrong rather than merely different**, and the pattern is
one thing: each was tagged for what its mark PAYS. Quarry's Mark was RESOURCE because the mark
doubles Focus; Hunter's Mark was OFFENSE because the mark grants damage; Blood Debt was BREAK
because the strike carries pressure. **All three readings are of the payoff, and the payoff is not
what the card is.** That is exactly the failure the tags exist to make visible, sitting inside the
tag table itself.

**Two kept their primaries and the reason is a shape rather than a preference.** Snare Line marks
the whole field; Feint marks on one of its two stance branches. **A tag that means "one enemy is
named" should not be led with by a card that names everyone or names sometimes.**

**And two of the seven ship colliding, which is a line worth stating.** MARK meets three ability
names; DEFENSE meets the Defense Potion. Neither was renamed, because **the collision that costs
something is the one where two things wear one word and mean different things.** `Ward` meant
*takes 50% less Break damage* — one narrow thing a SHELTER card might do, and a player reading both
learns something false. Hunter's Mark IS a mark and CARRIES the tag. The word on the card and the
word under it agree, and a reader who conflates them is right.

## The vocabulary was in the corpus, and it was not the one anybody expected (Batch EK) — 2026-09-01

The brief for the tags gave its own example in passing — *"the Pyromancer's Fireball is a Burn
card"* — and then told the batch to derive the set by measuring rather than by proposing. Those two
instructions disagree, and the measurement is what settled it.

**Six status names reach a quarter of the draft.** Grouped generously into families — Burn, Frost,
Bleed, Poison, Ruin, Mark — they cover 40 of the 154 cards. The brief's own test says a vocabulary
leaving a large remainder is the wrong vocabulary, and 114 is large.

**The reason is worth more than the number, because it is structural rather than a matter of
picking better words.** A status system in this game belongs to ONE spec. That is by design: DR's
rule is that an engine is exclusive and an axis is shared. So a status tag is constant inside the
only pool a player is ever choosing from — the Pyromancer's pool is twelve Burn cards out of
thirteen, and a label carried by twelve of the thirteen cards on offer is not a decision aid, it is
wallpaper. **The tag has to vary where the choice happens, and a spec's own system never does.**

What varies inside a pool is what a card does to the machinery every hero shares: the Break meter,
the enemy's status bar, the hero's status bar, the resource, the clock. Six words for those cover
154 of 154 and give five to ten distinct combinations per pool. That is the set that shipped.

**Two of the six were renamed before shipping and the renaming is the cheap half of this batch.**
WARD and TEMPO are both live status chips, and Tempo is three talent nodes as well. A tag reading
the same word as a chip on the same screen is CJ's Iron Will collision, which cost a rename anyway
— done a batch late, after the word was already on 227 rows. Doing it first cost one sweep.

**And the tags do nothing, on purpose.** Every alternative bets that the set is right before anyone
has seen it in play. Runes key onto them next; if the vocabulary turns out wrong, unwinding it
today costs a table and a label, and unwinding it after the rune layer is re-keyed costs the rune
layer.

## A floor with a hole is worse than no floor (Batch EI) — 2026-09-01

Every implement-only batch since CG has run the same two-line acceptance test: *it parses — grep
stderr for `Parse Error`, never a tally — it runs.* That procedure was doing less than everybody
believed. `check_parse.gd` walked `res://scripts` and `res://scenes`, and the gates, the suites and
both fixtures live at the repo ROOT — so the floor never touched the files the floor is run to
protect. At EH a duplicate `var` in `gate_fixture.gd` produced a **clean** stderr grep while
twenty-three gates could not load.

**The interesting part is not the hole, it is that it was dug three times by the same sentence.**
CP repaired the gate's tally after it returned zero on genuinely broken files; DE found it did not
cover the suites; EH found the fixtures. Three different faults, one cause: `for dir_path in
["res://scripts", "res://scenes"]`. A directory list is a hand-written claim about where things
that must load happen to live, it goes stale the first time somebody puts one somewhere else, and
**nothing goes red when it does** — the gate keeps printing `0 failures`, which is what it printed
when it was right.

So the population is derived from `run_battery.sh` now, and the reason to derive it from *that*
rather than from a wider set of folders is that the battery is the thing whose targets have to
load. A folder is a place; the battery is the question. Add a suite to the battery and it is
covered the same day. What no textual derivation can follow — a `class_name` global, a
`DATA_PATH` string constant — is kept as its own named layer rather than folded in, and whatever
is left over is **printed by name every run**, because the fourth instance of this defect will be a
file sitting in exactly that list and a floor that is nearly complete is the one that gets trusted.

**The gate deliberately preloads nothing, which reads like an omission and is the whole point.** A
floor that `preload`s `gate_fixture.gd` cannot report that `gate_fixture.gd` is broken: it fails to
compile itself, prints a Parse Error, runs not one line and exits 0. The instrument that checks the
fixtures must not be one of the things that depends on them.

**And it prints a check count now, which matters more than the widening.** For its whole life the
only number this gate published was a failure total — and a failure total reads zero whether the
walk covers 158 files or 41. That is precisely how it was short three times without anything ever
going red: *the measurement it published could not express the defect it had.* The count is the
coverage now, and `baselines.json` asserts the floor, so the fourth narrowing is a red rather than
a discovery.

## A precedent is inherited; a number is re-derived (Batch EI) — 2026-09-01

The standing rules have said for a long time to derive a figure from the file rather than quote it,
and the instruments enforce it — the pin manifest, the literal sweeps, `check_ed`. **A precedent is
not a figure, and nothing was watching it.**

The lineage that made the case is three errors deep and every one of them lived in a brief. CT was
told to follow "the rune equip-slot ladder"; that ladder was deleted at AN §9 and CT caught it.
Eleven batches later EG's brief asserted the same ladder. EH's brief then diagnosed where the false
precedent must have come from — `master.html` — and **that document has never carried the claim**,
so the correction was aimed at a file that was right the whole time.

**Documents get swept. Briefs do not.** That asymmetry is the mechanism: a false claim in
`master.html` is at least in a file somebody can sweep, and a false claim in a brief propagates by
being read, into the next brief, with no surface for an instrument to bite. Writing the rule down
does not add an instrument — there isn't one to add — but it converts a habit into an obligation.
It is already what happens, which is the argument for recording it rather than against it: EG
caught CT's and EH caught EG's, and a practice nobody has stated survives exactly as long as every
session thinks to do it.

**Past briefs are deliberately not swept.** They are history, the changelog holds them, and the
reports already record every correction that was made. A rule that starts by re-litigating its own
back catalogue spends a batch proving something the record already says.

## A floor is arithmetic, not structure (Batch EH) — 2026-08-31

Batch EA gave the zone-boss award a fallback and chose the hero's own spec draft pool for it, on a
reason it wrote down at the site: **that pool could not itself empty.** A hero carried at most four
earned cards against a pool of ten to thirteen, so the fallback floored at six — twice what an
offer asks for. It was a good reason and it was true when it was written.

**Batch EG deleted both halves of it one batch later, and not on purpose.** The slot cap became a
ladder to ten, so a hero carries seven earned cards rather than four; and a benched card is now
kept, so what a hero *owns* is every card he has ever taken and is bounded by the pool rather than
by the cap. Neither change was about the award. The floor fell to three, and to two for the
Occultist, and the gate that measured it went red — which is the only reason anybody found out.

**So the interesting question is not "what is the next pool down", it is "what kind of claim was
EA's reason".** It was a structural claim: *this pool cannot empty*. Structural claims about a
design are hostage to every other batch, because the terms in them are things other people are
allowed to move. The class-wide pool invites exactly the same claim — six cards per class, shared
across three specs, no hero can hold another spec's picks — and **the invitation should be
refused.** No sibling drains it, which is the true half; but roughly one draft card in four is
class-wide and the seam pays class cards unconditionally once the spec side is dry, so a hero who
takes at every offer drains his spec pool and then this one.

**What actually holds the floor up is arithmetic, and arithmetic is the kind of claim that
survives.** Emptying the chain means *owning* every card in both draft pools — fifteen at the
cheapest spec, twenty at the Pyromancer — and a draft offer pays at most one card. That is a bound
on the number of events in a run, not a property of a container, and it does not quietly become
false when somebody widens a pool. It can be re-derived from the code in one line any time
somebody doubts it, which is the whole difference.

**And the honest version of the ruling is written down rather than the flattering one.** Under a
fully-held loadout no hero can be paid nothing; under a fully-held pool every hero still can. The
third tier deepens the floor from three to eight. It does not remove it, and the day someone writes
that it does, this note is what says otherwise.

## A pick you cannot take back is not a decision (Batch EG) — 2026-08-31

The draft shipped with four draftable slots and a no-return rule on both ends of it: decline a card
and it never comes back, take a card at the cap and the one it replaced never comes back either.
Measured, a run offers each hero roughly nine draft cards plus three boss picks, and **63% of those
offers arrive at a hero who is already full**. So after zone one every offer was the same question —
give up something permanently, or refuse — and the honest answer to that question is usually
*refuse*. **A draft nobody takes cards from is not a draft.**

The two changes answer different halves of it and neither would have been enough alone. **More
slots** is the obvious half: 7 to 10 across a run, which is 4 draftable to 7. But a bigger cap
reached later is still a cap you hit, and the last third of a run would have gone back to
refuse-or-swap. **Free benching** is the half that changes what a pick IS. A card you take and set
aside is still a card you own; you are choosing a loadout, not spending a life. Those are different
decisions and only the second one is interesting to make repeatedly.

**What is deliberately NOT free is the offer.** Declining still burns the cards for the run. That
is what stops the loadout becoming a solved optimisation — the pool is still exactly what you were
dealt, and the interesting question stays *which of these do I want to own*, not *how do I get
everything*.

**Why the ladder is the pouch's shape and not the runes'.** Batch AN deleted the rune slot ladder
because a growth ladder means a run that dies in zone 2 never owns the last slot, and an empty rune
slot is dead weight you cannot fill on demand. Batch CT kept the pouch ladder against the same
objection, on the ground that a pouch slot is filled the moment you reach a merchant — growth
loosens a tradeoff rather than diluting a reward. **An ability slot is the pouch case.** A draft
offer lands at every elite and a boss award at every zone boss, so a slot opened here is filled
almost immediately. It is never dead weight, which is the whole of the rune objection.

**And the protected core stays fixed, which is not a detail.** The talent charter rests on it: *a
talent modifying the spec's PROTECTED CORE is guaranteed and permitted*, and that sentence is worth
83 nodes. If a core could be benched, every talent modifying one would become a bet on the player's
own loadout — which is exactly the class of bet the charter exists to forbid. The core is not
benchable and the rule is the absence of its names from the pool rather than a branch anyone has to
remember.

## A share is not a size (Batch EE) — 2026-08-31

The 3%-of-sync target lasted from BY to EE, and what finally killed it was not that the file kept
breaching it. It was that **the file cleared it, at ED, without a byte being removed** — the
denominator grew instead, and 296 KiB of that growth was a derived instrument file that has nothing
to do with `CLAUDE.md` at all.

That is the whole argument. `CLAUDE.md` is *inside* the sync it was being measured against, so
writing a rule moves the numerator and the denominator together, and committing anything large
moves only the denominator. **A target you can meet by committing an unrelated file is not measuring
the property it names.** The share was never a fact about this file.

What the target was *for* was keeping the guide readable, and that is a size. So the replacement is
a size: a stated ceiling in KiB. **The number is derived rather than picked** — DZ's prune is the
only reading of this file with the narrative gone (210.59 KiB), and the largest single-batch growth
on record is +8.09 KiB, because a ceiling a single batch can breach fires on whoever happens to
write the big batch rather than on the file's condition.

**The procedure is the half that makes it a rule rather than a number.** A ceiling in KiB is a
ceiling on the READ, not on how many rules the project may hold. Splitting caps the read without
capping the rules; pruning caps the rules. That is why the answer at the ceiling is a split, and it
is why both of this file's prunes were the wrong instrument aimed at the right worry — DZ's cost a
whole batch and bought two, and ED's read every candidate and found nothing to cut.

## An instrument's corpus is evidence, and evidence the batch writes is not evidence (Batch EE) — 2026-08-31

ED noticed that a `CLAUDE.md` block changed category between two batches with nobody touching it:
its only quotation had lived in the previous batch's `docs/state.md`, and the next rewrite of that
file dropped the sentence. `state.md` is rewritten from scratch every batch and sits inside the
corpus, so *"is this rule quoted anywhere?"* was partly a question about what the last rewrite
happened to say.

Excluding it is the small half. The interesting half is what the exclusion *moved*: **exactly one
block, and it is the block that states the ruling** — held in the "quoted" category by nothing but
`state.md`'s own paragraph about it.

The general shape is worth more than either. This project has now paid for it four times: EC's
capture-window defect was live inside the census EC used to measure that defect; the sync ratio
holds its own numerator; and two gates already carry `SELF` constants to drop themselves out of
their own sweeps. What ties them together is that **an instrument folded into its own subject
reports a clean tree in exactly the words a clean tree does** — there is no failure to notice,
which is why all four were found by a disagreement rather than by a red.

The test that separates the sound case from the unsound one is short: **is the churning file the
CLAIM, or the EVIDENCE?** `check_de` reading `baselines.json` is fine — that file is the claim being
tested. A census reading `state.md` is not — that file is being offered as evidence about a rule's
life, and it reflects one batch's framing.

## A citation count is not a load-bearing test (Batch ED) — 2026-08-31

EC measured a third of `CLAUDE.md` as never asserted and never quoted since its own batch wrote it,
and the number was correct. The brief read it as "the file is a third unread" and asked for the 42
blocks to be retired. **Reading all of them retired none.**

The gap is between two different questions. *Has anybody cited this rule?* is a fact about
citation. *Would deleting it break something?* is a fact about load. For a rule that works by being
obeyed those come apart completely — nobody quotes the rule they are following, so a
well-obeyed rule and a dead one produce identical evidence under a citation count. Every one of the
43 turned out to be the first kind.

**What made the difference was testing instead of judging.** Reading 43 blocks and forming an
opinion about each is exactly the "a named list cannot audit itself" trap. So the question was made
mechanical: does the SUBJECT of this rule still exist in the tree? That has an answer a script can
give, and it found what reading did not — two blocks naming symbols that had been renamed or
removed, both live rules wearing a dead name. The prune found nothing; the liveness test found two
real repairs.

**And the measurement had a second problem worth recording.** The corpus it searches for quotations
includes `docs/state.md`, which is rewritten from scratch every batch. One block changed category
between EC and ED with nobody touching it: its only quotation had lived in EB's `state.md`, and
EC's own rewrite dropped the sentence. A measure whose corpus contains an every-batch file is
partly measuring the last rewrite.

The arithmetic underneath is the part that settles the recurring argument. Over eighteen prune-free
batches this file grows 4.8 KiB while the sync grows 79.7 KiB — a marginal rate of 6.1%, which is
where the ratio converges if nothing is ever cut. **3% is not a steady state the file drifts from
and can be returned to; it is below the growth law, and the only thing that reaches it is a prune,
about every eight batches, forever.** That is worth knowing before a fourth batch is spent
rediscovering that there is nothing dead to cut.

## Two instruments, one analysis (Batch ED) — 2026-08-31

The manifest of pinned literals had an obvious failure mode before it was written, and it is the
one this project has paid for four times: a file that describes the day it was written and then
quietly stops being true. A manifest nothing checks is a comment about the tree.

What keeps this one honest is a split. Working out *which* file a literal is pinned into is real
analysis — holders cross function boundaries as parameters, `test_batch_bl` reads `battle.gd` in
one function and asserts on it 536 lines away in another — so that lives in one committed generator
and nowhere else. But *checking* a recorded claim needs none of that: re-read the named file and ask
whether the literal is still there. The gate does only the second thing. **It cannot drift from the
generator because it re-derives nothing the generator decided.**

The direction that nearly went wrong was the enforcement half. The first design demanded that every
literal in a locator call anywhere in the tree have a manifest entry — 663 of 1646 would have needed
an exemption, because most of those literals are tested against ability descriptions and log lines
rather than files. A rule needing 663 exemptions is a rule aimed at the wrong thing, and DW's note
about exemption counts measuring a fingerprint's sharpness applies exactly. Scoping the demand to
holders bound to a real file brought it to zero exemptions.

**The other lesson is that the census EC took was short by ninety-nine and nothing could have told
it so.** The extractor captured a fixed window after each match, and `finditer` resumes at the end
of what it matched, so the second half of every `contains(A) and contains(B)` was swallowed. It is
the same conjunction blindness EC had just fixed in the document sweep, still open in the source
census EC used to measure the problem. No error, no failure — just a total that looked plausible,
got quoted into a brief, and was wrong.

## An instrument's territory is a claim (Batch EC) — 2026-08-31

The needle sweep had a bug that no measurement of it could find. Every previous audit counted
LITERALS, and the literal count was right both before and after: 125 members either way. What was
wrong was the BOUNDARY between them.

The instrument bucketed all the literals in one statement together and asked whether *any* of them
was present. That is the right question for `contains(A) or contains(B)` and the wrong one for
`contains(A) and contains(B)` — and it was asking it of both. The half that was supposed to tell
them apart looked for an `or` at the top level of the statement, and **every assertion in this tree
is wrapped in `ok(...)`**, so the operator is one bracket in and the scan found none in 82 files.
The splitter had never fired. Not once.

**What makes this worth writing down is that fixing it in the obvious direction would have been
worse than leaving it.** Ten statements in the tree are conjunctions and nine are alternations. Six
of those nine have a member that is legitimately absent — an HTML entity beside its unicode
character, an upper-case heading beside its title-case twin. Treat every group as a conjunction and
six perfectly correct checks go red on the first run. **A false alarm is how an instrument gets
switched off**, and this project has already declined to gate a sweep for exactly that reason.

So the repair is not "be stricter". It is: *evaluate the group the way its operator joins it*, and
prove you can tell the two apart before you judge anything. `check_ec` §3 does that on hand-built
input, in both directions, every run.

---

**The second finding is the shape of the first, one level up.** EB reworded a comment inside
`battle.gd`. The needle verifier, the literal-flip sweep, the comment-stripped diff and a 39-target
subset battery all read green, and the full battery took a suite red — because a suite pins a
literal *inside that comment*, and every document instrument watches the four tracked documents
only.

That population had never been counted. It is **917** assertions pinning a literal into `.gd`
source, against **194** into the documents. The instruments were watching the smaller half.

The honest version of a green sweep is therefore not "nothing is broken" but "nothing is broken
**inside this haystack**" — and the haystack is a claim like any other. Whether to extend the
instruments, to keep a manifest, or to forbid source pins outright is a real decision with real
costs on all three sides, so EC measures it and leaves it. The cheapest option to run is also the
one that invalidates 917 existing pins, which is the kind of trade nobody should make as a side
effect of a batch about something else.

---

**And a note on the 3% target, which is measured here and ruled on nowhere.** `CLAUDE.md` grows
whenever a batch earns a standing rule, which is most batches. Three batches in a row have moved
the ratio, and the last prune took a whole batch of its own. That is not a target being missed; it
is a target that cannot be held by a file with that growth law.

The number that decides what to do about it is not the ratio — it is how much of the file is dead
weight. **33.8% of it is neither asserted by any suite nor quoted anywhere else in the repo since
the batch that wrote it**, and only 4.3 points of that is recent enough to be explained by "not yet
read". A rule nobody has quoted may still be load-bearing; plenty of rules work by being obeyed.
But a third of the file being unreferenced is the difference between a dense file that should keep
its target and a bloated one that needs a different rule, and the designer should get to decide
which with the number in front of them.

## Six instances is not a trap, it is a construction rule (Batch DX) — 2026-08-29

`check_dv` §4 asserted `live_span == 16` against a changelog that gains an entry every batch. DV's
own acceptance was the only run that could ever satisfy it, and **DW's own entry is what broke it.**
That is the sixth time this project has shipped an equality against a collection that grows — the
shape that turned five suites red at once at CJ.

The reason it kept recurring is that **each instance looked like a local mistake.** A hardcoded
batch stamp, a pinned population, a changelog span: each was repaired in place, each repair was
correct, and none of them was written down as a *kind* of mistake. So the rule is the batch:

> Never assert an equality against a collection that grows. Assert a floor, or assert a property.

**The harm is not the failing. It is the failing's disguise.** A red that means *a batch did its
job* is indistinguishable from a red that means *something was deleted*, and the reader has to
re-derive which. A floor's failure has exactly one meaning.

**AND THE FIRST SWEEP IS WHERE THE RULE FINDS OUT HOW BIG IT IS.** DX expected the changelog span
and a handful of siblings. The sweep found **thirty-one equalities across twelve files pinning one
number** — the draft total — with `>=` nowhere in any of them. DO, DR and DS each authored cards and
each hand-bumped a dozen files to keep the tree green. Nobody had recorded that as a cost, because
each batch paid it once and it looked like bookkeeping.

**THE RULE CORRECTED ITSELF ON ITS OWN SWEEP, AND THAT IS THE PART WORTH KEEPING.** Applied
literally it would have deleted five working instruments — `check_di`'s `CALL_SITES` equality among
them, which caught DP silently deleting an `_apply_status` site and is precisely what that equality
is for. So the rule grew an exemption with a name and a two-question test: **a staleness tripwire is
a single site whose failure message says the ground moved and names what to re-derive.** One is an
instrument; thirty copies of one is a tax. The surviving equality lives beside
`test_batch_cd.PER_SPEC_DEPTH`, the table a new card has to move anyway, so tripping it costs one
edit instead of twelve.

**A tripwire that cannot say what moved is not one.** That same assertion's message read
`"the draft stands at %d of %d" % [DRAFT_TARGET, DRAFT_TARGET]` — the target printed twice. The one
check left to announce a moved draft would have reported *149 of 149* while the draft stood at 150.
The second-copy-of-a-count defect, sitting inside the instrument written to catch drift.

## Only readings find a flake; no sweep of the source can (Batch DX) — 2026-08-29

The brief asked whether `test_batch_at` §1 is the last unseeded flake in the project. It is — and
**the sweep that would establish it does not exist**, which is the more useful answer.

A source sweep fails in both directions. **Twenty suites and gates make unseeded random draws and
are perfectly stable** — `bk` and `an` generate whole maps — so `seed()`-count is not evidence of a
flake. And **`test_batch_at` calls no RNG function at all**: its one `seed()` is downstream of the
check that flakes, and the noise is `battle.gd`'s `randf_range(0.9, 1.1)` in the strike loop, which
nothing in the suite tree can see. The instrument that answers the question is the readings, and
they live in `baselines.json` — three rows carry a flake field, and after this batch two of the
three are seeded and closed.

**And a flake's recorded character is worth re-measuring before it is repaired.** DW recorded the
harness flake as an `event` miss at roughly 3%, off one observation. Over 400 walks the type that
actually reached zero was **`blacksmith`**, with `merchant` and `event` each within one of it, at
well under 1%. Three of the six node types are at risk, not the one that happened to fail — and a
repair aimed at the recorded symptom rather than the measured population is how a flake comes back.

## A rule that matches source text can only see one shape of violation (Batch DW) — 2026-08-29

`check_da` §3 was authored at Batch DA to catch a gate that hand-rolls the ability corpus instead of
calling `Classes.ability_corpus()`. `test_batch_cp._corpus()` is a hand-rolled ability corpus. The
two existed side by side for their whole lives and the gate read **37/0** on every battery run in
between. DV found the walk by accident, while auditing something else.

DV's diagnosis was that the fingerprint had two holes — the wrong **population** (it swept
`check_*.gd` only) and the wrong **calling convention** (it matched the pool accessors where that
walk read the constants). Both were real. **But there was a third, and it was the one that mattered
most: the fingerprint assumed that a corpus walk touches the draft pools at all.**

> `check_cl_resolver._every_ability()` is a corpus walk **in a gate** — inside the population
> `check_da` had been sweeping since DA — and it reads only `Classes.kit()` and
> `Classes.spec_abilities()`. **It reached 43 of 227.** No widening of the population would ever
> have found it, because it was never outside the population.

**The lesson is not "widen the fingerprint".** It is that a fingerprint encodes a guess about what
the violation looks like, and the guess is invisible from inside the rule. Patching the two holes
you were told about leaves the third. The way to find it is to go back to what the rule is *about* —
"is this function answering the question `ability_corpus()` exists to answer?" — and re-derive the
fingerprint from that.

**And the sharpness of a fingerprint is measurable: count the exemptions it needs.** The obvious
widening — union every mark, sweep every file — accuses **sixteen** files. Sixteen exemptions is not
a rule; it is a rule with a list of the places it has agreed not to look, and **an exemption granted
to a genuine violation is worse than the violation it covers**, because the violation is at least
visible. Sharpening the question until the catches are real took it to three catches and one
exemption:

> A function that **RETURNS** a collection built out of two or more of the game's ability-source
> families is answering *"what abilities exist?"*. A function that reads a pool and **asserts** on
> it returns void, and is not.

The return type is doing the discriminating, and that is not a trick — it is the actual difference
between enumerating and asserting.

**Two smaller things fall out of it, both about how this failure hides.** First, the cost was never
a red: a fingerprint with a hole does not fail slowly or loudly, it **passes**, and seventeen quiet
readings of 37/0 said nothing at all. Proved on demand — with the smallest walk restored, moving the
family threshold from `2` to `3` returns the gate to a clean 39/0 with a 43-of-227 walk sitting in
the tree.

Second, **a green equality over a short walk reads exactly like a green equality.** `test_batch_cp`
§3 pinned its literal-digit population as `== ["Shatter"]` and the real figure is eight; the
biconditional beside it pinned six where the truth is eight. Neither was a lie and neither could
have known. The repair is not just repointing the walk — it is that `check_dw` now **re-derives both
populations live and asserts the suite's named table equals them**, because a named population is
only useful for as long as it is still the real one.

## A dead player card and a dead enemy debuff are not the same defect (Batch DU) — 2026-08-29

DK found Empower attaching perfectly to a companion, hanging a chip, and moving no number. It ruled
the CARD's text narrow rather than teaching `_companion_hit` to read it, and the reason it gave was
right: **widening a damage loop moves a balance number, which is the designer's call and not a
repair.** DT then measured seven more statuses doing exactly the same thing, all at ratio 1.0000.

**DU widened the loop for two of them, and the difference is not size and not confidence.**

> A player effect that lands and pays nothing **costs the player a card**.
> An ENEMY effect that lands and pays nothing **costs the player nothing** — it is a malus they are
> escaping while the chip says otherwise.

The first is a dead card, and narrowing the words fixes it honestly. The second is an exploit, and
narrowing the words does not fix anything at all: you would be writing down that the enemy's debuff
is not supposed to work. **Two enemy abilities land Cripple, an enemy aims at the whole hero side
including the companion, and a crippled companion bit at full strength.** That is the whole
argument, and it is why the same evidence produced opposite decisions two batches apart.

**The corollary is the part worth keeping.** The test is not "does this effect reach the loop" — it
is **who is being paid when it fails**. Applied to the other 76 misses the answer comes back the
other way at once: they are terms a companion cannot receive at all, and a general widening would
hang visible chips on it that change nothing. **A promise that reads as working is worse than a
promise that is visibly absent**, which is the same reason DK's ruling was correct on its own case.

## An enumeration everything is built on is worth more than the thing it enumerates (Batch DU) — 2026-08-29

DA §3 ruled that `Classes.ability_corpus()` is the one authorized walk and made a gate fingerprint
anything hand-rolled. That was the right ruling and it had an unbudgeted cost nobody priced:
**every criterion in the project now inherits whatever that one walk cannot see.**

What it could not see was four live basic attacks. `apply_kit_overrides` replaces `abilities[0]`
for the four mage specs at spawn; none of the four replacements sits in a pool, so the walk read
the class kit unoverridden and came back holding **Magic Bolt, which is nobody's live basic
attack.** Nothing was wrong at runtime. Fifteen gates were quietly measuring a corpus with a hole
in it, and the recorded figure the hole produced — *"twelve cooldown-zero abilities in the
protected cores"* — is twelve INSTANCES and seven distinct names.

**The result of re-running every criterion through the fixed walk is that almost nothing moved, and
that is the finding rather than an anticlimax.** The four are basic attacks: they run a timing bar
(correctly), they are not pure buffs, they are not shields, and they carry no cooldown. **The value
was never going to be in what the correction changed** — it is that the sweeps can now be believed,
and that the one thing that DID surface was a text-standard overrun no width sweep had ever been
able to reach.

**And the lesson generalises past this walk.** A shared enumeration is a single point of
correctness for everything downstream of it, so the cost of a blind spot in it is not one defect —
it is one defect times the number of consumers, **all of which report green.** The place to look
for the next one is the same place this was: a piece of state built at RUNTIME that the authored
data does not carry.

## A price paid in tempo is still a price (Batch DT) — 2026-08-29

Pyroblast is the last cooldown-zero card in the draft, and the obvious move is to do to it what DR
did to Lunge: 0 → 3, on the reasoning that **at the end of a talent lane the price was the node,
and in a pool there is no price.** The provenance is identical — both were talent grants DO moved
wholesale into `SPEC_DRAFT_POOLS`, and both walked in still carrying the cooldown a gated lane-end
ability never needed.

**The reasoning does not transfer, and the measurement is what says so.** Lunge cost 25 mana of a
100 bar at 3.5 delay: ordinary on both axes, so "in a pool there is no price" was literally true of
it. Pyroblast costs **45 mana at 6.0 delay**, and derived across the whole 223-ability corpus those
are not ordinary numbers — **6.0 is the longest delay in the project, with nothing above it**, and
**45 is the second-highest cost in the game.** The only ability that costs more is Death Ray at 55,
and Death Ray carries a cooldown of 3. So the two heaviest casts in the game sit side by side and
exactly one of them is repeatable.

**A cooldown is not the only rate limiter, and this project has three.** Mana gates how many casts
a bar buys — two, here, with ten to spare. Delay gates how soon the caster acts again, and
cooldowns tick *in the unit's own turns*, so a 6.0-delay cast has already spent three basic
attacks' worth of tempo before any cooldown would begin counting. What a cooldown of 3 would add on
top is three further turns of his own between casts, each of them a real action he would rather
have spent on Pyroblast — call it halving its frequency, on a card whose whole identity is the one
enormous slow blow.

**The general form, and the reason this is a note rather than a ruling:** *repeatable* and *unpriced*
are not the same property, and DQ's finding measured the first. A card can be the only repeatable
thing in the draft and still be the most expensive thing in the draft. **Whether the delay and the
mana are the right two prices, or whether a third is owed, is a design question about how much a
Pyromancer should be able to lean on one button — and that is the designer's call, not a batch's.**
The options and the full derivation are in `docs/reports/DT.md` §2. Nothing was authored.

## The second damage path reads none of the first one's multipliers, and the list is long (Batch DT) — 2026-08-29

DK found that Empower attaches to a companion perfectly and pays it nothing, because a beast's
blows resolve through `_companion_hit` and that function reads none of the hero strike loop's
multiplier block. It ruled Empower to *text* rather than teaching the read, precisely because
teaching it would have been a magnitude change on beast damage.

**Empower was not the only term, and it was not close.** The attacker-side block runs 84
`raw`-mutation sites. `_companion_hit` reads **three** of them.

What makes the list less alarming than the count is that most of the misses are unreachable **by
shape rather than by oversight**, and the shape is in the signature: `_companion_hit` takes a
*float*, not an `Ability`. Every term keyed on a card — a `display_name`, a `dmg_type`, a
`special`, the grade multiplier — cannot apply to a blow that has no card behind it. A beast also
carries no `passive_id` and no talent ranks at all, which removes most of the rest.

**What is left is the honest finding: a small set of terms a beast can genuinely wear today, all of
which pay nothing.** Two of them arrive through doors nobody was watching — an enemy's Cripple,
because enemies target `_hero_side()` and that holds the beast; and Chilled, because the Hoarfrost
battle modifier stamps a summoned companion on purpose. **A Crippled beast bites at full strength.**
Measured at ratio 1.0000 over 40 seeded blows, which is DK's number exactly.

**These are DK's ruling repeating, not a bug found.** Whether a beast *should* feel a Cripple is a
design question with a real answer either way — a companion is an extension of the hunter's action,
and a malus that lands on it and does nothing is a promise the chip makes and the arithmetic
refuses. **Reported and not fixed, because every one of them is a magnitude change on beast damage
and that is new play.** The full enumeration is in `docs/reports/DT.md` §4.

## An absence is a measurement, and nobody measures the thing they already believe (Batch DS) — 2026-08-29

DR's brief was wrong about an axis being *exclusive*. DS's brief was wrong about one being
*missing* — and the second mistake is the more dangerous of the two, because an exclusivity claim
invites you to go looking for a second owner while an absence claim invites you to go build the
thing.

The sentence was *"the Hunter class has no Break generation anywhere, and a bear breaking armour is
the most natural source in the game."* The second clause is good design; the first is false by a
distance. **Twelve of the thirty Hunter draft cards generate Break.** The Beastmaster's own Unleash
lands it behind the companion's strike, and the Sharpshooter's Fault Line is a *dedicated* Break
card that the draft audit scores as one of his five distinct decisions. Had the card been authored
as briefed, it would have been a second copy of a clause already sitting in its own pool — the
thing BD §4 forbids — and it would have been authored on the strength of a sentence nobody checked.

**What made it invisible is that the field is not called what the mechanic is called.** `pressure`
IS Break. A card generates Break without its description ever using the word: Twin Hunt says
nothing about it and carries 12, Calibrating Shot says nothing and carries 8. So a careful reading
of all thirty *descriptions* — which is what a brief is written from — returns the wrong answer
confidently. The only reading that works is a sweep of the data.

**And the diagnosis underneath the wrong remedy was right, which is what makes this worth
recording rather than just correcting.** Nine effect axes were genuinely absent from all
twenty-four Hunter spec cards: HEAL, SHIELD, all three MIT- axes, AMP-TEAM, RESOURCE, STRIP, DOT,
METER-MOVE. The brief named three of them and then spent its sixth card on the one axis the class
was already well supplied with. **A correct diagnosis does not make the prescription correct** —
which is DI's lesson from the other direction, where the finding was right and the fix would have
opened a second hole.

The rule that came out of it is a mirror of DR's and lives beside it: *before declaring an axis
absent from a class, derive it — from the data, not from the prose.* The two together are one
rule with two faces. **An axis claim in either direction is a population question, and a
population question is answered by counting.**

## A single implementation reads like a single owner, and is not one (Batch DR) — 2026-08-28

The brief for this batch said cooldown manipulation belonged to the Swordmaster, and gave a good
reason: *"Answering Steel and Battle Poise are the only cards in the game that do it, both through
`_tick_cooldowns`, which BQ made the one implementation."* Both halves of that sentence are true.
The conclusion does not follow, and it took thirty seconds of `grep` to find out — `_tick_cooldowns`
has seven callers, one of them a Mage class-wide draft card whose own comment names tempo as its
axis, and another the Devout's protected core.

**The mistake is worth naming because it is structural rather than careless.** BQ's consolidation
is exactly the right engineering: four hand-written copies of "walk the dictionary and decrement"
became one function, and every later effect that wanted the behaviour reached for it. That is what
made the axis *legible* — and legibility is what made it look owned. **A one-door helper collects
its callers from everywhere, so the door being singular says nothing at all about who walks
through it.** The rule now in `CLAUDE.md` is one line: before declaring an axis exclusive, derive
the population that touches it. Not the implementations — the callers.

**The distinction the batch actually needed was a different one, and separating it is what made
the rest of the work decidable.** Two things were both being called "axis": the spec's own
currency (stances, Loyalty, Faith, Burn — exclusive by construction, one per spec) and the effect
type (area damage, control, mitigation, Break — shared, deliberately). Once those are two words,
the Swordmaster's problem states itself. His engine is as strong as any in the game and his pool
made four decisions across ten cards, because *depth of engine is not breadth of pool*, and a draft
offer only ever asks about the second. **Adding area damage to a Swordmaster does not make him less
of a Swordmaster; the stance still gates everything.** That sentence is the whole licence for §4,
and without the engine/axis split it reads like dilution.

## A suspension is a promise with an expiry date nobody wrote down (Batch DR) — 2026-08-28

`classes.gd` has carried, for several batches, a comment suspending the standing rule that no
ability may be a strictly better version of another in the same pool. It was honest work: it named
the dominated card, named the domination, and gave two specific reasons the exception was
acceptable — the two cards were acquired through different channels, and the weaker one had a
Perfect the stronger could not buy.

Both reasons were then removed by batches that had no cause to look at that card. DO made the
stronger card draftable, which killed the channel argument. CR took the Perfect off, and a suite
now asserts its absence. Neither batch was wrong on its own terms. **Nothing pointed back at the
comment, so it stood — and it stood as a live decision rather than as a defect, which is exactly
the problem.** An undocumented exception gets found by the next audit. A documented one gets
believed.

**The shape to sweep for is "strictly worse, but acceptable because X and Y".** It is the same
species as a stale denominator, and the same species as `_hold_freeze`'s header, which this batch
found three hundred lines away while removing the card: it said three callers when a later batch
had made it four, and named an argument no caller had passed in two batches. Neither was findable
from the other. **The repair is not to update the justification. It is to notice that when the
reasons are dead the exception is dead**, and this batch deleted both the comment and the card.

**And there is a trap inside the trap, which a negative control caught.** The batch's own prose
records the retirement, and prose recording a removal necessarily *names the thing removed* — so an
absence check reads the record as the removal not having happened. The gate strips comments before
it looks, and the control was run from both sides: the name put back as a comment leaves it green,
the same name put back in code turns it red. **A gate that cannot tell a record from a relapse is
not a gate.**

## A gate that buys nothing is a domination waiting to be measured (Batch DR) — 2026-08-28

Battle Poise required the Defensive guard. Answering Steel required nothing, cost less, lasted
half again as long, paid the same cooldown tick from the same constant, and added two clauses
Battle Poise had not got. The audit called it a subset and it was right, but the interesting part
is not the arithmetic — it is that the two cards were authored deliberately as *stacking partners*,
and the comment saying so is still true. A single parry held under both does take two turns off
everything he holds.

**The author asked whether the two combine and never asked which of the two you take.** Those are
different questions, and a three-card offer only ever asks the second. The stacking argument only
starts paying after the domination has already decided the pick.

**The repair was not a retune, because the defect was not a number.** The stance requirement was
pure cost with nothing bought by it — and a requirement that buys nothing is a domination waiting
for someone to measure it, whatever the numbers happen to be that week. So the guard buys
something: once a turn, a parry lets him change stance without spending an action, which is a
clause Answering Steel structurally cannot have, because it has no requirement to reward.

**Three things about the implementation are worth keeping.** It is the pivot and not the ability —
Guard Change's own Break damage, and the talent that turns that into forty points against every
enemy, stay on the card they are printed on, or a Defensive build parrying twice a turn lands
eighty free Break across the field every turn and the clause is a different card entirely. It asks
the existing door rather than deciding for itself, so Formless refusing the pivot and the
cooldown being respected are the same one call rather than two rules that will eventually
disagree. And it is not free of consequence: the pivot throws away Discipline's accumulation, like
every other call to the one pivot, so a Discipline build wants it refused and gets that by not
holding the card. **Written down at the site, because the batch that discovers it by accident will
read it as a bug.**

## Closing a bet can open one, and the ledger has to say so (Batch DO) — 2026-08-27

The charter is one sentence and it reads as an obvious tidy-up: a talent may not grant an ability,
and may not depend on one the hero might never receive. Talents are chosen before the run knowing
nothing. Twenty-two nodes broke it. Move their cards into the draft, re-author the cells to modify
something the hero owns in every run, and the layer is clean.

It is clean. `check_do` §1 reads 324 nodes, 0 granting, 0 naming a drawn ability. But the thing
worth writing down is what the move did on its way there, because it was not visible from the
brief and it will happen again to whoever takes the Occultist's Madness lane next.

**A dependency's category is not a property of the node. It is a property of where the thing it
names lives.** `oc_permanent` says *"Psychosis, Bewitchment and Hysteria the Occultist applies
never expire."* Before this batch that was a **tree-internal** dependency — Psychosis came from
`oc_mind_flay`, three rows up in its own lane, and Hysteria from `oc_hysteria` at the top of it.
The charter permits that explicitly, and for a good reason: a cross-row dependency bets on a node
the player **chooses**, not on a card they are **dealt**. Two nodes in one lane arguing with each
other is a build.

Moving Mind Flay and Mass Hysteria into the draft did not touch `oc_permanent`. It did not touch
`oc_spread`, `oc_whispers` or `oc_delirium` either. All four went from permitted to forbidden
without a character of their text changing, because **the only two appliers of Psychosis and
Hysteria in the entire game stopped being reachable without a draw.** Six node/status pairs, made
by an edit somewhere else.

That is the shape: **a charter violation can be created by fixing a different one**, and the
instrument that finds ability-name bets cannot see it, because these nodes name a *status*, not an
ability. `sm_precision` is the same species and the brief had already found it by reading — and
it, too, got worse rather than better here. It read Dazed, Crippled and Exposed; the Swordmaster
guarantees none of the three, and the last non-drawn source of the other two was `sm_lunge`, which
left the tree **in this batch**. The brief's guess that "cutting Dazed may be the whole repair" was
right when it was written and wrong by the time the repair was made.

**So the rule is: after moving anything out of a tree, re-run the sweep, and sweep for statuses as
well as for names.** `check_do` §4 does it on every battery and prints the whole list rather than
asserting a number, because the number is the thing that moves.

The second note is smaller and is about restraint. The brief said *"report the list; rule on
nothing"* for the status sweep, and six of the twelve pairs are this batch's own fault. The
temptation to fix what you just broke is strong and it is usually right. It is not right here:
re-pointing four Madness-lane nodes off Psychosis and onto Bewitchment is a re-author of a lane's
whole subject, and that is a design decision with a designer attached to it. **A cost you created
and named is a decision waiting to be made. A cost you created and quietly repaired is a decision
you made on someone else's behalf.** The six are in the open queue, labelled as DO's.

## A check that cannot fail is not a check you still have (Batch DG) — 2026-08-22

Two of the ten reds DG closed were the game being wrong, and both were one word of prose. The other
eight were not about the game at all. They were checks that had lost their subject.

That is the distinction this batch turned out to be about, and it cuts two ways that look opposite
and are the same thing.

**Six of them could not pass.** They pinned a list in `CLAUDE.md` that CW's split removed — and the
rule that list described had been retired to a bare `pass` by Batch AI, long before. So the six had
no true answer available to them. They were deleted. That breaks a standing rule this project takes
seriously, "never delete an assertion", and the reason it survives the exception is that the rule
was written to stop a *live* question being silenced. A question about something that does not
exist is not a live question. It cannot pass, it cannot fail in a way that means anything, and there
is nothing to repoint it at. Keeping it red is not evidence of anything; it is a red that the next
real red gets to hide behind — which is precisely what DF spent a whole batch undoing.

**And one of them could not fail.** `test_batch_cd` sliced `CLAUDE.md` from an anchor and stopped at
the next standing heading, searching for three hashes in a file that uses two. The search failed
every time it ran, the guard fell through, and the slice quietly ran to end of file — twice the
intended reach. Every assertion under it went on passing, because the sentence it was looking for
happened to live inside the true block as well. Nothing was ever red. The check had stopped asking
its question and the only symptom was silence.

Those two are the same defect wearing opposite colours: **an assertion whose outcome no longer
depends on the thing it was written to watch.** One announces itself constantly and means nothing;
the other says nothing and means nothing. The second is worse, and it was found in the suite whose
entire job is finding checks that cannot fail — which is the real lesson, because it means the
hygiene suite had no hygiene check pointed at itself.

The repair is the general answer rather than the specific one: the guard now asserts that it
*resolved*. A fall-through is only silent while nothing asks. That is one extra check, and it makes
an anchor that stops matching a red instead of a quiet widening — which is the only reason anyone
would ever find out.

There is a smaller note underneath all of it about counting. One `CLAUDE.md` block stated the
draft's size twice, forty-nine lines apart, with different answers, and had done for many batches.
Grepping for other copies found three more, one of them in the header of the very file the count is
derived from. **A number written into prose is a number nobody re-derives.** The project already
knew this — "a second copy of a number is this project's oldest recurring defect" is written into
`baselines.json` itself — and it still had five live copies of one figure. Knowing the rule and
holding the copies are apparently not the same skill.

## A red that sits among stale reds is invisible (Batch DF) — 2026-08-22

Forty-seven assertions had been failing for five batches. Every batch since DB knew the number,
carried it in `docs/state.md`, and moved on — correctly, each time: DD and DE were consolidation
batches and the standing instruction was that each of the 47 needed a ruling on what it should ask
INSTEAD. Nobody was being careless. The pile was deliberate.

**The pile was also the hiding place.** Sorting it turned up one assertion that was not stale at
all: `test_batch_bj` §2 asserts that Consecrated Ground's card reads "kindled 1 Faith", and the card
reads "kindled 2" against a constant that pays 1. The check was right. It had been right, and red,
and saying so, since Batch DA — through DB, DC, DD and DE.

The mechanism is worth naming because it is not a mistake anyone made. **A failing check
communicates by failing.** That is its entire vocabulary. Put it in a set of 47 other failing checks
that are all known to be stale, and the signal it emits is identical to the noise around it — so the
one honest red in the pile is not merely overlooked, it is *unable to speak*. The batch that
declared the other 46 stale did not need to be wrong about any of them for this to happen. It only
needed to be right about them collectively and never ask individually.

`baselines.json` was DE's answer to a near neighbour of this: a red suite at its recorded count is
not news, and a red suite that MOVES is. That closes the case where a NEW failure arrives underneath
an old one. It does not close this one, because here nothing moved — the count was 1 at DA and 1 at
DE, faithfully recorded, correct in every document, and wrong about what it meant.

**What actually closes it is the sort.** Not the repair — the sort. Bucketing all 47 before touching
any of them is what forced the question "is this one stale?" to be asked forty-seven separate times
instead of once, and the answer differed on two of them. The brief that commissioned this batch said
so in advance and was right: *if a failure's bucket is not obvious, it is bucket 2 or 3, and the cost
of misfiling a WRONG as a STALE is that a real bug gets a green check written over it.* Had the 37
been repaired without sorting, `bj` would have been repaired too — its assertion rewritten to match
the card — and the game would have gone on paying half what it promises, with a green check over it
and the evidence gone.

There is a second-order lesson about *why* the Consecrated Ground defect existed at all, and it is
the more transferable half. CZ raised `FAITH_PER_GROUND_TURN` from 1 to 2 and moved the card's text
with it, correctly, in the same commit. DA reverted the constant and did not move the text back.
**A revert is not the inverse of a change** — a change is written by someone thinking about the
number, and a revert is written by someone thinking about the constant. DC later swept exactly this
defect, found the Devout's `passive_desc` and the `faith` status chip, fixed both, and did not reach
the ability's own card. All three sweeps were competent. None of them was a grep for the *number*,
which is the only search that finds prose: the card says "2 Faith" and never says
`FAITH_PER_GROUND_TURN`.

The same shape appears one layer out in DC's threshold sweep. DC moved `FAITH_RELEASE` 5 → 3 and
repaired 23 assertions across five suites, thoroughly and with the counts published either side.
Eight more sat in `bu` and `ce` the whole time, and they were unreachable by any search DC could
have run: they read `w.faith_peak == 5` and `1 + ELEVATION_STACKS_TEST`. **They are arithmetic
about the threshold rather than references to it.** A constant's blast radius is every assertion
that pins a consequence of it, and the only reliable way to enumerate that radius is to change the
constant and let the failures name themselves — which is what a battery is for, and why an
implement-only batch defers the finding rather than avoiding it.

## An instrument's scope is part of its reading (Batch DD) — 2026-08-21

`test_batch_cd` is the only thing in the project that compares a check count to what it should be.
It exists because two suites once printed counts wrong by 125 and 2,434 checks and nobody saw it
for twelve batches. It is, in other words, the instrument built for the project's signature
failure — and from CD until DD its table held **five suites out of forty-five**.

Nothing about that was hidden. The five were written out in a const at the top of the file, in
alphabetical order, with a comment explaining the floor. Anybody could read it. What nobody did was
ask what the five were a sample *of*.

The cost came due at DC. Five suites were repaired — every Faith threshold assertion in `be`
through `bi`, twenty-three of them — and `cd` did not move by one line. That is not a bug in `cd`;
it is `cd` correctly reporting on the five suites it watches, none of which was one of the five that
changed. But the sentence it produced in the report — *the count-differ is unchanged* — reads
exactly like the sentence a differ over the whole tree would have produced. **A green instrument
over a ninth of the tree is indistinguishable, in prose, from a green instrument over the tree.**

The generalisable part is not "widen the table". It is that **a verification result carries a scope
that the result itself does not state**, and prose drops it every time. "Every count is identical"
means every count *the thing that measured it was looking at*. "Zero throws" means zero throws *in
the 45 things the battery runs*, which is not the 47 files that exist. "The gates all pass" meant,
for ten of the nineteen, that nobody could see their check counts at all.

So the rule this batch is written against: **when a verification says nothing moved, the next
question is what it was watching** — and the answer belongs beside the result, not in the reader's
head. `cd`'s table is forty-five rows now and says in its own comment that they are not the
battery's forty-five: a suite cannot drive itself, so `cd` is missing, and `test_batch_cp` is
present because the battery's own array misses it. Saying "all 45" without saying which 45 is how a
gap survives a headline.

## The noise was the width of the question (Batch DD) — 2026-08-21

`CLAUDE.md` has said for several batches that a bare `<` between two damage rolls is a coin flip
with good odds, and that the fix is to assert a ratio with a margin. `test_batch_at`'s flaky check
*was* a ratio with a margin. So was the second flaky check in the same suite that nobody had
recorded until seeding the first one exposed it.

The arithmetic is what makes it interesting. The first line of the strike block is
`randf_range(0.9, 1.1)`. One blow therefore carries ±10%; a **ratio of two blows carries up to
22%**. The Cannon check's band is 1.35–1.85 around a passive that pays 1.54 — ±20%. The band was
*narrower than the noise it was written to tolerate*, and it failed in two runs of five while its
check count never moved by one, which is exactly the shape a count-diffing rule misreads as a
regression.

The tempting fix is to open the band. It is the wrong one, and the reason is worth writing down:
**the band is not a tolerance, it is the question**. It exists to separate 1.54 — the passive alone
— from 2.46, the passive times the ability term that Batch AU removed. Open it far enough to
swallow ±22% and it stops telling those two apart, at which point the check passes forever and
means nothing. **A margin wide enough to absorb the noise is a margin wide enough to absorb the
bug.**

The fix that keeps the question is to remove the noise instead: seed the same value immediately
before *each blow of the compared pair*, so both draw the identical variance and the only thing
left between them is the eight stacks under test. That is the AK/AL/AR discipline — force
determinism rather than retry until it passes — applied one level down, to the pair rather than to
the suite. And where a check averages a *loop* of pairs, the seed varies per iteration, because
seeding the whole loop to one value would collapse ten measurements into the same measurement ten
times: the averaging is doing real work and pinning it away would be another way of narrowing what
the check asks.

## A passive paid in what the party is trying to prevent will fight every batch that helps (Batch CZ) — 2026-08-21

Blood Frenzy pays the Berserker for health he has already lost. That reads as a clean risk-reward
design and it is one — right up until you notice what it does to the rest of the project. **Every
improvement to party survivability weakens him.** Better healing, better mitigation, better play:
each of them takes away the thing his passive is paid in. CY did not set out to nerf the Berserker;
it made buffs cheaper to hold, the party held more of them, he took less damage, and his own band
got *shallower* in a batch that was aimed at helping him.

**That is not a tuning problem and it does not have a tuning fix.** Any number you pick is a number
the next batch's mitigation buff will erode. The fix has to be structural, and the shape of it is:
give the passive a second term that reads something the party cannot take away.

**Rage spent is that term, and the reason it is the right one is not that it was available — it is
that he controls it.** Every other candidate was some version of "the fight went badly", which is
the same failure one door along. His pool already moves Rage constantly (Blood Offering, Reckless
Abandon, Unslaked, Boil Over), so his own cards start feeding his own passive, which is a coupling
the spec has never had. He spends the resource anyway; now the spending is worth something twice.

**The half of the design that took the most thought was refusing to raise his ceiling.** The
obvious version adds the Rage term on top and the band gets deeper — and that changes what the spec
IS, because "he fights better hurt" stops being the whole story if he can reach the same numbers
without being hurt at all. So the two terms are summed and then clamped at the twentieth step,
which is exactly where the missing-health term already topped out. **The second term makes the band
arrive sooner and can never make it bigger.** A Berserker at death's door gets nothing from it,
which is the correct answer: at that point the identity term is already paying in full.

**The general rule, because this will recur: a passive paid in damage taken inverts against every
improvement to party survivability, so it needs a second term the hero controls.** Faith is the
same family from the other side — it is paid in absorbs, which also require the party to be under
pressure — and it needed the same kind of help for a related reason.

## What a meter measures is not always what the report says it measures (Batch CZ) — 2026-08-21

Four batches have now quoted "Faith reaches a third of the 5 a release needs, so the average fight
ends without a release ever firing." The first half is a real measurement. **The second half is not
what that number says, and nobody noticed for two batches because the two readings agree about
whether the situation is bad.**

The arrival row samples the Devout's own meter. **His Faith holds at the threshold and never
releases, by rule, and has since Batch BH.** So the row has never been able to say anything about
release frequency — it measures how full one non-releasing meter gets. The number that answers the
actual question was printed four lines below it the whole time: `releases/battle`, which read 0.51
to 1.49 on unmodified HEAD. Releases were firing, roughly one a battle.

**The instrument was not wrong. The sentence attached to it was.** That distinction matters because
the repair is different in each case: a wrong instrument gets rebuilt, a wrong sentence gets
rewritten, and rebuilding an instrument mid-comparison throws away every figure you wanted to
compare against. So the row keeps its meaning, the caveat is written beside it in the code, and
both numbers get reported from here rather than one standing in for the other.

**The generalisation worth keeping: when a measurement and its interpretation agree about the
VERDICT, nothing forces anyone to check whether they agree about the SUBJECT.** Faith was
genuinely under-arriving and a release genuinely was too rare, so every consequence drawn from the
mis-reading happened to be sound. It would have kept being sound until somebody tried to fix the
number rather than the mechanism — which is what this batch was, and is why it surfaced here.

## Shortening a bar and filling it faster are different fixes, and the difference is the held half (Batch CZ) — 2026-08-21

Faith's threshold moved from 5 to 3 and both its builders rose. Either change alone would have
raised the release count; the reason both were needed is that they do different things to the
*other* half of the meter.

Faith pays mitigation and damage on the highest count held this battle, and the count caps at the
threshold. **So lowering the threshold lowers the held ceiling too** — the deepest benefit an ally
can carry fell from five stacks to three, which is a real cost paid by every ally at once. Raising
the builders is what buys some of that back: a shorter bar filled faster reaches its (lower) peak
more reliably, so more allies spend more of the fight at the top of it rather than partway up.

**The lane trades depth of hold for frequency of release, deliberately**, and that is a design
statement rather than a tuning outcome. It is worth writing down because the reverse trade is
always available and looks equally reasonable on paper — a taller bar filled slower would make each
stack matter more and each release rarer, which is what the lane already had and what four batches
of measurement said was not working.

**The thing that nearly went wrong: at three Faith per absorbed hit against a threshold of three,
one absorbed hit is a whole release.** A shielded ally never *holds* Faith at all — he fills and
pays out on the same blow. Nothing is lost mechanically, because the peak keeps paying, but the
card stops being a ramp and becomes a per-hit heal, and that is a different card wearing the same
text. It shipped because the brief named both builders, and it is flagged in the code beside the
constant with the measured alternative one character away. **A magnitude that changes what a card
IS should never be a silent consequence of a threshold moving somewhere else.**

## A literal that used to be safe becomes a trap the moment the thing it guards moves (Batch CZ) — 2026-08-21

CY capped pure buffs at 1.0. `up_speed`'s floor was a literal `1.0`. The upgrade was live on
fifty-two abilities the day before and bought nothing at all the day after, and **nothing anywhere
said so** — not a test, not a warning, not a log line. `maxf(1.0 * 0.75, 1.0)` is a perfectly
healthy-looking expression.

CR's rule covers half of this already: *a change to a value is not finished when every site that
computes it is updated; it is finished when every site that QUOTES it is updated.* The other half
is the one this found: **a floor is a quoting site even when it quotes a number nobody thought of
as related.** The floor was not written against the buff cap — the buff cap did not exist when the
floor was written. It became a quote of it retroactively, by collision.

The repair is the same discipline CY used one rung up: write the floor against the cap
(`BUFF_DELAY_CAP * 0.5`) so the ladder moves as one thing. **The more useful half of the repair is
the assertion**, which is general rather than a list: Swift must change the delay of every ability
`upgrade_fits` says it fits. That is true today and stays true whatever a later batch authors,
where a list of fifty-two names would have rotted immediately.

**And `upgrade_fits` had a comment explaining why it never asked.** "Swift is the one that fits
everything — every ability has a delay." True for eight batches, false overnight, and the comment
is what stopped anyone looking. **A justification for not checking something is a thing to re-read
whenever the thing it talks about changes**, and nothing in a diff points at it.

## A shield is setup and a heal is a response, which is why only one of them gets cheaper (Batch CZ) — 2026-08-21

CY capped pure buffs and left six shields and fifteen heals alone, reporting both as rulings owed.
The two look adjacent and they are not, and the line between them is worth stating because it will
be asked again about the next category.

**A shield is played before the blow. A heal answers one that has already landed.** That is the
whole distinction and it decides the tempo question by itself: setup has to be bought speculatively,
out of a fight that lasts three to five turns per hero, and if it costs a full swing it never
returns its price. A heal's turn has already been earned by the thing it is answering — the damage
happened, somebody has to fix it, and no player is weighing "is this worth a turn" the way they
weigh a pre-emptive buff.

**The mechanical criterion that separated them at CY is still correct and is not what decided
this.** A shield is a consumable absorb pool; percentage mitigation for N turns is not one. That
answers *what kind of thing is this*, which is a different question from *what should it cost in
tempo*, and conflating the two is why the shields sat unruled for a batch. So they are capped as
their own population rather than folded into `PURE_BUFFS`: CY's table stays checkable as the thing
CY derived, and there is exactly one function that unions the two for the cap to ask.

**The half that makes it a rule rather than a preference is that the negative half is asserted.**
A gate that only checks "the shields are cheap" would pass just as happily on a build where every
heal in the game had been halved too.

## The cost of a turn is only knowable once you know how many there are (Batch CY) — 2026-08-21

This batch had a rule to apply and a measurement to take, and the measurement is the part worth
keeping. **A fight in this game lasts three to five turns per hero.** Nothing in the project said
so. The sim has printed "Avg rounds/battle" since long before the class draft and it divides hero
actions by three, so it has been describing a three-hero party for as long as the party has had
four members — reading a third high, in a line nobody had reason to distrust.

**Every price in an initiative system is a fraction of a number that was never written down.** A
2.5-delay buff is expensive or cheap depending entirely on whether the fight is four turns or
twelve, and every one of the fifty-two was priced without that denominator being available to the
person pricing it. That is not a mistake anybody made; it is a measurement nobody had. The
generalisable version: **a cost expressed in turns is meaningless until the length of a fight is a
published figure**, and the same is true of durations, cooldowns and every ramp threshold in the
game.

The second finding is the one that changes what should happen next, and it is the one the brief did
not ask for. The four ramp meters were measured against the number each spec is *built* around —
Focus converts at 100, Faith releases at 5, Pack Bond reads ×2 at 5 Loyalty, Blood Frenzy's band
tops out at +40 points. **Two of the four over-shoot and two land at about a third.** Loyalty
reaches 400% of its reference and Focus 131% of its conversion point; Blood Frenzy reaches 31% of
its band and Faith 1.6 of the 5 a release needs.

The split is not random and it is not about tempo. **Loyalty and Focus tick on a timer** — a stack
per hunter turn per beast, Focus on every shot — so they arrive whether or not the fight
cooperates. **Blood Frenzy and Faith are conditional**: one pays for health already lost, the other
for absorbs and consecrated ground. A conditional meter in a four-round fight does not get four
chances, it gets however many chances the fight happens to offer, and the answer measured here is
"about one and a half".

So **the cap is the right fix for the tempo problem and is not, on its own, the fix for the ramp
problem.** Halving a setup cost gives a Devout half a turn back; it does not give him the three and
a half Faith he is short. The reserved option — starting a fight with meter on the clock — was
offered and not taken, and this measurement is the argument that it will be needed. **A rule aimed
at four things where two of them were never broken is worth noticing before the next batch aims a
second rule at the same four.**

The smaller lesson is about corpus enumeration. The Batch CL walk has been copied into three gates
and it misses five abilities, because it enumerates *pools* and a talent can grant an ability that
lives in no pool. One of the five is a pure buff. **A derived population is only as complete as the
enumeration under it, and an enumeration that has been copied three times has been reviewed
zero times** — each copy inherits the gap and adds confidence to it.

## Two words, and a number nobody could disagree with (Batch CV) — 2026-08-20

CU's audit produced fifty-odd findings and CV moved fifty-two node texts, and the interesting
thing is how few *decisions* that took. Six nodes were individually wrong and all six were
settled the same way — the code is right, the text is behind — which is not a judgement call at
all once you have both numbers side by side. Everything else came out of two conventions, and a
convention is the cheapest thing a corpus of 324 hand-written strings can be given.

The first is that a duration is stated as applied. This had been genuinely ambiguous: `4` passed
to `_apply_status` is four calendar turns and three of the bearer's own actions, and both
readings were in the trees, `cr_rime` using both in a single sentence. The argument that settles
it is not about which is more accurate — it is that **the chip is on screen**. It counts down the
raw value, so a node saying 3 while the chip shows 4 contradicts something the player is looking
at right now. The acting-turn reading is a translation, and a translation of your own code is a
second copy that will drift. That is the same reasoning CL used to ban authored parentheticals
and the same reasoning behind `_faith_stack_mult` being one function: **one number, one owner.**

The second is that HERO and ALLY are different words. This one is worth dwelling on because the
sweep found nearly twice what the brief expected — 28 nodes, not 16 — and the extra twelve are
not obscure. They were missed because "does this read site skip companions?" has three different
answers depending on *where* the skip lives. Twenty-three are an explicit
`not h.is_companion` in a `battle.gd` filter, which any grep finds. Two more are the Cleric's
Mercy generator, where the exclusion is in `unit.gd`'s `below_half_cb` gate — a *trigger* that
companions never fire rather than a filter that removes them. Three more are Faith, where
`_gain_faith` refuses companions outright, so a beast cannot hold the stack the node is written
around and the promise is vacuous rather than short. **One question, three mechanisms, and only
the first is greppable.** That is the general shape of why mechanical sweeps under-count, and it
is worth remembering the next time one comes back clean.

The corrections also run the other way, which is the part that makes the vocabulary real rather
than decorative. Four nodes said "party" while their read sites genuinely included companions,
and they now say *ally*. Two words that only ever narrow are one word with extra steps.

Two things were deliberately left alone, and both are the same rule: **a node whose behaviour
looks wrong rather than undocumented goes to the designer.** `sv_hitrun` promises Elusive
"whenever you apply a status" and `_hit_and_run` is called from four sites — narrowing the text
and widening the code are both design answers, and picking one silently is authoring. Battle
Shout is stranger: its loop has no companion filter, so companions *do* hear it, while its own
read-site comment and its chip legend both say they do not. The code and its documentation
disagree about intent, and there is no version of "fix the text" that is not also a ruling on
what the card is for.

The last thing worth recording is that two suites were **pinning the defect**. CQ's finding was
that seventeen suites asserted pre-CN magnitudes — a suite lagging the code. `test_batch_ak`
asserted High Guard's tooltip says "2 turns" and `test_batch_aw` asserted Stalwart renders 50,
and in both cases the code had never agreed. That is the same fault from the other direction: an
assertion written from the text rather than from the read site turns a documentation bug into a
regression test for it. **A check should read the thing that computes, not the thing that
describes.**

## The errors clustered, and the cluster was the finding (Batch CU) — 2026-08-20

The talent audit had been owed since CJ and was framed by its own record as ninety-two separate
problems: ninety-two nodes state a number their payload cannot produce, so ninety-two read sites
have to be opened one at a time. That framing was right about the method and wrong about the
shape of the answer. Almost all ninety-two are correct — the flag payload is an idiom, not a
fault, and the magnitude at the read site matches the text. Six are wrong, and four of the six
were broken by one event.

That event was Batch CN taking the skill-check bar off a hundred and thirteen abilities. When an
ability loses its bar its perfect becomes unreachable, and CQ's fold audit dealt with the
consequence *for the abilities* — the perfect's number became the base, and CQ recorded every
row. What nobody swept was everything else that had quoted those numbers. A talent node that
says "up from the base 30%" is a second copy of a number it does not own, and Divine Shield's
base had moved to 35% in CQ's own table while the talent quoting it stayed at 30. Four more nodes
still advertise a "Perfect:" clause on an ability that has had no bar for two batches.

The general rule this batch is worth stating for: **a change to a value is not finished when
every site that computes it is updated; it is finished when every site that quotes it is
updated.** The quoting sites are in a different file, are prose rather than code, and no test
touches them. CN's change was correct, CQ's accounting of it was thorough, and the aftershock
still landed three batches later in a population neither of them was looking at.

The second finding has the same shape from the other direction. Sixteen nodes promise "every
ally" or "the whole party" and every one of their read sites skips companions. Sixteen
consistent exclusions is not sixteen oversights; it is a house rule that was never written down,
and it was found by asking one mechanical question of all three hundred and twenty-four nodes at
once rather than by reading them. That is the cheap way to close the rest of this audit: the
line-by-line read reached sixty-eight of the three hundred and twenty-four and produced roughly
one finding per ten nodes, which is honest about how much is still unread, and the sweep reached
all of them in one pass.

Nothing was fixed, and that is the point rather than a limitation. CQ examined a hundred and five
changes and altered exactly one, because talent and ability values reach the designer as options.
Six magnitudes corrected on this batch's own judgement would have repeated the fault the batch
was sent to find, and would have destroyed the evidence: after the fix nobody can tell whether
the text or the code was the thing that was right. The one carve-out taken was the brief's own —
a node that cannot be audited without running it may be run — and it earned itself immediately.
No amount of reading `talents.gd` can show that a node's "Perfect:" clause is dead, because the
claim is in the node and the refutation is in `Ability.runs_skill_check()`. `check_cu.gd` asks
the live objects, and four of the six bucket-1 items came out of that one question.

## A ruling stated as a rule, applied to a list (Batch CR) — 2026-08-19

CQ's census found the fold and handed it over. CR is the designer's answer, and the answer has the
same shape as the thing it corrects.

§3 states a rule and states it carefully: **`duration > cooldown`, not `duration >= cooldown`** — a
buff whose duration equals its cooldown still spends an action and its resource every cycle, which
is a real cost, and only slack on top makes the decision disappear. That refinement is right, and it
is a genuine improvement on CQ's `>=` classification. It then names three abilities to revert.

Applied as written, the rule catches thirteen. CQ's own published table is what shows it: its
twenty-two "`>= cd` (already)" rows are not twenty-two abilities that were already permanent — that
label meant the pre-fold value was already at *or* past the cooldown, and for seventeen of them it
was exactly *at* it. Under `>`, "at" is the tradeoff the ruling wants to keep, and the fold pushed
all seventeen past it. Ten of those are self or party buffs, which is §3's own declared scope, and
three of the ten are the three that got reverted.

**So the accepted bucket in §4 is defined by one test and the revert in §3 by a different one, and
the rows fall through the gap.** §4 accepts "the 22 durations already at or past their cooldown
before CN" — that sentence is CQ's `>=` reading, and it swallows the exact rows §3's `>` reading
would revert. Only five of the twenty-two were genuinely past their cooldown before the fold.

The generalisable bit is not "the brief was wrong". It is that **a rule and a list are different
artefacts, and shipping both invites the reader to assume they agree.** The list is what gets
applied; the rule is what gets remembered and cited later. When they disagree, the disagreement is
invisible for exactly as long as nobody recomputes the rule — which, on this project, has been about
one batch. CQ's fold looked local 105 times; this ruling looks complete once. Both need the same
defence: compute the aggregate, put it beside the list, and let the person whose call it is see the
difference before it is spent.

Three of the seven cards this batch touched also make the smaller point that **an orphaned Perfect
is not one question but two.** CN's criterion answered "does this ability still grade?" correctly
every time. It did not answer "and what becomes of the bonus?", and folding was assumed to be the
answer because it is the answer that preserves the most. For Bewitch it granted a free extra enemy
attack that nothing gates; for Flash Freeze and Snare Trap it deleted boss immunity to hard control
across the whole game, because "only on a Perfect" was the gate and the gate was the bar. Neither
is visible as a magnitude. The fix for the second was not to restore the old condition — it is no
longer expressible — but to move the gate onto Broken, a mechanic that already exists and that the
Occultist's whole lane already depends on. **That is better than what it replaced: a bypass earned
through play rather than through timing.**

## A mechanical consequence is still a decision (Batch CQ) — 2026-08-18

CN removed the timing bar from 113 abilities on a criterion that was right, and that left 105
Perfect bonuses with nothing to fire them. Folding each one into its base effect is the obvious
answer, it is what CN did, and at every single one of the 105 sites it is defensible: the bonus
existed, the player can no longer earn it, and deleting it outright would quietly nerf 105 cards.

**The trouble is that the same argument is available 105 times, and nobody ever has to think about
the total.** Each fold is a two-token edit — `X if is_perfect else Y` becomes `X` — and reads as
tidying up after a decision already taken. Nothing in the diff says "this card is now 50% stronger
for the rest of the run". Reviewing the fold card by card, which is the natural way to review it,
is the one way to guarantee you never see the size of it.

What the census showed once it was taken: **40 of the 57 duration folds now meet or exceed the
ability's own cooldown, 18 of them pushed over the line by the fold itself.** A buff whose duration
reaches its cooldown is not a longer buff, it is a *permanent* one — the cooldown has stopped being
a constraint and has become a formality. That is a change in kind, not degree, and it is invisible
in a diff of magnitudes because the magnitude that moved (3 to 4) says nothing about the number it
has to be compared against (a cooldown declared 200 lines away in another file).

The generalisable bit: **the batch that performs a sweeping mechanical change is the one least able
to judge it, because a sweep is exactly the shape that makes each instance look local.** The defence
is not more care per site — care per site is what produced this — it is to compute the aggregate and
put it in front of the person whose call it is. Report all 105, revert only where the fold overwrote
a decision that was actually made (Elevation, where the designer had picked 2 over 3 with a raised
cost eight batches earlier), and leave the rest alone. A batch that "corrects" 105 magnitudes on its
own judgment has repeated the fault it was sent to find.

There is a smaller version of the same lesson in the two abilities whose folded Perfect had never
been implemented at all. Mana Shield promised a cheaper initiative cost and Mass Hysteria a shorter
cooldown; neither handler had ever contained an `is_perfect` branch. **Reading the read site rather
than the tooltip is what separated a real magnitude change from a deleted lie**, and it is why the
audit is worth more than the diff that motivated it — the diff would have shown 105 identical-looking
edits and the read sites showed 103 changes and 2 corrections.

## A guard that names the bots is not a guard against their absence (Batch CQ §1) — 2026-08-18

Four suites hung for five batches, and the reason is a sentence that reads as obviously complete:
`if sim or autoplay`. Those are the two bots. Everything that is not a bot is a player, so the
`else` branch can safely wait for a key press.

Except a hand-driven test suite is neither. It sets `Run.active`, clears `sim`, `autoplay` and
`sim_run` — **deliberately**, because it wants the real battle path rather than the simulated one —
and then it is a third thing the dichotomy never contemplated: a caller that is not a bot and has no
hands. The await it reaches can never complete, and the failure presents as a process sitting at 0%
CPU with its output buffer unflushed, which looks far more like an environment problem than a logic
one.

Two things made it durable. The first is that the previous batch found a *different* await with the
same shape (the orientation cards), fixed it, saw the suites still hang, and correctly reverted —
a right diagnosis of a real defect that happened not to be *this* defect, which is one of the more
expensive things that can happen to an investigation. The second is that the codebase had already
answered the question in a third place: `check_cm_live.gd` set two Profile flags by hand to dodge
the cards. **A workaround in one file is the shape of a bug nobody has named yet** — it is what
knowledge of a trap looks like before someone writes the guard.

The fix is one predicate, `_nobody_can_press()`, read by all three sites, and its third term is
`DisplayServer.get_name() == "headless"`. That term is the honest one: it asks whether there is a
surface to draw on and a device to press with, which is the question the await actually depends on,
rather than enumerating the callers who happen not to have one.

## The brief's own examples failed its own scope limit (Batch CO) — 2026-08-18

The batch named five cards as cases of the bug and then, one section later, set a scope limit that
excludes four of them. That is not a contradiction in the brief; it is the brief being honest that
**a list of symptoms is not a list of things to fix.** Funeral Pyre, Stabilize, Battle Shout and
Reckless Abandon all genuinely lose a snapshot to `max()` — and all four also hand the player
something else on the way through: Mana back from the Burn, Mana and a heal from the vented
Resonance, five Rage, the whole Rage bar spent on a multiplier. Refuse any of them and you have
deleted a resource conversion the player deliberately chose.

The generalisable bit: **when a rule and its motivating examples disagree, the examples are
usually the thing that was observed and the rule is the thing that was reasoned.** The examples got
onto the list because someone noticed the waste, which is a real observation about a real card. The
scope limit got written because someone then asked what refusing would cost, which is a different
question, and only the second question is answerable per card. Deriving the set from the second
question and letting four of the five headline cards fall out of it felt wrong for about ten
minutes and is obviously right afterwards.

**The trap CN warned about was here, twice, and the second one was not the one CN named.** The
first is the known one: `damage: 0` says nothing, because half the corpus works inside a `special`
handler. The second is that `power` is not always a magnitude. Mark of the Hunt, Snare Line, Eye
of the Storm and Vendetta store `heroes.find(attacker)` in the status power — the field is an owner
index there, not a number that can be larger or smaller in any meaningful sense. A rule that
compares "the power the cast would produce" against "the power already held" is arithmetic on a
slot number for those four, and would have refused Mark of the Hunt for hero 0 while allowing it
for hero 2. **A shared field with two meanings is a trap that only springs for the batch that
first tries to reason about the field generically**, and there is no way to find it except by
reading every site.

**The sharpest thing found, and it is recorded rather than fixed.** `add_status` maxes power;
`update_status` *assigns* it. Battle Shout, Stabilize and Eye of the Storm call the second one
with a computed value right after the first, so on those three cards a weaker recast does not
merely fail to improve — it drags the standing buff *down*. That is worse than the bug the batch
was written to fix, and all three are outside the batch's scope because their payload is more than
the status. Widening the scope to reach them would have meant refusing casts that convert
resources, which is the exact failure the scope limit exists to prevent. **Two true things can
both be true and still not belong in the same batch**; the note is here so the next author does
not have to rediscover it from the symptom.

**On reconciling BM's fix rather than assuming it.** The brief said to read `_grant_divine_shield`
before touching it because it "may refuse, refresh, or replace". It does none of those: Layered
Faith pre-adds the standing pool so the max lands on the sum, which makes the recast **additive**.
The general rule therefore never fires on it, the two compose with no special case, and the
bespoke path stays. The instructive part is that the reconciliation ran the *other* way too — the
gate has to read Layered Faith when it computes the power, or the general rule would have refused
casts for the one build that had already solved the problem. **A bespoke fix you are generalising
is also a constraint on the generalisation**, not just a candidate for deletion.

The one that *was* deletable turned up on the way past: Batch BV had already written this exact
rule for Bloodbond alone, as a hand-rolled `has_status` check in the same function. Battle-long,
fixed share, so the general rule refuses it in precisely the same cases. Two rules on one status
is how a status ends up behaving differently from every other for reasons nobody can reconstruct,
so it went.

## The criterion that could not be read off the fields (Batch CN) — 2026-08-18

The brief said the criterion was mechanical rather than categorical, and it was right about the
principle and wrong about where to look. "No damage and no Break damage" run against the ability's
own fields catches 137 of 211 cards — and among them Feint, Guard Change, Kill Command, Savage
Sweep, Precision Strike, Harvest and Call the Wilds, every one of which hits somebody hard.
`damage: 0, pressure: 0` is simply what an ability looks like when its work happens inside a
`special` handler, and roughly half the corpus is built that way. **A mechanical criterion is only
as good as the thing it is mechanically reading**, and the readable surface here was three fields
that stopped describing the game some time around the fortieth card.

The fix was to read what actually resolves — walk the handler's call graph down to its damage and
healing leaves — which is more work and is still mechanical, still checkable, still not a judgment
per card. The general shape: **when a data-level test disagrees with the design intent, the usual
fault is that the data stopped being where the behaviour lives.** Worth asking of any rule the
project writes against `Ability`'s fields.

**One thing the criterion could not decide, and it is the interesting one.** Heals keep their
check because the grade multiplies a heal — but Renewal heals through a status it applies, so at
cast time nothing is healed and no mechanical read can tell it from a buff. Heal, sitting beside
it in the same kit, would have kept its bar while Renewal lost one. That list is authored rather
than derived, and the boundary is honest: "is this ability a heal" turns out to be a question
about the card rather than about the code, and pretending otherwise would have produced a
defensible rule and an incoherent kit.

**And one place obeying the criterion would have deleted a feature in silence.** Reckless Abandon
spends the whole Rage bar for a three-turn multiplier: no damage, no Break damage, caught cleanly.
It is also one of Batch CM's five gated abilities, where a Sloppy loses the cast outright — the
largest thing a grade moves anywhere in the game. **An ability whose Sloppy loses the cast cannot
lose the check that produces the Sloppy.** The criterion was extended rather than excepted, but
the lesson is about the shape of the work: a rule applied across a corpus will meet a case the
rule's author had not met yet, and the batch after the one that introduced it is exactly when that
happens.

## The feature that was already built (Batch CM) — 2026-08-17

Two features landed here and neither needed a mechanism. The gate — a Sloppy check loses the cast
— reads like it wants a refund path: five abilities, each spending something different, one of
them spending a resource that belongs to the *enemy*. Writing "give it back" for Requiem, Unleash
and Boil Over would have meant inventing three answers to a question nobody had asked, because
none of the three takes anything from the caster at all. **The Cancel button had already answered
it.** Cancelling returns to the action bar with nothing spent, *after* a target has been chosen,
which means consumption has always happened downstream of the grade. A gated failure is that same
path with the turn spent instead of returned. The whole implementation is declining to enter the
function where everything is taken.

**The general shape is worth keeping: before building a mechanism for "undo", check whether the
thing was ever done.** The ordering that made this free was not designed for it — it was designed
for a cancel button — and it has been sitting there since long before anyone wanted a gate.

**On what the gate is actually spending.** It costs the turn, and *only* the turn, which sounds
mild until you look at where these abilities sit on the timeline. Death Ray costs 5.0 initiative.
Losing it is not losing a cast, it is losing a cast plus the five ticks of everyone else's turns
that were the price of taking it. **The punishment did not have to be invented either; it is the
initiative system charging its ordinary fee for nothing in return.**

**On the defensive check, and the one number the batch was really for.** The design question was
never whether mitigation on a timing bar is good — it plainly is, and Sloppy being identical to
Good makes it strictly free to attempt. The question was pacing, and pacing is not answerable from
a chair. So it shipped uncapped and measured: **the party's presses go up about a third, but the
Warden's own roughly double**, because the bar lands on the unit already being attacked most. That
distinction is the whole finding. A per-party number would have looked fine and hidden the fact
that one player is now pressing space twice as often as they were, on turns that are not theirs.
**A cap is now a decision about a measurement rather than a guess, which is what "uncapped for the
first pass" was for.**

**And one narrowing worth remembering.** Counters raise no bar. The letter of the brief said every
qualifying incoming attack, and a counter is one — but the offensive bar has never run for a
counter either, and the symmetry is the better rule: **a bar belongs to an action somebody chose to
be in.** Reported rather than assumed, because it is a designer's call and it is one condition.

## The rule that outlived its own deletion (Batch CL) — 2026-08-17

CL's §1 removed the two-tier arithmetic split by removing its premise. The tiers existed because
mid-combat surfaces could not show arithmetic, so formulas were allowed on the draft screen and
banned everywhere else; once a percentage is followed by its computed value, nobody is doing
arithmetic anywhere and the formula can stay visible on every surface. **The brief was explicit
that the standard should be REWRITTEN rather than appended to**, citing BY's "quote only gates 1
and 3", which survived twelve batches because it was left sitting under the rule that replaced
it. CL did rewrite `text-standard.html` §1 — and left the same rule standing in `CLAUDE.md`,
where it survived three more batches until CN went looking for it. **The instruction was
followed on the document it named and not on the copy nobody thought of as a copy.** The general
version: a rule that lives in two places is not superseded until both are edited, and the file
you are editing is never the one that will bite you.

**The other thing CL got right and filed wrong.** §1 predicted the parenthetical would push
hand-wrapped lines past the 44-character ceiling, and told the batch to ship, measure, then fix
only what overflowed rather than pre-emptively rewrapping 936 lines — this project has twice set
a number it had not measured. The measurement came back **zero lines pushed over**, which is the
best possible answer and the reason no rewrap happened. It went into `text-standard.html` §4.8,
where it reads as a note about the standard rather than as the report a batch owed. **A report
filed next to the rule it validates is invisible to anyone asking what the batch did** — the
finding was not missing, it was misfiled, which is harder to notice than missing.

**And the report CL did not produce at all is the one worth having.** §5 asked what a second cast
does, per ability, from the code. Reading the code turns up a single root: `add_status` resolves a
reapplied status as `max(old, new)` on both duration and power. For a constant power that is a
fine answer. For a power that is a **snapshot of live state** it means the cost is paid and the
effect discarded — Stabilize spends the Resonance and keeps the older mitigation, Funeral Pyre
eats the Burn and keeps the older shield. **The tell that this was never a decision is that Batch
BM already found it**, wrote it down in `_grant_divine_shield`, and fixed it for Divine Shield
alone while the Layered Faith talent is held. **A default that one batch had to override at one
call site is a default, not an answer** — and the remaining sites are a design question rather
than a bug to be swept, which is why §5 said report and not fix.

## An audit is a claim, and a claim can be wrong (Batch CK) — 2026-08-17

CJ's report named the draft card's missing numbers as its largest bucket-2 finding and ended the
item with an instruction: render the same computed block the blacksmith card already builds. CK's
brief carried that sentence forward verbatim. **The blacksmith card builds no computed block.** It
renders an upgrade description and an ability description and no computed values at all — thirty
seconds of reading proves it, and neither the audit nor the brief that quoted the audit had spent
those thirty seconds.

**Nothing bad happened, and that is the interesting part.** The instruction's *intent* — one
implementation, not a second copy — was correct, load-bearing, and the whole reason the item
existed. It was carried out. What was wrong was a factual claim inside the instruction, and the
claim was wrong in a direction that made the work look *easier* than it was: "reuse that" instead
of "write the shared one that ought to exist and point two screens at it". **An audit's findings
get re-read and re-quoted for batches afterwards; its incidental assertions travel with them and
nobody re-checks those.** The finding was right. The pointer inside it was decoration, and
decoration is what gets copied.

The practical rule this suggests: **when an audit item ends with "do X, reusing Y", the reuse
target is a claim about the code and wants verifying before the batch starts, not after.** CK's
audit section says so about its own findings — it states, in a coverage block, which of its claims
were traced to a read-site and which were read for sense. That distinction is the useful thing to
inherit from this, more than any single finding.

**A second note, on what "the computed block" turned out to cost.** The reason the draft card shows
a scaling percentage rather than a damage range is not a compromise about the standard — the draft
screen is explicitly allowed arithmetic. It is that **a hero's live Attack is built by a sixty-line
prologue that exists in three copies and in none of them on the map screen.** Building a fourth
would have been a much worse duplication than the one the batch was sent to prevent, so the shared
builder takes an Attack figure as an argument and prints a range when it is given one. **The
interesting decision was not what to show; it was where to put the seam so the better version costs
one argument later instead of a rewrite.**

**And a third, on a fault the batch was not looking for.** Five suites each asserted a hardcoded
master.html batch stamp, so each needed hand-bumping every batch to keep passing — and CJ's
re-stamp turned all five red at once, where they sat unnoticed. CD established that a check which
can only pass has stopped asking its question. **This is the mirror: a check that can only pass for
one batch, which fails so routinely that its failure stops carrying information.** Both ends of
that spectrum are the same fault, which is that the check's truth is maintained by hand rather than
derived. Neither is visible from the pass/fail line; both are visible the moment you ask what would
have to change for this check to be wrong.

## The card and the document were never the same sentence (Batch CJ) — 2026-08-17

The text standard exists because of one measurement, and it was not the one the batch set out
to take. **Of the 120 draft ability rows in master.html, zero carry the string the code hands
the player.** Not "most have drifted" — none were ever the same. Two people-shaped efforts wrote
two descriptions of every ability, and the reason nobody noticed is that **they agree on all the
numbers**. The drift is entirely in the prose, which is the kind that no consistency check
catches and no bug report describes.

That matters more than it first looks, because **the brief for this batch quoted the document as
if it were the card.** The calibration example for "here is the fluff problem" was Blood
Offering's master.html row — three sentences, the third explaining why the number was chosen.
The card the player actually reads is two sentences and does not lecture. Had the rewrite passes
been calibrated against the document, they would have been aimed at prose no player has seen,
and they would have over-corrected text already most of the way to the target.

**The general lesson is about which copy a standard is allowed to be calibrated from.** A design
document that paraphrases rather than quotes is not a second copy of the text — it is a
*description* of the text, and it drifts in the one direction documents always drift: longer, and
toward explaining the decision. The standing rule that the code's field is authoritative already
said which copy wins a disagreement. What it did not say, and now does, is that **the document
cannot be used to judge how the game reads**, because it is not written in the game's voice and
never was.

The second thing worth recording is **why the "no literal `\n`" rule shipped with an exception
instead of whole.** Written as briefed, it would have been correct about `passive_desc` and
destructive everywhere else: nothing in the project overrides `make_custom_tooltip`, so Godot's
default tooltip does not autowrap, and the hand-wrapping that looks like sloppy authoring is the
only thing keeping a 322-character description from rendering as one line two thousand pixels
wide. The measurement changed the rule rather than the rule surviving the measurement — and the
44-character ceiling it produced turned out to be **exactly the discipline the ability corpus was
already keeping, 936 lines out of 936**. A standard that had been guessed instead of measured
would have picked a rounder number and quietly invalidated every card in the game.

## Two answers to one cruelty, and the discipline of not merging them (Batch CI) — 2026-08-16

The Warrior nine close the draft, and the pair worth recording is **Anvil and Recompense** —
two Warden cards written to fight each other on purpose.

Heavy Plating climbs +8% Block per unblocked hit and a *successful block throws the whole climb
away*. That sawtooth is the passive's central cruelty: the ramp exists as bad-luck protection,
and the passive taxes him for the one outcome the ramp is meant to buy. Anvil refuses the reset.
Recompense is *paid by* it. Held together, the second gets nothing while the first is up.

The tempting move is to smooth that over — let Recompense pay a little anyway, or have Anvil
leave one reset through. **Both would be worse, and the reason generalises past these two cards.**
A player holding both is not being punished by a bug; they are holding two answers to a question
that only has one answer at a time, which is a legitimate thing for a card pool to contain and a
genuinely interesting thing to discover. What makes it safe is that it is *legible*: both card
descriptions say it outright rather than leaving it to be found. **A hidden anti-synergy is a
trap; a stated one is a build decision.** Batch BW made the same call with Reckless Abandon
against Bloodwake and it has read well since.

There is an implementation lesson underneath it that is worth more than the pair. The
non-interaction is not coded anywhere — there is no clause saying "if Anvil, skip Recompense".
Anvil suppresses the reset, and Recompense hangs off the reset, so *with no reset there is
nothing to pay for*. The rule falls out of where the two things sit relative to each other. Every
time this project has instead written the interaction down as its own condition, that condition
has eventually gone stale; the ordering cannot, because it is the same line of code doing both
jobs.

**And the batch's own driver proved the point by catching the one place the ordering broke.** The
Anvil guard was spliced in *above* the original unconditional reset rather than replacing it, so
the climb reset anyway while the log announced that it had held — a card doing nothing and saying
it worked. Every live smoke passed it, because a smoke reads the log. Only a check that asserted
the *state afterwards* could see it.

## A payout that costs nothing is not a trade (Batch CG) — 2026-08-16

Two of this batch's seven changes are the same correction made twice, and the shape is worth
keeping separately from either card.

**Jubilee spent all of the Devout's Faith and left his high-water mark standing.** That reads
generous and was, on inspection, hollow: since Batch BI the peak is the thing his stacks are
actually paying him for, so a spend that emptied the count and kept the peak cost him *nothing he
was using*. The card was a free heal with a three-stack entry fee. Making the peak fall with the
count is what turns it into a decision — burst sustain bought with permanent mitigation — and it
is the second card in a row whose repair was to give it a price rather than to change its
numbers.

**Elevation was the same fault from the other side.** It wrote the peak and never the count, so
the party was paid all fight for Faith it never carried, nobody was ever walked toward a release,
and the card could not interact with the release engine it sat next to. Handing over real stacks
costs it the "free" property and buys it every consequence of a Faith gain for nothing — the
release, the heal, Binding Oath, Communion — because it now goes through the one door instead of
around it.

**The general rule: an ability that writes a DERIVED quantity instead of the real one is usually
avoiding a cost, and the cost is usually what would have made it interesting.** BI built
`faith_peak` precisely so that held value and spend frequency could stop fighting, and the first
two cards to touch it both reached for the derived half because it had no downside attached. That
is not an argument against derived quantities; it is an argument for asking, of any card that
names one, what the card would look like if it had to use the meter itself.

**One deliberate exception is recorded with it, so it does not read as a reversal.** BI's rule is
that a RELEASE must not silently cost held value — that the meter emptying must not delete the
mitigation. Blessing of the Faithful lowers the peak anyway, and that is legitimate because the
surrender is *named on the card* and paid once by a deliberate cast, not levied on every release
in the fight. The distinction that matters is not whether a peak can fall; it is whether the
player chose it.

**And a smaller one, about deleting a card rather than retiring it.** Observance is gone entirely
— function, status, constant — rather than left dormant behind a flag. The reason is the one this
file keeps recording under other names: a half-removed rule is an invitation, and the next author
to find `_observance_pay` returning false would reasonably conclude it was waiting for something.

## An `elif` is a rule until something makes the pair reachable (Batch CE) — 2026-08-16

Observance is a card that lets an Empowered cast keep its perfect bonus for a second Mercy. The
brief called the forfeit "a permanent standing tax", which is true of the rule and turned out to
be much smaller than it reads. Three of Holy's five Empowerable casts had written their two
outcomes as `if empowered ... elif is_perfect` — and that `elif` was never a decision. It was an
accident of the fact that `_resolve_special` zeroes `is_perfect` the moment a cast is Empowered,
so the two could not both be true and nobody had to choose. Splitting them is a behavioural no-op
against every board state that exists today, and it is the only reason the new card fires at all.

**The transferable half is that unreachable code shapes itself around what is currently
impossible, and a new card is exactly the thing that makes it possible.** Nothing was broken. No
test could have caught it, because there was no wrong behaviour to catch — right up until the
moment the card shipped, when the same three `elif`s would have made it silently inert. The
failure mode is a card that does nothing and reads fine on its tooltip, which is the fault this
project keeps meeting under different names.

**The Hymn is why the order matters and not just the split.** Its Empowered share is 35% and its
perfect 25%, so two independent `if`s written the wrong way round would have handed the
*smaller* number to the cast that had just paid a second Mercy for the privilege. The card would
have been a downgrade you paid for. That is pinned in the suite rather than trusted, because the
correct order is invisible from either line on its own.

**And the honest accounting was worth more than the card.** Writing down what Observance is
actually worth — three of five casts, and nothing on the two whose Empowered branch already
supersedes their perfect — is a smaller claim than the brief's and a more useful one. A tax you
can name the size of is a tax somebody can decide about.

## A count is the instrument; a clean line is not evidence (Batch CD) — 2026-08-16

Batch CA found the run harness printing `GATE 2 PASS` on zero assertions and wrote the rule: a
gate reports its check count, not a verdict. It applied that rule to the harness and stopped
there. The suites were left alone, and five of them were doing the same thing — aborting a
function partway on a dead call and printing a clean count on the way out. Closing them put 2,711
assertions back into the battery.

**Why it survived twelve batches is the part worth keeping.** Every one of these was *recorded*.
CLAUDE.md named `ah` and `an` from Batch BO onward, `bb` from BZ, `bj` from BX, `runes` from BK.
Each was correctly diagnosed, correctly attributed, and correctly declared not that batch's
thread — and each of those judgements was locally right. What none of them did was put a number on
it. "Silently under-testing" is a sentence you can read past for a year; "2,644 checks are not
running" is not. **The report that names a fault without sizing it is the one that gets deferred
forever.**

**The second lesson is about who owns hygiene.** The reason every batch deferred these is that
each throw belonged to some *other* batch's subject — BM's talent economy, AN's opening rune, BZ's
archive split. That reasoning is sound for a content batch and fatal in aggregate: a fault that is
nobody's subject is nobody's job. The answer is not to make content batches fix things outside
their scope. It is that hygiene needs its own batch occasionally, which is what this was.

**And a note on tombstones.** Two of this batch's own source-level sweeps failed against correct
code, because every repair here deliberately *names* the thing it deleted — in a comment saying
why it went, and in an assertion pinning it absent. A naive grep flags exactly the files that are
right, and the obvious way to make it pass is to delete the line that tells the next author not to
bring the call back. Batch BS learned this once; this batch learned it twice in one sitting, from
the code side and the documentation side. **A project that writes tombstones needs sweeps that can
tell a tombstone from a body.**

## Splitting beats moving when something else reads the file (Batch BZ) — 2026-08-15

BY measured the sync and named the changelog as the archive candidate, which was
right, and recommended moving the whole file out, which was not quite. The file
has a reader: `build_docs.py` finds it by relative path. Move it and the script
breaks until someone updates the path — and the fix is worse than it sounds,
because it points a repo script at a folder outside the repo.

The split costs almost nothing and avoids all of that. The live file stays
exactly where it is, so nothing that reads it notices; only the old entries
leave. It gives up about 60 KB of the 780 KB saving and keeps ten batches of
recent context in the sync, which is the half anyone actually reads.

**The general shape: when a file is too big and something reads it, ask whether
the reader needs all of it. Usually it needs the recent end, and then the answer
is a cut rather than a move.** The same cut will be owed again in ten batches or
so, and it is cheap to repeat.

The thing that needed care was not the cut, it was proving it. Two files that
sum to the right number of bytes are consistent with one entry duplicated and
another dropped. So the check is on the entries themselves — every heading
extracted from all three files, the two halves proved disjoint and their union
proved equal to the original, and the bodies re-concatenated compared byte for
byte. **A split that loses one entry of 118 looks exactly like a split that
didn't.**

The uncomfortable half is §1's risk and it is worth stating in the notes as
well as the guide: the saving comes from putting text somewhere GitHub is not.
That is fine for frozen history *provided the machine is backed up*, and this
machine currently is not. The history archived today survives in the repo's
pushed git history regardless, so nothing is at risk yet — but the folder needs
a backup before it holds anything that isn't already in a commit.

## A card type that says NO is a different design from one that says INSTEAD (Batch BW) — 2026-08-14

Batch BP gave the Swordmaster two stance cards and a rule for them: each branch
buys what the guard he is *arriving* in wants, so a switch is never a tax. That
rule is about generosity — whichever guard you are in, the card has something
for you, and it hands you the thing you will want next.

BW's two gated cards are the opposite gesture and they are better for it. Sever
does not do something smaller in the Defensive guard; it is simply not there.
The button is dark. And that turns out to matter more than any number on the
card, because **a stance you can be locked out of is a stance you have to
think about**, where a stance that merely changes what you get is one you can
drift through. For most of this project the Swordmaster's toggle has been a
pair of passive modifiers with a free button to flip them, and a player could
play him competently without ever forming an opinion about which guard they
wanted to be in.

The interesting consequence is that the gate created a problem worth solving,
and Feigned Guard is the solution rather than a third card. Once two of his
abilities can refuse him, "I am in the wrong guard" becomes a real and
frequent complaint — and the answer is not to soften the gates, it is to sell
him a way to lie about which guard he is in. That is a much better card than
anything that could have existed before the gates did. It is only worth a slot
because being locked out is worth avoiding.

**This is why the gate-satisfying clause had to live at the door and not at
resolution.** The two implementations look identical in a tooltip and one of
them is a minor damage modifier while the other is the whole card. If Feigned
Guard only changed which *branch* an ability took, it would do nothing for
Sever and Battle Poise — the cards a build actually wants it for — and it
would have shipped feeling weak for a reason nobody could see from the text.

The Warden's three came out of a plainer observation: he had two defensive
cards and no offense at all, so the question was not "what else can he protect"
but "what can he do with what he has already stacked". His maximum health is
the biggest number in the party and nothing read it. Block is his signature
stat and it paid him alone. Both of those are stats a player has been growing
all run and being handed nothing for — and turning an accumulated stat into a
new verb is a much cheaper way to make a spec feel deeper than adding a
mechanic to it.

The Berserker's is the oldest complaint in the file. His passive rewards being
nearly dead and his kit gave him no way to survive there, so the whole spec
read as a dare rather than a plan. Blood Debt does not heal him; it makes his
*own engine* pay him, which is the difference between a sustain card and a
sustain build. And Berserk is the same idea pointed the other way: its
drawback drives him into the band his passive pays for, so the card that looks
like a risk is actually the most direct way to switch him on.

## A punishing passive grows its own lane of antidotes (Batch BS) — 2026-08-14

The Pyromancer's INFERNO lane had eight nodes and one subject. Fire Walker
reduced Overburn's Mana drain, Invigorating Ashes offset it, Immolate doubled
it, Kiln-Forged floored it, Ash Lung paid him for outrunning it, Cauterise
billed it to health, Forge Body threw the paid bill at an enemy. Seven of
eight. The eighth, Heat Shimmer, raised the cap on the bonus the drain was the
price of — so it was not an exception, it was the same term seen from the
other side.

Batch BH found this shape in the Devout's Faith lane, where every node
multiplied one number. **This is its mirror: every node divided one.** And the
mirror is the worse of the two, because the term here was a *punishment*. A
lane of multipliers is at least a lane about your power. A lane of antidotes
is a payment plan, and the reason it never reads as one is that it looks
extraordinarily full. Eight distinct effects. Eight distinct-sounding
tooltips. Eight rows of real decisions, every one of them answering the same
question: *how are you paying the bill?*

**The test is not whether a lane's nodes differ in EFFECT but whether they
differ in SUBJECT.** That distinction is the whole finding, and it is cheap to
apply — you can run it on a tree before anybody plays it, without a sim, by
listing what each node reads. Eight nodes that reduce, offset, floor, double
and redirect one number are eight verbs and one noun. The verbs are what make
it look like a lane; the noun is what makes it one node with eight prices.

There is a second-order trap in it worth naming, because it is what kept this
lane alive for so long. A punishing passive doesn't just *attract* mitigation
nodes — it **justifies** them. Every one of those eight was defensible on its
own terms, and each one made the spec more playable than it was without it. The
lane was doing real work. That is exactly why nobody looked at the column and
asked what it was made of: it passed the only test anyone thought to run, which
is "does this node help?"

The repair was not to re-price anything. It was to delete the term, and then
ask what the column should have been about all along.

## The comment was right. Nobody had read it next to the constraint (Batch BN) — 2026-08-13

The Cryomancer's release has carried this comment since Batch AS:

> Honed Shards LAST, because it can re-freeze the enemy it just thawed.

That sentence is accurate. It was written by someone who had understood the
behaviour completely, and it describes the near half of a crash that then sat
in the game for six batches. The stacks a release leaves are one, Honed Shards
adds three, and four is the number that flash-freezes — so every release
re-freezes its own target, and the comment says so.

What nobody traced is the sentence one function away. A Thaw-lane Cryomancer
holds **one** enemy, and freezing a second evicts the first — which is a
release. Put the two together and a self-re-trigger becomes a two-body cycle:
freeze B, evict A, A's release re-freezes A, which evicts B, whose release
re-freezes B, until the engine's stack limit. Neither site is wrong. Neither
site can be *read* wrong. The bug lives in the sentence nobody wrote, which is
the one that names them both.

**A known local behaviour plus a known local constraint can be a bug that
neither of them is.** That is the transferable part, and it is uncomfortable
because the usual defences do not apply. This was not undocumented — the
comment is *the* documentation. It was not unreviewed. It was not a magnitude
anybody had to guess at. Every one of this project's habits for catching
mistakes — read the site, state the rule beside the code, name the field once —
operates *within* a site, and this fault had no site.

What found it was a sweep: four hundred battles at a budget high enough to put
two enemies in a prison at once, run for a different reason entirely (Batch BF
was measuring difficulty). It cost twenty-three stack overflows and a megabyte
of backtrace to notice. That is the second half of the lesson, and it is the
cheerful half — **instruments find the faults that reading cannot**, because an
instrument does not have to know which two sites to hold in mind at once. The
project already believed this about balance. It is just as true about control
flow, and the same argument says the fix should be a re-entrancy guard rather
than a smaller number: the cycle is a control-flow fault, and cutting Honed
Shards to three-minus-one to dodge a threshold would have nerfed a node to
work around a `while` loop.

## Twelve spines were authored around denial, and none of them could be seen working (Batch BL) — 2026-08-12

Enemy intent is not a new mechanic. It adds no ability, no status, no number.
It moves *when* an existing function runs and then draws the result. That is
why it was worth more than a new mechanic would have been.

Count what this game already spent on denial. The Cryomancer's whole spec is
taking an enemy off the timeline. The Warden's Threat lane is a bid to be
attacked instead of someone else. The Sharpshooter waits. Break exists so that
a party can spend three turns buying one turn where an enemy does nothing.
Stun, Freeze, Hysteria, Bewitch, Psychosis — five separate systems whose payoff
is that an enemy's turn does not happen. Twelve spines, and the payoff of every
one of them was **an event with no visible content**: something that was going
to occur did not, and the player was never told what it was.

A player who cannot see what they prevented cannot tell prevention from luck.
That is the whole argument. Freezing an Ash Hurler mid-charge always read as a
win, because Batch V made the wind-up *say its name* — the chip, the log line,
the CHARGE LOST float. Freezing an Orc Brute a turn before its Overhead Crush
read as nothing at all, and it was worth about the same. One of those two was
legible and the other was not, and the difference was a label rather than a
rule.

The re-validation rules follow from the same idea rather than from
engineering. A dead target re-targets *within the same ability* because the
player planned against the ability, not the victim — the plan should survive
the kill. An unusable ability falls back to the basic attack **and says so**,
because a silent substitution is the intent system lying, which is worse than
not having one. And a denied turn discards the declaration rather than banking
it: banking would mean that stunning an enemy delayed its blow instead of
deleting it, which would take the payoff back out of the twelve spines this was
built to pay.

The number was dropped, and that is a design decision rather than a
compromise. A damage preview computed a second way is a tooltip with a shorter
fuse — Batch BJ's audit found thirty-eight tooltips that had drifted from their
code, and a number rendered every turn beside the thing it describes would
drift faster and more visibly than any of them. The damage path here cannot be
asked twice for the same answer; it rolls variance and a critical on the way
through. So the intent says *what*, not *how much*. "The Brute is about to
Crush" is most of the planning value of "the Brute is about to Crush you for
41", and it is the half that cannot become a lie.

The recap is the same instinct pointed at the other end of a run. A wipe
already reported *that* you died and *who* fell. What it could not say was what
hit last and what you were standing on when it did. "I was at 40 and it hit for
52" is a sentence a player can act on; "the party has fallen" is not.

## What was under the four accidents (Batch BJ) — 2026-08-11

Four lying tooltips were found by accident in twenty batches — Measured Rage,
Wildfire, Quick Rigging, Swift — every one discovered because a batch happened
to reprice the node next door. The systematic pass found thirty-eight more.

The number matters less than its shape. Only two were the Quick Rigging class —
a promise with no implementation anywhere (Reality Fracture's perfect, and
Unbroken Watch's +2 that was really a +1). The other thirty-six were all the
same species of rot: text written against a game that later batches replaced,
in places no batch had a reason to reread. Three Beastmaster tooltips still
described the baselines their own re-author deleted ("rather than halving it" —
nothing halves). Eleven glossary entries taught systems that were gone —
talent-price curves, rests, growing rune slots, maps you route through. The
worst offenders were not the newest text but the most *settled*: Consecrated
Ground's tooltip never mentioned the Faith drip that is two thirds of what the
lane generates, because the drip was added to the ability two batches after the
tooltip was written and nothing forced the two together.

The lesson is the same one the victory sync taught this batch from the code
side: two copies of one truth drift, and the copy nobody rereads is the one
that lies. Where a number lives in a payload and a desc renders it, the pair
stays honest; where prose restates a mechanic, the prose quietly expires. The
audit is the correction, not the cure — the cure is fewer places where truth
is restated rather than rendered.

## Adding an axis is not the same as adding a choice (Batch BI) — 2026-08-10

This one is about me rather than about the Devout.

BG and BH diagnosed a compounding lane correctly and fixed it by giving the
lane a second axis: Apostle, then Fervor, then Binding Oath all moved off
release FREQUENCY and onto what a HELD stack is worth. The diagnosis was right
and the direction was right. **The second axis was still wrong, because both
axes read one meter, and they wanted opposite things from it.** A release wants
the meter empty. Held value wants it full. Every release therefore paid for
itself by destroying the other half's subject, and the lane's "two choices"
were one choice with two prices facing in opposite directions.

**That is the same fault BC diagnosed, arrived at from the opposite side.** BC
found nodes that all pushed one number the same way and called it one node with
eight prices. This was nodes pushing one number *against each other*, and the
symptom was different — not compounding but cancellation, a leave-one-out grid
that came back flat because every node's contribution was being eaten by its
neighbour's. **Direction is not the test. Sharing the number is the test.** Two
effects that read the same term are one effect with two prices, whichever way
they push it.

**The number that made it visible:** BH's grid moved by at most one point in
any cell, and an ungeared Devout beside the same three built allies read 11%
against the full eight-node lane's 13%. Both readings look like "the lane is
fine, just small". Neither is a magnitude problem, and four batches of
re-pricing would not have found it, because re-pricing an antagonistic pair
moves the balance between two halves that still cancel.

**The repair was to stop sharing the number**, not to raise either half: the
held value reads a *second* quantity derived from the meter — the highest count
held this battle — which rises when the count rises and does not fall when a
release empties it. The release engine and the held engine now read two numbers
that never fight, and both can be tuned without paying the other.

**The general rule: before adding a second axis to a lane, check what the new
axis READS. If it reads the same state the first axis mutates, it is not a
second axis — it is a second price on the first one, and whether it compounds
or cancels is just a matter of sign.**

**And a smaller one, worth keeping:** the flat grid was the evidence, and it was
nearly discarded as "the lane is just small". A leave-one-out grid that comes
back flat on a lane that *does* something is a finding, not a null result.

## The lane was one node with eight prices, and taking the prices off cost most of the lane (Batch BH) — 2026-08-10

BG moved the capstone off the frequency axis and wrote down why: a lane where
every node multiplies the same term is indistinguishable from a single
expensive node. BH finished the job in the lane body — Fervor and Binding Oath
went onto axes the lane had never had — and the result is worth recording
because it is the part nobody predicted.

**The row did not settle below its siblings. It fell to a third of them.**
Four batches of tuning had moved it between 80% and 33%; taking the structure
apart moved it to roughly where his weakest lane sits. That is not a mistake in
the re-spec and it was not corrected, because it is the honest measurement of
something the tuning had been hiding: **most of what the lane was worth was the
compounding, not the nodes.** Three multipliers on one term do not add up, they
multiply, and four batches of shaving one of them at a time could never have
revealed how much of the total was the product rather than the parts. The only
way to find out was to take all three off at once and look.

**The thing to hold onto is what that says about the four tuning batches.** None
of them was wrong about its own number. AW and AY halved a growth clause worth
4% and measured a row that did not move. BE and BF took Communion from 40 to 15
and then conditioned it, and both landed exactly where they aimed. Every one of
those measurements was correct, and the sum of them still did not tell anybody
what the lane was worth, because a lane whose nodes multiply cannot be
understood one node at a time. **A leave-one-out grid on a compounding lane
under-reports every node in it**, which is why BC's grid read Binding Oath at
one point and BH's re-spec of that same node moved the row by eleven.

**The rule this leaves, and it is worth having beyond the Devout:** if
withholding any single node moves a lane's headline by more than about fifteen
points, the lane is not a set of choices, it is one choice with several prices,
and no amount of re-pricing will make it behave. That is a test you can run on a
tree before anybody plays it.

**It comes with a caveat that only shows up once you pass it.** The re-specced
lane passes easily — nothing in it moves the headline by more than a point,
against Communion's thirty-three before. But an ungeared Devout standing beside
the same three built allies reads 11%, and the full eight-node lane reads 13. The
whole lane is worth two points, and nothing inside a two-point lane could move a
headline by fifteen however badly it were designed. **A lane that does nothing
passes the shape test perfectly.** So the grid has to be read against the lane's
own distance from the ungeared floor, and a lane can fail in two directions: one
node worth everything, or eight nodes worth nothing.

**And the smell did not go away, it moved.** BF found Apostle inverted — taking
the capstone lowered the engine it sat on. BG fixed that, and BH's own
leave-one-out promptly found the same inversion one row down, on the node it had
just re-specced. Two different nodes, two batches apart, the same sign error, and
in both cases the cause was that the node changed the state of a system that
feeds itself. That is not a coincidence about the Devout; it is what happens
whenever a node's payoff and its own supply are wired to the same meter. The
next lane built on a self-feeding resource should be read for that before it is
priced.

## A lane where every node acts on one term is one node with eight prices (Batch BG) — 2026-08-09

Four batches went at the Devout's Faith row. It is worth writing down what
each of them was actually doing, because read in order they are not four
attempts at a number — they are a slow discovery that the number was never
the fault.

**AW and AY aimed at a term worth 4% of the row.** Both went for Conviction's
growth clause, the one that raises the Devout's maximum health on every
release. AY halved it with real precision and measured the growth halve
exactly. The row did not move. It could not have: the growth is 4.3% of the
lane's healing, and halving 4.3% of something buys you two points. Neither
batch had any way to know that, because nothing printed the parts.

**BC found the term worth 60% of it, by decomposing rather than guessing.**
It shipped no gameplay change at all. It broke the aggregate into releases,
healing per release, and healing by source, and the answer fell out
immediately: the row was large because it *released a great many times*, not
because each release paid much. A frequency problem. Two batches had been
aiming at a magnitude.

**BE and BF fixed the frequency and BF broke a capstone doing it.** Communion
went 40 → 15, then stopped rolling for allies already at five. Both landed.
And Apostle — which had been worth +7 points, then +10 — came out at **−8**.
Taking the capstone now *lowered* the engine it sat on top of, because parking
allies at five made them invisible to the node that spreads Faith.

That is the fact worth keeping, and it is not about the Devout.

**Apostle multiplied release frequency. So did Communion. So did Fervor,
Sacred Covenant, Blessed are the Faithful and Binding Oath.** Every one of the
eight nodes in that lane acted on the same term. A lane like that is not a
lane — it is one node with eight prices. And when a repair batch finally taxes
the shared term, every node in the lane moves at once, in the same direction,
by an amount nobody chose. The capstone's sign did not flip because BF made a
mistake. It flipped because a capstone that multiplies the thing you are
taming is *guaranteed* to invert when you tame it, at any price you put on it.

**Which is why this batch did not re-price it.** Re-pricing a node that is on
the wrong axis moves it along the wrong axis. Conviction has two halves — what
a stack does *while held*, and what happens when five of them *release* — and
all eight nodes were on the release half. The held half had never been touched
by anything, which made it simultaneously the one axis available and the one
axis that could carry a capstone. Apostle now doubles what a held stack is
worth. The test of whether that was the right change rather than a smaller
version of the wrong one is not the magnitude: it is that the two nodes now
*want the same thing*. Communion pays for allies below five; Apostle pays for
allies carrying stacks. Both push toward the 1–4 band. The smell BF recorded
is not reduced, it is inverted.

**The fault was structural long before any number was wrong, and it was
legible from the tree the day the tree was written.** Nobody needed a sim to
see that eight nodes all read the same clause. What was needed was for someone
to ask what each node acts *on* rather than what each node is *worth* — and
four batches of number-tuning is what it cost not to ask.

## A zero is evidence about the instrument (Batch BF) — 2026-08-09

A metric that pools three quantities and silently omits a fourth will be
trusted exactly as much as one that does not. That is the whole of it, and
this project spent fourteen batches proving it.

The contribution share has been damage plus healing plus damage-prevented,
over the party's total of the same three, since Batch W. Nothing about that
is wrong; it is a perfectly good measure of the thing it measures. What was
wrong is that nobody printed the omission next to it, so the number got read
as "how much of the party's work this hero did" — including, at least once,
in this project's own notes. Break points were in neither the numerator nor
the denominator, dealt or prevented, while `BD/b` sat printed in its own
column right beside the share, which made the omission look deliberate and
handled rather than deliberate and unhandled.

The cost was not theoretical. The Warden's entire Threat lane pays in Break;
Batch AL measured that lane taking his Break per battle from 104 to 320 and
the party's Breaks per battle from 1.02 to 2.35, and not one point of it
reached a contribution number. The Occultist's Broken Will and Entropy exist
to grind a boss's meter. Batch BD gave a single deadfall 270 Break points.
Every one of those builds was measured, repeatedly, by an instrument that
could not see its output.

**And here is the part worth keeping, because it is the only reason any of
it was found: an effect measuring exactly nothing is evidence about the
instrument at least as often as it is evidence about the effect.** Batch BC
ran a leave-one-out grid over the Devout's Faith lane and read −Devoutness
at 80% — the same as the full lane. A node that removes 20% of the party's
incoming Break damage moved the headline by zero. Zero is a suspicious
number. A node can be weak, and a weak node reads as 1% or 2%; a node that
reads as *exactly* the control is usually not being measured at all. That
one zero is what opened the whole question, and it opened it fourteen
batches later than it should have because a small number and no number look
identical in a report that prints neither.

So the fix is not really the two new columns. The fix is that the table now
says what it is — `d+h+p%`, and a line under it stating outright that it is
not a share of the party's work — and that every effect which refuses Break
books through one door with its name attached, so a seventh one added later
either appears in the audit line or does not exist. The columns are what you
do after you have admitted the omission. Printing the admission is the part
that generalises.

## An aggregate is not a diagnosis (Batch BC) — 2026-08-09

Three batches in a row looked at one number — the Devout's FAITH row at
78%, then 80%, then 76% contribution — and two of them tried to move it.
Neither did. This batch did not try to move it at all; it printed what the
number is made of, and the answer took about four minutes of measurement
once the instrument existed.

The reason the two attempts missed is not that they were badly aimed. It is
that there was nothing to aim *with*. A contribution share is
damage + healing + prevented over the party's total, and every one of those
is itself a sum of a dozen effects. AX aimed at Fervor and found the
instruction was already shipped — a no-op, discovered only after the fact.
AY aimed at Apostle's growth clause, halved it precisely, and watched the
growth halve and the row not move. AY even wrote down why that might be
("the growth was never the whole of the FAITH row") and reported the next
lever without taking it. That was the right call, and it is also the moment
the batch should have stopped guessing and started decomposing. It took one
more batch to do it.

The decomposition says the growth clause AY halved was worth about 4% of
the row's healing. Halving 4% of something cannot move it, and no amount of
care in the aiming would have changed that. **The next lever the roadmap
names is another growth lever, and it is worth about 1.4%.** That is the
kind of thing an aggregate hides and a decomposition cannot.

What the row is actually made of is *frequency*. The lane's per-release
payout roughly triples against an unbuilt Devout; the number of releases
goes up twenty-four-fold. Three of the eight nodes multiply frequency and
one multiplies magnitude, and the three frequency nodes own the row between
them. That is not visible from the node text — every one of the eight reads
like a reasonable support talent — and it is not visible from the total.
It is only visible when you take the nodes away one at a time.

Leave-one-out is a blunt instrument and that is the point. It does not
explain anything; it just refuses to be fooled about which term is
load-bearing, which is the exact thing two batches got wrong.

**The second finding is the one worth remembering longer**, because it is
not about the Devout at all. Every lane row this project has ever reported
— the Warden's Threat at 30%, Holy's Radiance at 50%, the Devout's Faith at
80% — was measured with one hero fully built and three unbuilt, because the
force-learn flag takes node ids and node ids are spec-scoped. Nothing is
broken; the harness always built whichever heroes were named, and only one
was ever named. But a share is a ratio, and a ratio against three unbuilt
heroes is not the same question as a ratio against three built ones. Those
rows still mean something — they are honest A/B comparisons of one spec's
lanes against each other, which is what they were mostly used for — but
they are not "this is how much of a real party's work this hero does", and
that is how at least one of them got read.

The lesson generalises past this instrument: a measurement whose
denominator you did not choose deliberately is a measurement you do not
fully own. Writing the flag string was a mechanical step, and the
mechanical step decided the denominator.

Three heals were also found crediting nobody at all — Blessed Barrier's
conversion, Afterglow's mend, Healing Pulse's drip — plus the Devout
capstone's tick and Devoutness's entire effect. Two of those are the
biggest single heal in their own lane. This is why the fix is *one* booking
function rather than five call sites: the terms and the total now come from
the same place, so a heal added later either says which term it is or
doesn't compile into the ledger at all. The old shape let a site produce
healing and simply forget to mention it, five separate times, over five
separate batches, with nothing anywhere reading zero.

## Six things left for later, and later is now (Batch BB) — 2026-08-09

Every item in this batch was found by an earlier batch, recorded, and put down
on purpose. That is a good habit and it accumulates a debt; six is about where
the debt starts costing more than the discipline saves.

Two of them were the same kind of mistake, which is worth naming. The Pack's
swap rule and Creeping Death's refresh both read correctly at the moment they
were written and stopped being true when something *else* changed. AY removed
Loyalty's ceiling and changed the swap to take the older beast in the same
batch, and the second change quietly undid the first: a meter that can reach
fifty is a meter worth protecting, and "replaces the older" throws away the
deepest thing the spec can build. BA wrote Creeping Death as a refresh and
Perfected Toxin as permanence, in the same tree, in the same batch — and a
poison with no clock has nothing to refresh. Neither was careless. Both are
what happens when a mechanic is checked against the design it was written for
rather than against the design it now sits inside.

So the repairs are shaped to survive the next such change. The swap rule is one
function that the summon and the bot both read, rather than the same
`beasts[0]` written twice. Creeping Death's two halves read the stamp the
poison already carries instead of a constant of their own, so whichever way a
future batch moves durations, the node follows.

The governor on the stack clause is the interesting part. Refreshing three
times is refreshing once, so the original never needed to care how many
statuses a single cast landed — and BA later made a single cast land three.
Adding a stack does not have that property. The fix is not to govern the node;
it is to govern the half that needs it and to say in the code why the other
half must not get one, because the tidy-looking change is to apply the same
limit to both and that would be a silent nerf to the clause BA shipped.

Rot came back because AW had already built its pattern for the opposite sign.
That is the whole story: AQ dropped it needing "one field added back at the
victory sync", AW needed one field *subtracted* at the same sync for
Conviction's growth, and once that existed Rot was an afternoon. What the batch
had to do carefully was the third field. Three numbers meeting at one line with
different signs is exactly the shape that produces a five-figure runaway, and
two of them cancel arithmetically in a fight that carries both — so the test
that matters uses deliberately different magnitudes, and the ordering is stated
at both syncs rather than inferred from the arithmetic.

Ashes of Al'ar is the one design call, and it cost more than it looked like it
would. The brief called it one array entry; the ability had never existed as an
ability, only as a passive guard behind a talent, and the class pool it was
told to join has not been read by anything since AN retired the class draw. So
the honest version is a wrapper with new numbers and an entry in each Mage spec
pool. The Pyromancer keeps his hole — no defence in kit or tree, which is what
AR built the spec around — and buying the escape hatch back now costs a boss
pick and a turn. That is a worse deal than having it, which is the point.

## Denial you have to decide (Batch AS) — 2026-08-07

The Cryomancer's problem was that his control kept happening TO him. Four
stacks of setup bought a single skipped turn, the freeze fired whenever the
fourth stack happened to land rather than when he wanted it, and the pile
immediately dropped to one so the next one cost the same again. A spec whose
archetype is Control was spending its whole turn economy on a mechanic it did
not choose the timing of.

So the hold became indefinite and the release became a named act. That is one
change, not two: the moment nothing thaws a freeze by accident, "when does
this enemy act again" stops being a timer and becomes a question the player
answers. It is why the release had to be a specific spell rather than "any
single-target hit from him" — the physical version reads better in a sentence
but makes his own Blizzard a liability, and a player who cannot predict when
their lockdown breaks does not have a lockdown.

The +15% window is what stops the whole thing being a solo trick. Denial on
its own is invisible to the other three heroes; a target that is both helpless
and softer is something the party plays around. It also gives the release a
real cost — you are closing a window as well as freeing an enemy — which is
the only reason Ice Lance's always-crit clause has ever meant anything.

The boss carve-out is not balance, it is a refusal. "This enemy never acts
again" is a fantasy right up to the point where the enemy is the thing you
have to kill to end the fight, and then it is a softlock. Same reasoning
retired the enemy Cleansing Rite as an answer to a hold, in the other
direction: a battle-long freeze reads as the longest-remaining debuff, so
menders would have stripped it first every single time and the indefinite
prison would have been worth less than the one-turn freeze it replaced. The
hold LIMIT is the price instead — one enemy, and every extra costs a node.

SHATTERPOINT had to go because a control spec whose payoff lane is burst is a
damage spec wearing a coat. Four crit dials in a row is not a lane, it is a
stat block with names on it. Thaw asks what you spend the window on, which is
a different question from Deep Freeze's "how much do you deny" and Winter's
"how much time do you buy" — and the kit smoke came back with the three lanes
genuinely separated: Deep Freeze's damage share does not move at all while the
party's Break output nearly triples. That is the shape the spec is supposed to
have.

## A reward that caps and a cost that does not (Batch AR) — 2026-08-07

The Pyromancer's loop was already build-and-spend, and two things quietly
defused it. His fire is free, so the bank filled itself. And the old
passive paid him for *having* lit enemies, so his damage arrived whether
or not he ever pulled the trigger — Detonation was a bonus rather than a
decision. Both are one problem wearing two faces: **nothing in the spec
ever charged him for the fire he was already being paid for.**

Overburn charges him. The interesting part is not the drain, it is the
shape of the pair: **the reward caps at +40% and the cost keeps climbing
forever.** Under 20 burn-turns the two move together and the spec plays
like it always did. Past 20 the bonus stops and the bill does not, so the
field he built to be strong is the field that bankrupts him — and the only
way out is to *spend* it, which is exactly the button the old design made
optional. The refund is what turns that from a trap into an engine:
consuming a six-turn Burn returns six Mana **and** drops the recurring
drain by six a turn, so cashing in is the answer to every problem he has.

Two things follow from that shape and were decided by it. The drain sits
on **Mana, not health**, because a health cost is a clock you carry into
the next fight and this has to be a decision you make inside one — which
is why Cauterise, the one node that moves it back onto health, is an
opt-in and reads as the sharpest thing in the tree. And the spec keeps
**no defensive option anywhere**, in kit or tree, because an escape hatch
is the single change that would undo the whole batch: the moment there is
a button that says "survive the mistake", over-lighting the field stops
being a mistake.

The 6% global Burn tick was left alone on the same reasoning. A proposal
came in to weaken tick damage so unspent fuel was wasted — but that is the
same idea aimed at a shared constant. Overburn already makes unspent fire
cost something, and it does it where only the Pyromancer feels it.

## A node that modifies an ability you may never draw (Batch AL) — 2026-08-06

**Batch AH created a class of dead talent quietly, and the Warden had two
of them.** When abilities became earnable rather than opening kit, every
node whose whole content was "ability X does more" stopped being a node
and became a lottery ticket on X. Rallying Stomp modified War Stomp;
Bulwark Line modified Interpose; AH moved both abilities into the spec
pool. Neither node broke, logged, or crashed — it simply bought nothing,
which is the same failure shape as Measured Rage's inert payload in Batch
AJ, arriving through a different door.

The fix is not to un-trim the kit. It is to notice **what the node was
actually for** and move that to a trigger he always has. Rallying Cry
still refuels the party; it just does it at his turn instead of on a
button he may not own. Bulwark Line still throws cover over the line; it
just rides Shieldwall, which has been base kit since Batch G. The earned
ability then becomes a *bonus* on a node that already works — which is
strictly better content than a node that is either great or worthless
depending on a draw.

**The general rule this leaves behind:** a talent may READ an earnable
ability, but it must not DEPEND on one. Anything else prices a node
against a probability instead of against the two doors it closes.

## Chance is only tension if you can plan around it (Batch AL) — 2026-08-06

Tank and Spank was a 15% chance to Empower an ally whenever Mocking Blow
landed. Mocking Blow is free and on the Warden's rotation constantly, so
the roll happened several times a battle and its outcome never changed a
decision — you could not hold the taunt for it, spend around it, or notice
when it failed. That is not variance, it is noise: the node's real value
was its average, and the player experienced the average as "something
occasionally happens".

Made certain, the same node becomes a plan: taunt, then the Empowered ally
swings. Randomness earns its place on a rare, expensive, or optional
trigger — where the roll is an event. On a free button pressed every other
turn it just blurs the number.

## Splitting an exclusive pair can be better than keeping it (Batch AL) — 2026-08-06

Spite and Bruising Guard were an exclusive fork: turn the punishment you
soak into damage, or into Break. It reads like a real choice, but both
halves answered the same question ("what does being hit pay?") with the
same trigger, so the decision was really "which number do you prefer" —
and one of them was always better for the party you happened to have.

Split across rows 5 and 6 both are reachable, and the cross-row rider
turns the second pick into something neither half was alone: one
continuous Break engine, where the reflect he was already taking now also
feeds the meter his blocks are chipping. The lesson is that an exclusive
pair is only interesting when the two options **ask different questions**.
When they ask the same one, separating them and paying for the
combination is the better content.

## A talent re-tune can silently re-tune a rune (Batch AL) — 2026-08-06

Two Warden runes added a RANK to a talent counter. That was fine while a
rank meant 6% — the rune read "+6% damage against his taunted mark" and
paid exactly that. Re-pricing the node to 25% would have made the same
untouched rune pay 25%, four times its own description, with nothing in
the diff to show for it.

This is worth naming because it is invisible from both ends. Reading
runes.json, nothing changed. Reading talents.gd, nothing mentions runes.
The coupling only exists in a battle.gd read site that multiplies a
counter by a constant, and it will happen again to any rune that shares a
counter with a node.

**The rule: a rune and a talent may share a read site, but not a
magnitude.** Batch AK hit this from the other side with the Rune of the
Still Wrist, where a `max()` would have left the rune inert when worn
alone; the same shape, the same answer — give the rune its own term and
add them.

## Rows should ask a question (Batch AJ) — 2026-08-06

**A row is a question and a lane is an answer.** Batch AI cut the old
tiers into exclusive rows mechanically — by position, not by meaning — and
the Berserker came out of it with rows that had nothing to decide in them.
The clearest case: Deafening Cry (which shortened Battle Shout's cooldown)
landed in the same row as Battle Shout itself. Two exclusive nodes where
one exists only to modify the other is not a choice; it is one live option
and one dead one, and the dead one is dead in a way the player only
discovers after spending the point. Re-themeing the rows — the opening,
the wound, what the wound pays, the edge, what compounds, refusal, the
finish — is what made the re-pricing coherent, because you cannot ask "is
this worth closing two doors for" until you know what the other two doors
are for.

**Cross-row conditions are how a tree rewards a plan without adding
nodes.** Three of them here, and each one exists because the pair is more
interesting than either half: Savagery makes Crushing Blows count faster,
Unstoppable stops Scar Tissue's floor falling at all, and Measured Rage
*cancels* Reckless Fury's risk rather than subtracting from it. That last
one is the shape worth keeping — two nodes for consequence-free damage, or
one node and eat the risk. It is a real decision at the point of purchase
and it costs no new content.

**Cancel, do not subtract.** Measured Rage and Reckless Fury both write
the same damage-taken field, so the obvious implementation is arithmetic:
-20% plus +15% lands on -5%. That is fragile in a way that is easy to
miss — it silently depends on both magnitudes staying where they are, and
a later re-tune of either one breaks a promise the tooltip is still
making. A flag that zeroes the term outright says what the design means
and survives any future number.

**A capstone needs a ceiling before an upgrade path can buy anything.**
Rampage's kill-recast chained for as long as the kills kept coming. The
upgrade path in this batch — "may chain twice per turn" — is meaningless
against an unbounded base, so the cap came first. Worth remembering when
the remaining trees land: an upgrade is only a reward if the base has an
edge to push out.

**The inert-node lesson.** Measured Rage has been doing nothing since
Batch AI, because the read site was guarded `> 0.0` and the node's whole
payload is a negative number. Nothing crashed, nothing logged, and the
tooltip kept promising 8% — the failure mode CLAUDE.md already warns about
for typo'd stat fields, arriving through a different door. The batch's
test spawns a live Berserker and reads the reduction off him rather than
trusting the payload, which is the only version of that check that would
have caught it.

## A node is a row now (Batch AK) — 2026-08-06

**The re-author is not a tuning pass, it is a re-pricing after a structural
change.** Batch AI made the rows mutually exclusive: a node is no longer
one of three ranks you might buy on the way to something else, it is the
whole row, and the two beside it are shut for good. AI said so and said
the numbers would be wrong until the class batches landed — rank-1 values
sitting where a full row's worth of power belongs, about a third of what
the slot is worth. So the question for each of the Swordmaster's 24 nodes
was not "is this a good number" but "is this worth closing two doors
for", and the answer was consistently no by a factor of three or four.
That is where 3% → 12% and 15 Rage → 45 Rage come from; they are one
decision applied 24 times, not 24 decisions.

**Point a node at what the hero is guaranteed, not at what he might
draw.** Sunder Guard read "Shatterpoint +8 Break damage" — and the kit
correction in the same batch made Shatterpoint earnable, so the node could
be bought by a hero who never sees the ability it modifies. A node that
might do nothing is worse than a weak node, because the player cannot
price it at purchase. Re-pointing it at Guard Change fixes that (he always
has Guard Change now), and keeping the Shatterpoint clause as a *bonus*
rather than the payload costs nothing: a lucky draw makes a good node
better instead of making a dead node live.

**Two nodes that do the same thing to the same target are not a choice,
they are an arithmetic problem.** Punishment and Off Balance were an
exclusive pair in one lane — pile it into Overpower, or spread it across
the kit. The row re-cut put them in different rows, so both are reachable,
and "+60% vs Broken" plus "+20% vs Broken" is just +92% vs Broken with
extra steps. Widening what counts as a window instead — Exposed and
Crippled join Broken — keeps the second pick meaningful without touching
the first number. The general shape: when a re-structure makes two
exclusive options simultaneous, change what the second one *does*, not how
much it does.

**A trigger that fires on the skill check is worth more than the same
number sitting on a sheet.** Swordsmanship was a flat parry bonus he owned
from purchase. As a spike on a perfect Guard Change it is the same
expected value only if he keeps hitting the check, which makes the button
press worth caring about — and the Swordmaster is the spec whose whole
identity is choosing when to pivot. The magnitude went up to pay for the
variance.

**One answer, one counter.** Riposte and Opportunist both ended up
answering a parry with a free Overpower, from two different lanes, both
reachable. Letting them stack would have paid a parry build twice for
buying the same idea twice, and a parry build already has High Guard,
Deflection and Untouchable pulling in the same direction. The rule is that
a parry fires one counter; what Opportunist still owns alone is the whiff.

**Grant-or-upgrade is what an ability in two places has to do.** Lunge and
Execute sit in the spec pool and in the tree. Before, drawing one from the
pool made the node worthless and vice versa — a dead pick either way,
decided by an order the player does not control. Upgrading the copy he has
turns the collision into a reward for it. The check for "does he already
have it" has to be the abilities list rather than `owns_ability`, because
a learned node's own grant is in `ability_names()` — the question is not
"can he cast it" but "could he cast it before this tree ran", and only the
kit that was assembled first can answer that.

**A rune pointing at a deleted mechanic is a bug, not a tuning question.**
The Rune of the Still Wrist promised to deepen "a perfect Pommel Strike's
parry blessing" — which Batch AH removed when it converted that perfect to
the boss Stun. Nothing failed; the rune just quietly did nothing, and the
shop kept charging 100 gold for it. The magnitude question the designer
closed in Batch AF is about how strong runes are, and this was never that.
It also decided the shape of the new field: additive, because the talent
and the rune both pay into it and a max() would have re-created the same
silent nothing.

## Three to start, six to earn (Batch AH) — 2026-08-05

**A kit that is complete on turn one has nothing to say for the rest of
the run.** Every spec shipped with its whole identity already in hand;
the only things that changed across a run were numbers — talent ranks,
rune payloads, tier scaling. Progression you can *read on the action bar*
is a different kind of thing from progression you read on a stat sheet,
and this batch buys it with content that already existed. Nothing new was
written: everything earnable is either an ability trimmed out of an
opening kit, an ability a talent already grants, an ability a sibling spec
already starts with, or a vaulted one whose machinery never left the code.

**Two pools, because "any ability" and "your spec's abilities" are both
wrong.** A pool of only your spec's leftovers makes six awards feel like
a checklist — you know the whole list by award two, and by award four you
are taking what is left. A pool of everything makes an awakening
meaningless. One spec draw and two class draws keeps the spec's identity
the *reliable* part of the offer and puts the surprise in the other two:
a Cryomancer who earns Flamewave is still a Cryomancer, but he is one who
now has an answer to a frost-resistant band.

**The curation rule is the whole design of the class pool.** An ability
that arrives dead is worse than no offer at all, because the player spent
a real choice on it and only finds out two fights later. So the test is
not "is this thematically close" but "does this FUNCTION for a sibling" —
and applying it strictly is what makes the pool trustworthy. Arcane
Cannon is the clearest case: handed to a Pyromancer it deals 40% of
Attack, zero Break damage, and recoils 15% of what it dealt. It is not a
weaker version of the Arcanist's nuke, it is strictly worse than his
basic attack. The line I settled on and applied uniformly: an ability
belongs to the class pool when its PRIMARY effect resolves without the
spec-only mechanic; riders and perfect bonuses that quietly no-op are
worth a note, not an exclusion. That keeps Hold Breath (a guaranteed
armour-ignoring crit, with a dead Focus rider) and drops Coup de Grâce
(which spends Focus and does nothing else).

**Guard Change is the honest cost of following an instruction.** The
batch named the Swordmaster's three keepers, and the arithmetic put Guard
Change in the pool — which means until he earns it back, he cannot swap
stance, half of Seasoned Fighter is inert, and four of his talent nodes
sell him something he cannot use. I shipped it as written and flagged it,
rather than quietly substituting Sweeping Strikes back in, because the
designer named those three explicitly and a silent reinterpretation is
the worse failure. It is a one-line fix if he disagrees.

**The mini-boss is a floor, not a spike.** The reason it takes the whole
row is that an *avoidable* guaranteed fight is a contradiction: routing
around it is exactly what a player optimising the map would do, and then
the zone's progression beat only lands for players who were not paying
attention. Giving it a boss's health rather than a boss's damage was the
other half of that: it should be the fight that tests whether your kit
can sustain, not the one that decides the run on a bad initiative roll.
The measured consequence is that it is *not* a spike — it is a long
fight, and that is what "between an elite and a boss" turned out to mean
mechanically.

**Paying for it out of the fight cards was the conservative choice on
purpose.** The row could have been taken out of the deck proportionally,
which would have cost roughly half a rest and half a shop per zone. Every
run-economy number this project has measured since Batch T — gold earned
and unspent, rests offered versus taken, shops walked past, rune
acquisition — is anchored to 5/5/3. Changing a structural thing and an
economic thing in the same batch means the next measurement cannot tell
you which one moved. So the mini-boss is paid for entirely in fights, and
the economy dials are byte-identical.

**Reliability perfects, continued.** Batch AG converted Wildstrikes and
wrote down why: on a wide, swingy ability, magnitude on top of variance
is just more variance, while removing the roll is something the player
can feel and plan around. This batch applies that to seven more, and the
useful discovery is that the rule *finds bugs*. Triple Shot had
`multi_hits: 2` and an empty `perfect_text`, which meant it fired two
arrows and a Perfect silently added a third that no tooltip mentioned —
an ability called Triple Shot, firing two. Nobody would have found that
by reading the file; the rule found it by asking "what magnitude does this
Perfect add, and can it go?"

**One escape from the boss immunity, spelled out at the call site.** Two
of the eight perfects buy their way past a rule the whole game leans on
(bosses shrug off Stun until Broken). The tempting implementation is a
name check inside `_apply_status` — and it would have been three lines
shorter. An explicit `force` argument costs a parameter and puts the
exception where a reader can see what bought it, which matters more for a
rule that is load-bearing for boss design than for one that is not.

## The opening pick offers a rune for your spec (Batch AF) — 2026-08-04

**The lever was never weak; the thing it was allowed to offer was.**
Batch AE shipped the starting rune and measured it delivering 0.49 spec
runes per hero against the 1.18 projected. The obvious reading — the
lever is too small, make it bigger — was the wrong one, and AE's own
diagnosis said so: the ordinary roller put a spec-scoped rune among the
three only 36–42% of the time, and the sim's policy took one at exactly
that rate. The policy already preferred a spec candidate. It was taking
one *whenever there was one*. The ceiling was the roller's hit rate, and
no amount of magnitude on the entries would have moved a number that was
really about how often they were on the table.

That is worth writing down because three batches went the other way.
AA, AB and AD all asked whether the authored pool was strong enough, and
AD's honest answer — power and dilution are two factors of one product,
each masking the other — still framed the fix as a magnitude question.
Raising an offer rate beat three batches of arguing about magnitudes,
and it cost one opt-in parameter.

**Guarantee, not weight.** A weighting would have nudged a probability
and left the outcome mushy — sometimes your spec rune is there, usually
it is, and the player never quite learns what to expect. A guarantee
makes the opening pick a reliable *question*: do I take the rune written
for my spec, or the generic one that is stronger right now? That
question is worth putting in front of a player in their first ten
minutes, and it can only be asked if it is always on the table. The same
reasoning is why the guarantee is one candidate and not two — a triple
of spec runes is not a question, it is a menu.

**Opt-in and defaulted off, because the roller is shared.** The elite
cache calls the same function, and a guarantee that leaked into it would
have been invisible until a Matrix row drifted several batches from now.
The parameter defaults to off and exactly one caller arms it; the test
asserts that by seeding the RNG and replaying the pre-AF loop against
the default path, because "it looks the same" proves nothing about a
random roll.

**The fallback is silent on purpose.** If a hero's spec has no eligible
entry — an unmet `requires_ability`, a spec whose set is exhausted — the
pick falls back to an ordinary roll of three. No error, no empty slot,
no half-filled triple. A guarantee that announces its own failure to the
player is worse than one that quietly degrades to the thing that came
before it, and the sim reports the fallback count so the failure is
visible to the designer instead.

## The tester's workbench (Batch AC) — 2026-08-04

**A debug tool that can reach a shop makes some summaries lies, and the
summary is the alpha's feedback channel.** That is the whole reason the
honesty flag shipped in the same batch as the capability rather than
after it. Batch Z built the run summary specifically so a tester can
paste a wipe report straight back as feedback — depth, build, damage
split, economy, what killed them. It is telemetry-grade data with no
telemetry to build, and its entire value rests on the reader being able
to trust that the numbers describe a real run. The moment a tool exists
that pours +200 gold into a run or teleports the party into a shop, some
fraction of those reports describe something else, and nothing on the
page would say so. A designer reading twenty pasted summaries has no way
to tell the three poisoned ones apart.

The flag costs one boolean and two lines of code, and it is written at
the top of each debug dispatch rather than on each item — seven write
sites would eventually become six, and the one that got forgotten would
be the one a tester used. Once set it never clears, including when a
check item is unchecked, because "I turned it off again" is not the same
claim as "this run was clean". A tool whose safety depends on the tester
remembering to be careful is not safe.

**Why free travel books its tally and a summoned node does not.** These
look like the same feature and they are opposites. Free travel puts the
party somewhere the map would not have let them go — but once there,
they really fought that fight, at that tier, and really spent that gold.
Suppressing the record would produce a run whose ledger disagrees with
its own history, which is a worse lie than the one the flag exists to
prevent. A summoned node is the reverse: the party never went anywhere,
the board is untouched, and the fight happened in a kind of parenthesis.
Booking it would silently inflate the economy line of a report someone
is going to read as data. The rule that falls out is simple — *record
what happened to the party, not what the tester conjured* — and it is
also why dying in a summoned fight ends the run but does not count as a
cycle lost.

**The event picker is the item that justifies the batch.** The other
tools save time; this one enables something that was previously
impossible. Events draw at the door, filter by requirement, and never
repeat within a run, so a designer could not choose which event to look
at, could not see one twice, and after three visits a zone had none left
to give. Authoring an event and then being unable to look at it is a
content pipeline with no feedback loop in it. Making
requirement-*failing* events selectable is the same argument pushed one
step: the branches a designer most needs to see are the ones the game
normally hides, and the event screen's own guards still run, so nothing
is being faked — only reached.

And once any event is addressable by id, a headless test can walk all of
them. That fell out of the picker for free and is the first real
coverage the events vocabulary has ever had; it is worth noticing that
the *testability* was a consequence of the *tooling*, not a separate
piece of work. Data-driven systems trade a compile-time error for a
silent one, and the price of that trade is a sweep that exercises every
row of the data.

## Hunter rune sets and a Shieldwall rework (Batch AB) — 2026-08-03

**Shieldwall and Interpose were one verb pointed in two directions.**
Both granted `shield_charges`; both fully negated the next attacks; one
aimed at the Warden and one at everyone else. Two abilities, one idea —
and the self-directed half was strictly the stronger of the two, because
a charge spent on the Warden is spent on the unit the enemies are
already taunted onto. A kit that spends two of its five slots saying the
same word twice has one fewer thing to say. Interpose keeps the
guarantee, because covering the *line* is the thing only a tank can do
and it has no substitute. Shieldwall gives the guarantee up and becomes
a stance: +25% Block chance, two turns. He guarantees safety for the
party and gambles for himself.

**Why the gamble is not simply a smaller guarantee.** Tenacity and Rally
feed on Heavy Plating blocks specifically, and Shieldwall's charges
never triggered them — a charge *bypasses* the block roll rather than
winning it, so the Warden's two payoff talents sat idle through exactly
the turns he was most protected. Moving the bonus into the roll changes
what a block IS: every block Shieldwall buys is a Heavy Plating block,
so it grows his max HP and rallies the party's healing. He trades hard
denial for an engine. That is the whole ability, and it is why the trade
is written into the ability description rather than left for a player to
discover — a trade nobody can see is not a trade, it is a nerf with
extra words.

There is a second-order effect worth stating because it is a real cost,
not a bonus: Heavy Plating's climbing bonus resets on any Block, so more
blocks mean a higher floor and a shorter climb. His mitigation gets less
spiky and more even. Whether that is better is a playtest question, not
a sim question.

**A note on what the measurement can and cannot say.** The Warden-party
rows below show damage-prevented attributed to him falling by roughly a
third — which is exactly what trading three guaranteed blocks for a 25%
chance should do, and it is the honest headline. What those rows CANNOT
show is the other half of the trade, because a standalone sim spends no
talent points: Tenacity and Rally are not in the party at all, so the
engine the ability now feeds is switched off in the very measurement
used to price it. The number is real and it is also only half the
ledger. The other half is measured in `test_shieldwall.gd`, where the
stance is isolated and its blocks are shown to drive Tenacity directly.

**The fossil.** The `raw *= 0.75` branch was Shieldwall v1 — a
party-wide percentage ward Batch G replaced and Batch Z later found
still sitting in the damage path. Deleting it is hygiene, not a change:
no ability, enemy or rune carried the specials that applied it. Worth
recording *why* it survived two batches — it read like a plausible
mistuned version of a live ability rather than the corpse of a dead one,
which is the general shape of the risk. A vault comment that names what
was vaulted (this one did) is what made the call decidable.

**Zero new machinery for twelve runes.** The Hunter sets add no cfg
fields at all — the budget was four, Batch AA spent one for
twenty-four, this one spends none. Every entry rides a talent counter
that already has a read site. That is not thrift for its own sake: a
rune whose effect flows through an existing talent's code path is a rune
that cannot silently do nothing, because the talent proves the path
works.

**The traps this class posed, and what was done about each.** The
Beastmaster's numbers land on up to three bodies — companions inherit
his armor at summon and per-beast terms count twice under The Pack — so
his scarred rune puts its *cost* on armor (-8%) and its upside on Quick
Shot, which is his own body only. The multiplication is named in the
rune's own text ("every beast he calls wears his plate") rather than
left as a hidden tax. The same property has been true of the class-wide
Wolf's Hunger rune since Batch X and was never written down; it is
written down now. No Hunter rune carries a healing term, deliberately:
Ancient Pact makes `no_heals` reject all healing, so a healing-flavoured
Beastmaster rune is a dead rune for anyone deep in Devotion — the same
silent dud as an unowned ability name, reached through a talent instead
of a kit. The Survivalist's meter lives on the *enemy* as Poison stacks,
so his runes write enemy-side effects and were not forced into the
second-resource mould the other eleven specs share.

**Two Sharpshooter runes deliberately write Focus ceilings.** Batch AA
moved the ceiling derivations below the rune-apply block specifically
because "the Hunter batch would have hit this on Focus", and then had
nothing in the pool that actually wrote one. Deep Sight (cap 150) and
the Long Draw (opens at 60) are the first runes to exercise that fix for
real, which is why `test_runes.gd` now also asserts the pool CONTAINS
such a rune: an ordering assertion guarding a road nothing drives on
proves nothing.

**Two known partial overlaps, stated rather than hidden.** The Deep
Bond's ceiling term does nothing for a Beastmaster who took Lone Bond
(cap 8) or Wild Rotation (cap 2), because those talents *replace* the
ceiling rather than add to it; the Deep Sight's cap does nothing for a
Sharpshooter running Spray of Arrows (cap 50), for the same reason. In
both cases the rune's other term still applies, so neither is a silent
dud — it is the ordinary case of a rune being worth less to a build that
already went that way, which is the per-lane rule working. It is written
down here so a later batch does not rediscover it as a bug.

**No epic in the Hunter twelve, on purpose.** Rarity means kind here,
not magnitude: epic is reserved for granting an ability, changing a
damage type, or inverting a rule. Nothing in these sets does any of
those, so calling one epic would have been a price tag pretending to be
a category. Five of the nine existing spec sets have no epic either.

## Mage and Cleric rune sets, and a forfeit (Batch AA) — 2026-08-03

**SEVERED AT BATCH EM AND KEPT AS THE RECORD OF WHY IT WAS AUTHORED THIS
WAY.** The charter disconnects runes from the talent trees, so a lane
rune no longer writes that lane's counters and the asymmetry described
below is gone. The paragraph stands because it is the argument the
charter overrules, and a reader finding flat runes later needs to know
the cost was measured. See the EM section at the top of this file.

**Why one rune per lane is a mechanism and not a hope.** Batch X built
the rune system and left the obvious question open: what stops an
authored pool from becoming twelve slightly different damage stat
sticks? The answer is the authoring rule, not the machinery. Each spec
gets exactly one rune per talent lane plus one that pays for splashing
out of a lane, and each lane rune writes that lane's *own* counters. A
Pyromancer who has sunk his points into Detonation and finds the
Kindling rune is being handed the top of a road he did not take — the
rune is worth taking precisely because it is off-build, and it is worth
*less* to the player already deep in Kindling, who has the talent
version. That asymmetry is what makes a rune a build decision rather
than a power increment: the same rune has different value to two heroes
of the same spec, decided by where their points went. The splash rune is
the counterweight — one term from each lane, so the player who wants
breadth can buy breadth instead of being forced sideways. Without the
per-lane rule the pool converges on "whatever is numerically largest"
and every hero of a spec ends the run with the same three runes, which
is the outcome the whole system exists to avoid.

**Why the counters are stacked and not duplicated.** A rune writing
`entropy_ranks` gives the Occultist the Entropy talent's effect at one
rank, and stacks with the talent if he owns it. That was Batch X's
design and it is the reason this batch needed only ONE new cfg field for
twenty-four runes: the lanes are already a vocabulary of small, read
effects, and a rune is a way to buy one word of it out of order. The
alternative — bespoke rune-only fields — would have meant twenty-four
new read sites in battle.gd, twenty-four chances for a silent dud, and a
second parallel effect vocabulary that drifts away from the first.

**BATCH EM TOOK THE ALTERNATIVE, AND THE PRICE THIS PARAGRAPH QUOTED WAS
THE RIGHT PRICE.** The charter left no choice, and the cost came in
almost exactly where it was predicted: **47 new fields, and 97 statements
across nineteen scripts that now read a pair** — `check_em` §2 derives
both numbers every battery run — not twenty-four. **The "twenty-four chances for a silent dud"
was the accurate half** — a re-key leaves the payout arithmetic obvious
and the GUARD above it silent, and one such guard was measured paying a
100g rune nothing 400 times out of 400 before it was widened. What the
paragraph could not foresee is that the second vocabulary does not drift
from the first, because `rune_X` is read *at the same site* as `X` and
`check_em` §2 fails if any statement reads one without the other.
`entropy_ranks` is, fittingly, one of the three clauses that could not
be moved at all.

**Why the mage sets trade in element and the cleric sets trade in
direction.** The Pyromancer and Cryomancer are deliberate mirror images,
each armoured in his own element and soft to the opposite, so their
interesting runes are the ones that push on that identity rather than
adding damage: the White Flame thins the *resistance* his fire meets
(the one place the mirror actually bites) and charges him max health for
it. The Cleric's three specs are three answers to the same problem —
Holy restores, the Devout prevents, the Occultist siphons — so every
cleric splash rune carries a healing-flavoured term, letting each of the
three reach a little way toward *restoring* without becoming the
healer. Reaching toward a neighbour is the interesting direction; being
able to replace a neighbour is not.

**What the measurement actually said, and why it does not mean the
entries are weak.** Twenty-four runes moved nothing beyond noise —
completions, damage shares and contribution shares all land where the
control put them, and Holy in particular reproduces her Batch W numbers
almost exactly. The tempting conclusion is that the entries are
underpowered and the next lever is bigger numbers. The measurement does
not support that, because it cannot: the party buys about 2.4 runes a
run and picks a few from elite caches, spread across four heroes, and
this batch roughly *tripled* the mage and cleric spec pools. Deepening a
pool without changing how many draws a hero gets makes each individual
entry rarer, not stronger — a given Holy now carries one or two of her
four. If rune power is ever the thing to move, the honest first question
is whether heroes see enough runes for authored power to be legible at
all; raising numbers to compensate for a draw rate would be tuning the
wrong dial and would land badly the day the draw rate changes.

**Why the Arcanist and Occultist scars are not paid in blood.** Both
already bill their own health as a resource — Resonance charges +5%
damage taken per stack and Arcane Cannon recoils 15%; the Occultist's
Leech lane and the Pact of Flesh / Dark Barter choice are literally his
body traded for the party's. A scarred rune that adds damage taken
*compounds* with a cost the spec is already paying, and at the wrong
number it converts a ramp into a coin flip. So the Arcanist's scar is
paid in Mana (his cooldown relief comes with a regeneration cut, and his
recoil relief drains the same pool) and the Occultist's is paid in heals
*received* — the chalice fills for everyone but him. The rule
generalises: a scar should cost a resource the spec is not already
mortgaging, or it stops being a trade and becomes a multiplier on an
existing risk.

**Why Holy's runes will look like they did nothing.** She was measured at
28% contribution off a 5% damage share. Any rune that improves her
improves a number the damage line cannot see, so the temptation is to
hand her damage instead, which would make her a worse Holy. Her set
buys healing throughput, an extra Mercy in hand, and — the epic —
Resurrection without the Mercy-lane investment. Judge them on the
contribution table. This is the same denominator lesson that made the
Sharpshooter's "38%" a stale artefact.

**Why an alpha needs an exit from a state the designer has deliberately
not fixed.** The endless-battle stalemate is a balance question, and it
is open on purpose. But "open" and "unescapable" are different things.
The guard that handles it is sims-only; a human who hits it — about one
in three testers doing five runs — can only force-quit, which costs the
run and arrives back as "the game froze" rather than as an opinion.
Forfeit does not resolve the stalemate and must never be described as if
it did; it converts an unrecoverable state into a recorded one. Ending
the run exactly as a wipe does is what makes it free of balance
consequence: forfeiting is strictly worse than winning, so there is
nothing to exploit and no number to tune. The reason picker is most of
the value — a forfeit with "this fight will not end" attached is a bug
report, and a forfeit with "not enjoying it" attached is the single most
useful sentence an alpha can produce. And the forfeit books its own
Profile bucket rather than a wipe, because the moment testers start
using the exit, a chronicle that folds the two together stops being able
to answer how often the party actually died.

## The map node economy (Batch Y) — 2026-08-03

**Why the map came before more tuning:** the map was documented as a
route-planning surface, but two generation rules made that aspirational.
The 70% adjacent-link roll left most nodes reaching one or two nodes —
measured, **53% of nodes reached exactly one** (worse than the 30% the
rule implies, because edge columns could roll an out-of-range neighbour
and end up with nothing). And the 30-card deal was blind to position:
nothing guaranteed a rest in the back half, a shop before the boss, or
an elite anywhere near your path. Measured before the change: **1.58
reachable nodes per step and a real choice on 34% of steps**. A map
that offers one reachable node most of the time is a corridor with
decoration — the player is walking, not routing, and every system that
assumes routing (rest economy, elite snowballing, shop timing) quietly
under-delivers. That was Batch U's rest finding in different clothes:
the deck said 5 rests per zone, the walk could reach about half.

**Why constraints on the deal rather than a smarter deck:** the deck
composition (17/5/5/3) is a tuned quantity; what failed was *placement*.
Constraining the deal (no three-of-a-kind tier, recovery spread across
both halves, a shop in the boss run-up, an elite floor) keeps the
composition intact and only removes the degenerate arrangements. The
route guarantee — one walkable route touching two rests, a shop, and an
elite — is checked with a graph walk at generation, because nodes
merely existing is a suggestion, not a plan.

**Why this is an alpha batch, not a balance batch:** the target is a
rough playable alpha — a build a human can sit with for a couple of
hours and form an honest opinion about whether the game is fun.
Legibility and agency are the deliverables; wider reachability makes
the game easier as a side effect (more rests and shops get taken), and
that is *reported, not compensated for* — Batch T still owns the
difficulty numbers and the designer closed difficulty pending human
playtesters. Same logic for the **Wanderer** road: at current numbers
almost no runs see zone 3, so almost no honest feedback about a third
of the game exists. Wanderer is one multiplier folded into the zone
ladder (one number, one read site, trivially removable), labelled a
testing affordance everywhere it appears, and defaulted off in every
sim so no baseline row can be contaminated.

**Why the tooltips say what the event does not:** rests and shops now
state exactly what they do (the rest quotes its real heal percentage,
relics included) because a tester's first read of the screen should be
"these are my options." The event stays "???" on purpose — but the
tooltip *says* it is unknown instead of staying blank, because "the
designers didn't write this" and "this is a mystery" read identically
as silence.

## Runes become a build system (Batch X) — 2026-08-02

**Why an authored pool and not a bigger generator:** relics got a
19-hook vocabulary and 25 authored entries; events got 12 verbs and 16
authored entries; runes had six stat templates and a rarity multiplier.
The design work simply never happened there. Generated numbers can make
a hero bigger; only authored trade-offs make two runs *different* — the
same precedent that carried relics and events. The batch was cheap for
one reason: `Talents.apply_payload` already had every branch the system
needs, so authoring became a JSON edit, not new machinery.

**Why rarity means kind rather than magnitude:** ×1/×2/×3 on a stat
stick is one decision repeated three times at three prices. Common =
stat, Rare = alters your abilities, Epic = changes a rule gives each
tier its own *question*, and the zone-slot weight shift (60/30/10 →
25/45/30) means the answers get more interesting exactly as the run
deepens.

**Why slots grow with the run:** every prior batch measured the same
wall — zone 1 roughly right, runs die in zones 2–3 against a ×2.2 base
multiplier, with no in-run power source that keeps pace with depth.
Nodes are +2% linear, talents are bounded by the tree, relics never
grow. A third and fourth rune slot is depth-scaling power that is also
a *decision* each time, and it rode ahead of the pool so the two levers
could be measured apart.

**Why one rune per talent lane plus a splash-payer:** the lanes already
exist and are already named on the party screen, so hanging runes on
them makes build variety structural rather than hoped-for — the
Berserker who finds the Bloodletting rune plays a different run from
the one who finds the Fury rune, and both are legible.

**Why scarred is a flag, not a rarity:** a downside is a modifier on a
promise, not a tier of power. Pricing scarred *below* clean makes the
trade visible in the shop before the tooltip is ever read.

**Why the elite drop became a pick of 3:** elites are the reward the
map is supposed to be routed toward, and a random rune on a random hero
was the least agency in the game. The candidates roll at drop time and
are stored, so save-scumming a screen open rerolls nothing.

## Closing the difficulty gap (Batch T) — 2026-08-01

**Why the curve had to move and not the heroes:** across a zone, enemy
power grew ~3.5x — budget 4.5 → 11 average compounded with tier scaling
— against the party's ~1.12x from node scaling. The counterweight the
economy assumed (roughly 35 talent points a run) was gated behind
surviving long enough to earn it, and runs died at tier 5 holding 2.8
points per hero. That is a feedback loop, not an offset: attrition
throttled the very income meant to answer the enemy curve, which is why
small hero-side nudges could never move it and the batch attacked the
enemy curve first. The proof is in the income column — untouched by any
stage, it rose 3.8 → 9.3 points per hero per run purely because the
party lived longer, and those points are what carried runs deeper still.

**Why the ladder is a ramp:** two discontinuities over eleven tiers put
40 of 50 wipes on the first step. A player reads a difficulty cliff as
their own failure; a slope they read as the game escalating. The boss
node keeps its old band on purpose — the step INTO the boss chamber is
the one place a cliff is the message.

**Why the first fight no longer starts hurt:** the awakening raised the
ceiling but not the water line — a promotion that arrived pre-wounded.
Correctness, not tuning; it shipped first and measured separately so
the tuning stages sat on an honest baseline.

**What was deliberately left:** tiers 1–2 read above the 1.0–1.3 band
(gentle onboarding vs the metric's letter) and tiers 9–10 below it; the
skipped talent-income stage is the record that the mid-band no longer
needed it. Where the difficulty line belongs — the floor bot reaches
the zone-1 boss in 40% of runs, clears the game in 4% — is the
designer's taste question, not a solved equation.

## Swordmaster stances (Batch D) — 2026-07-28

**Why the passive had to change:** the old Seasoned Fighter was a
stance switch the player couldn't switch — HP decided which side was
live, so it was a consolation prize: healthy, have damage; hurt, have
armour. Nothing to build around, no skill expression. A master of
technique who cannot choose his own guard is backwards; the fantasy IS
the choice of guard.

**Why each stance carries a downside** (+10% taken / −10% dealt): if
Aggressive were strictly free damage, Defensive would be the only
"decision" and only when dying — the old passive with extra steps. The
downsides make the swap a trade at every health total.

**Why Guard Change isn't a free action:** actions that don't consume a
turn need engine support that doesn't exist, and a full-turn swap is
too dear in a 7–9 round fight. So the swap does double duty — stance,
15 BD, 15 Rage — at 1.5 initiative. If playtesting still finds it too
expensive, the fallback is building true free actions (flagged, not
guessed at).

**Why the BD auto-targets the highest Break meter:** the ability takes
no target so autoplay can never hang on a picker (the sim-hang rule),
and thematically the swordsman presses the opening he already made.
Un-Broken only — BD on a Broken enemy is a dead stat.

**Why he gets a 12% parry BASE:** seven tree nodes touch parry off a
5% base, so their payoffs almost never fired — over-invested,
under-rewarded. Raising the base makes every parry node and both
counter-attack payoffs live without touching them (that's Batch E's
job). Stat identity mirrors the Warden: one Block-stat character, one
parry-stat character.

**Why 165 HP / 22% armor:** between the Berserker (175/15, glass
brawler) and the Warden-to-come — the technician reads as the middle
warrior at a glance.

**Why the ability exists:** Blood Frenzy rewards being low, but nothing
in the kit let him *choose* to go low — enemies decided when he got
strong. Blood Price is the throttle. Costing **current** (not max)
health makes it cheap as an opener and a real gamble when low: the
same button reads differently at 175 HP and at 50.

**Why it can never kill him:** a self-execute button on the party's
aggro magnet is a trap for new players and a degenerate bot line in
sims. The 1-HP floor keeps the gamble in damage-taken space, where the
Frenzy floor already banks it.

**Why Wildstrikes' perfect moved to bleed:** a bleed spec's perfect
should pay in bleed. The +50% BD ride came free from the generic aoe
perfect rule, not from a design decision.

**Sim note for the next conversation:** hero deaths/battle rose 0.34 →
0.42 with the rotation casting Blood Price 1.7×/battle. Self-inflicted
damage on the aggro magnet was the predicted cost; whether 0.42 is
acceptable is a designer call, not a code fix.

## Berserker rework — 2026-07-27

**The core problem:** Blood Frenzy read his own HP, Bleed read enemy
meters, Rage read neither — three systems that never talked to each
other. And nothing in the kit let him choose to go low, so enemies
decided when he got strong. A Ramp archetype with no player-controlled
ramp is a passenger.

**Blood Frenzy floor (half the peak, never falls):** fixes two faults at
once. Bloodlust healed missing HP, which deleted the passive it was
meant to support — the kit fought itself. And "Ramp" didn't ramp:
missing-HP scaling doesn't compound over a fight. The floor makes each
dive ratchet permanently, so healing banks the gain instead of erasing it.

**Armour 25%→15%, HP 154→175:** effective HP is 154/0.75 = 205 versus
175/0.85 = 206. Survivability unchanged within 0.3%; what changes is
texture — bigger visible pool, chunkier hits, more Frenzy runway, more
Rage from being hit.

**Frost −0.15, not the standard −0.25:** a hero eats far more attacks
per fight than any single enemy, so a full-strength vulnerability
compounds much harder on him.

**Bleedout resets the bleed meter,** which deletes the scaling that
Crushing Blows and Battle Shout both read — the payoff punished the
setup. The Bloodletting lane is being split into "keep wounds open"
versus "burst them" so the reset becomes a choice rather than a bug.

**Berserker lanes (Batch C):** Bloodletting now pays at the burst four
ways — heal, Rage, transfer, and a permanent damage ramp — so the
meter reset the previous note flagged becomes a choice rather than a
loss. No node was deleted in the re-spec: ids are save-keys, and a
re-spec that renames beats a refund that orphans. The dull dials went
first because two were literal duplicates of neighbouring nodes
(Gushing/Savagery, Feast/Bloodcraze), and a duplicate is a wasted
decision. Scent of Blood is the one node that compounds over a fight —
a "Ramp" archetype was strangely missing one. Scar Tissue deepens the
Batch A floor rather than adding a new number: talents near a passive
should make the passive read better, not longer. Undying Rage reuses
Hold the Line's death-refusal instead of a second code path — one
rule, two doors. Measured Rage moved beside Reckless Fury because an
exclusive pair split across lanes reads as a bug: the player must see
both doors in one column.

**Swordmaster (Batch E) — one loop, not three hobbies:** the kit held
parry, stun, and Break as parallel interests until the boss
stun-immunity rule turned them into one machine — Break is the key,
stun is the door, the Broken window is the room. Everything now serves
that loop: Pommel's stun went from a coin flip to a promise (priced in
Rage and cooldown, not odds), Shatterpoint is the moment he chooses to
turn the key, and its free Overpower drives through the door the
instant it opens. Overpower used to peak just before the Break and
fall off a cliff when the meter reset; the hold-them-Broken rider
makes it good on both sides of the Break, so a one-turn window becomes
a window worth building toward. Lunge reads the stance instead of a
health threshold Batch D made vestigial — the player picks the wound,
and Guard Change gets a second reason to exist. Execute answers to the
loop too: a capstone should pay off the spec's own setup, not stay a
generic low-HP snipe.

**Swordmaster tree (Batch F) — the engine finally got a lane:** Duelist
and Poise were the same lane twice — six nodes all answering "what
happens when I'm hit" split across two columns — while not one node in
all 24 touched Break, the spec's entire engine since Batch E. A tree
should mirror the kit's verbs, so all parry consolidated into Poise
(where High Guard already lived) and Duelist became Breaker: fill the
meter, then live inside the window. The stance exclusive died in
Batch D for the same reason the new one lives in Breaker: exclusives
are only interesting when both doors are real builds of the SAME plan,
and Punishment ↔ Off Balance is exactly that fork — pile the Broken
payoff into one button, or spread it across the kit. Deflection is the
tree's most important single node: parry was melee-only, so a 12%-base
stat with six feeding nodes did nothing in half the game's fights —
one rank turns a dead cluster into a build. Bracing rekeys Defensive
stance from "takes less" to "cannot be moved," which is what raising a
guard means. Tempo pays the player for pressing Guard Change, the
button the whole spec turns on; the bot now pivots on cooldown when
healthy for the same reason. Guard Breaker is the Breaker thesis
stated as a win condition: the meter half-refills on recovery, so the
guard never truly returns.

**Warden kit (Batch G) — reliability is the tank's agency:** Block was
his identity and he had no say in it: a flat 20% roll, with four
talents paying off on Block — heals, max-HP banking, party healing,
stuns — that a bad streak could simply switch off. That was the same
fault the other two Warriors had, and it lands hardest on a tank,
because the tank fantasy isn't gambling: the party needs to KNOW he
will hold. The pity ramp (+8% per unblocked hit, reset on any Block)
deliberately doesn't let him choose the moment — that would undercut
Shieldwall, which IS the chosen moment — it guarantees the moment
arrives on a dependable cadence, roughly every third attack, that a
party can be built around. The chip shows the live total because a
promise only reads as a promise if the player can watch it being
kept. Shieldwall graduated to the base kit for the same reason: a
spec's one point of control over its signature mechanic cannot live
behind a talent wall. Interpose adds the verb every tank kit in the
genre is measured by — take the hit FOR someone — and rides the
existing Shieldwall-charge machinery, so the purest tank moment costs
no new systems. War Stomp's perfect finally got a payload because the
ability's real cargo was always the party refuel, not a 75-Attack
character's damage. The stat block (200 HP / 32% armor / Con 130 /
fire+frost plate with an arcane hole) makes the three Warriors
unmistakable at a glance — the Berserker is the pool, the Swordmaster
the blade, the Warden the wall — and the arcane hole keeps the wall
honest: enemy casters have a real line on him.

**Warden tree (Batch H) — a tank can't spend damage:** half the
converted tree was damage nodes on a 75-Attack character. Iron Will's
old payoff — +45% of a number that small — was about fourteen damage
at full investment: mathematically a bonus, experientially a shrug.
Every offensive payload was therefore converted into a currency a
tank actually banks — mitigation (Iron Will now takes 4%/rank LESS
per debuff, so being covered in filth is armor, same name, same
fantasy, working direction), Break pressure (Bruising Guard turns
the most-attacked character into a quiet Break engine for the whole
party), threat (Provoke widens the taunt; Grudge aims his remaining
damage at whoever he holds), and party protection (Shared Vigil pays
the party for keeping HIM healthy, which makes healing the tank feel
like healing everyone — the right incentive loop; Steadfast is the
lane's thesis in one node: he eats what would have killed you).
Battered Not Broken exists because a Broken unit cannot Block at all
— Broken doesn't just hurt this spec, it switches its identity off —
so blocking now works to hold that fate off, and the Immovable
capstone removes it outright (precedent: the Devout's Bulwark of
Fortitude). Vengeful Guardian is once per TURN, not per block: at his
block rate against a full field, per-block would be a free rotation.
The Spite ↔ Bruising Guard exclusive is in-lane where a fork reads
as a choice; the old cross-lane pair read as a bug and is gone.

**Cleric stat blocks (Batch I) — max HP is an output stat:** for every
Cleric spec, maximum health sets output, not just survivability,
because the whole class heals in percentages of the caster's own
maximum — Heal 40%, Renewal 15%/tick, Divine Shield 30%, Afterglow,
Healing Pulse, the Faith release, the Ruin detonation, Dark Pact's
regrowth. So the pools were set tall (150/175/155 against a 121 class
base) and the armour spread carries the identity instead: the Devout
wears 18% as the armoured shrine, the Holy 10% as cloth, the
Occultist 8% because he already pays for power in blood. The Devout
is the tallest BY DESIGN — his bulk is the party's bulk. The
Occultist's planned −20% holy weakness died in the roster audit:
nothing in any warband deals holy damage, and a vulnerability that
never bites is flavour text wearing a stat's clothes. Fire replaced
it — the only swap that keeps every entry in his resist block live
somewhere in the run (shadow vs hexers, nature vs both forests, fire
vs the burn zone) — and it reads right: the cleansing flame is what
corruption should fear.

**Holy lanes (Batch J) — the tree finally touches Empower:** six of
twenty-four nodes were "deepen another node," and two of the three
capstones were +2 ranks of something already owned — a capstone should
be a new way to win, not a bigger number on a thing you have. And
nothing anywhere touched Empower, the ✦ spend-a-stack-forgo-the-perfect
toggle that is the most interesting decision in her kit (the same shape
as the Swordmaster's Break having no lane before Batch F). So Mercy
became the lane that runs the economy end to end: Zealous Light fixes
the cold open (she started every fight at zero — Hymn uncastable on
turn one, the held-stack bonus nonexistent), Ardor turns Empower from a
surcharge into a rhythm (bank to the threshold, spend freely above it —
holding was already rewarded, so the threshold is a live choice, not
bookkeeping), and Avatar of Mercy makes the engine unconditional. The
Radiance fork asks one question — what happens to healing that would
have been wasted? — and answers it twice: Cascade pays crit investment,
Overflow pays raw output. In-lane, where a fork reads as a choice; the
old cross-lane Zealous ↔ Serenity pair read as a bug and is gone.
Serenity itself became the safety net's signature (a guaranteed
once-per-battle save beats a passive -8%), checked AFTER a unit's own
death-refusals so the Berserker's rage still gets its moment. Living
Sanctum echoes single-ally healing only — Hymn already IS the party,
and an echo that echoed itself would be a balance loop, not a fantasy.

**Devout lanes (Batch K) — Faith gets its second source:** Conviction
described a party-wide system that had exactly one single-target
source on a 2-turn cooldown — Divine Shield's absorbs — so most of
the party sat at zero Faith for most of every fight, and Blessing of
Zeal doubled a gain its target never had (the bot shielding the
weakest while kindling the hardest hitter meant the two abilities
never even met). Fervor is the batch: Faith drips off Consecrated
Ground, party-wide, riding a base-kit cast rather than a talent — the
passive finally behaves like its own description, and the ground is
worth casting for more than its mitigation. The lanes reorganize
around subjects instead of accidents: Bulwark owns the shield (Faith
comes FROM it — a shield lane and a Faith lane were one idea split in
half), Faith owns the stacks, Zeal owns everything else he casts. The
Stalwart ↔ Bastion fork moved in-lane and asks the shield lane's only
real question — bigger, or more often? — and "more often" doubles as
the second fix for the one-source drought. Cleansing Waters and
Healing Pulse key off either banner now because three nodes riding a
node inside their own lane meant skipping Sacred Resolve killed
nearly half of Zeal. Purity exists because doubled Faith gain should
carry a Faith source with it; its shield goes through the same grant
path as every other so the divine flag (the Faith trigger) can never
be forgotten. Apostle parks the party at maximum Conviction and turns
every absorb into a heal — the win condition the Faith lane was
pointing at all along — and Judgement gives a support spec a seat in
a damage party by paying out the one currency he never touches:
Break pressure, straight into the Swordmaster's loop.

**Occultist lanes (Batch L) — three good ideas, one loop:** the
07-24 rework left him the most mechanically complete spec in the game
— Ruin, Psychosis, Decay, Bewitch and Hysteria all interlock — but the
three lanes never fed one another: Madness turned enemies on their
fellows, Ruin built toward detonation, Leech converted suffering into
health, and nothing converted madness into Ruin or either into
healing. Delirium and Cackling Mirror are the batch: a maddened enemy
striking its fellow now marks the victim with Ruin and pours a share
of the wound into the party, so the tree's flashiest moment (an enemy
turning) advances the meter AND the health bars — three lanes running
one loop. Entropy exists because he is a Pressure spec and the mark
should grind on its own — and because a Ruin engine that emits Break
damage buys him a seat next to the Swordmaster the way Judgement did
for the Devout. Whispers is a reliability fix disguised as a dial: at
50%, half of every Psychosis was a wasted turn and the lane felt like
a coin, not a plan. The exclusive moved in-lane (Pact of Flesh ↔ Dark
Barter) onto the one ability where he trades his body for the party's
— pay less, or get more — because a fork should be a question about
ONE thing. Avatar of Ruin is the natural end state of a lane built on
filling a meter (the maxed target becomes a recurring bomb, kept safe
by construction: seeded Ruin only primes, and primes only fire at
their bearer's own turn). Soul Glut makes the "lesser healer" real
through his own mechanic rather than borrowed Holy tools — every
hero's strike into a Ruined enemy is party sustain — keeping the
healing philosophies distinct: Holy restores, the Devout prevents,
the Occultist siphons.

**Mage stat blocks (Batch M) — the Arcanist carries the most health
in the class because his health bar is a resource, not a buffer:**
Resonance bills him +5% damage taken per stack (25% at 5, and
Overcharge pushes the cap to 8) and Arcane Cannon recoils a flat 15%
of the damage it deals back onto him — he pays for his own power in
health, the way the Devout's party pays in shields. So he gets the
biggest pool of the three (155) and the least armour (6%), with a
physical vulnerability because raw energy in robes stops nothing
that closes the distance. The Pyromancer and Cryomancer take no such
penalty — they are symmetrical glass cannons (135 / 8%), built as
mirror images: each armoured in his own element, soft to his
opposite, so it reads instantly on the warband resist card and a
fire warband asks the party a genuinely different question than a
frost one. The Cryomancer's 36% damage share was deliberately NOT
touched — that is the difficulty pass's job, where it can be
measured, not a change to smuggle inside a stat block.

**Pyromancer burn engine (Batch N) — the kit could not reach its own
passive:** Flamewave extended Burn without ever applying it (the
spec's only AoE could not start a fire) and Wildfire's spread was
strict-Adjacent, so corpses choked it — which left single-target
Fireball as the only reliable igniter and made Inferno Master's
five-burning-enemy cap physically unreachable. One clause fixes the
spec: Flamewave now ignites (2 turns to every enemy) and the whole
loop exists — Kindling builds the fire, Inferno profits while it
burns, Detonation cashes it in. Detonation stays a single-target
nuke on purpose: which enemy to cash in is the decision the player
makes, and hitting the whole field is a talent build (Chain
Reaction, Cataclysm), not a baseline. Wildfire keeps its identity
against Flamewave by scaling: Flamewave is a flat 2 turns to
everyone, Wildfire copies HALF of one stacked burn to everyone —
stack one target tall, then spread, is the combo the bot rarely
finds but a player will. The 50% sim damage share is flagged, not
tuned: this batch's brief was making the loop exist; the number is
the difficulty pass's dial.

**Cryomancer (Batch O) — Permafrost now means what its name says:**
his own win condition needed 4 Chilled stacks on one target while his
main applier hit 2 random enemies, every reapplication reset a shared
3-turn clock so whole piles evaporated at once, and the freeze wiped
the stacks — the payoff destroyed the engine, the same fault the
Berserker's bleedout and the Pyromancer's detonation had. Permafrost
is ground that doesn't thaw, so the fix starts at the root: stacks he
applies never expire, which turns Blizzard's field-wide 1-2 stacks
from evaporation into preparation and makes every Frostbolt progress
that keeps. Razor Ice concentrates (three shards, one chosen target)
because Control means choosing WHO freezes; the freeze leaves 1 stack
(all 4 under Absolute Zero) so Hypothermia and Hungering Cold keep
ticking through the payoff; and a boss that resists the freeze keeps
sitting on its stacks, which converts the old wasted-freeze-on-boss
into a held threat that springs the moment it Breaks. The Frostbite
clause left the passive because −50% healing is dead weight against
the many warbands with no healer — Rime keeps it where it is chosen.
The 46% sim damage share (36% before) is recorded, not tuned: this
batch's brief was making the cold hold; the number is the difficulty
pass's dial.

**Arcanist (Batch P) — a ramp that doesn't flatline:** Resonance
built +1 per cast, capped at 5, and persisted all battle, so a Ramp
spec reached its ceiling around turn five of a 7-9 round fight and
then every further cast wasted its own mechanic — Backlash Ward paid
exactly once because it fired only on the TRANSITION to max, and the
one talent that fixed it (Unlimited Power) shouldn't be the price of a
spec not wasting its resource. Now every gain at the cap restores 15
Mana: the ramp keeps paying in a different currency once it can't pay
in stacks, and it fuels exactly the Cannon and Wrath casts a maxed
Arcanist wants to make. Stabilize was the other half of the problem —
his only risk lever consumed ALL stacks, taking him from +75% damage
to zero in one cast, which is why the bot only pulled it as a panic
button. It vents only the stacks above 2 now (the Berserker's Frenzy
floor, the Pyromancer's ember, the Cryomancer's remainder: spending
shouldn't delete the engine), a deliberate trade — the emergency
full-vent got weaker in exchange for venting often. The tree's new
exclusive is the sharpest fork the spec can offer: Arcane Ward (run
permanently hot, the penalty barely bites) against Still Mind (vent
constantly, venting costs almost nothing) — never stabilise, or
stabilise all the time. Suppressing Fire and Temporal Rift moved to
Overload because a Barrage ramp and a crit echo were never Control.

**Hunter close-out (Batch Q) — a visible node the player can never buy
is worse than no node:** the Beastmaster shipped three capstones and
one of them didn't exist, so take-one-of-three was really
take-one-of-two — every run that pushed 8 points into the Pack lane
hit a "Coming soon" wall at the payoff. The Pack now does what its
node always promised: two beasts at once, both striking, each with
its own meter and boon, a third call replacing the lower Loyalty.
The companion plumbing became an array with the single beast as a
one-element case precisely so no code path forks — the alternative
(a second named slot) would have meant two branches through every
companion site forever. Kill Command orders BOTH beasts because a
capstone should make the spec's signature button better, not pose a
bookkeeping question. The stat blocks close the last class without
them: the Beastmaster wears less armour than the Survivalist despite
similar Constitution because companions inherit it — his armour is
worn by up to three bodies. The Sharpshooter stays the flagged damage
outlier on purpose; with the win rate saturated at 100%, tuning him
now would be tuning blind. That's the difficulty pass's job.

**Fix the instrument (Batch R) — the 100% win rate was two hundred
copies of one easy fight:** every balance number the project has
collected came from `./sim.sh`, and `./sim.sh` never varied the
encounter. The hypothesis going in blamed the DOD_SIM_BUDGET default
of 6; the truth was one step worse — that default only applies when a
theme is forced, and the plain sim ignores the budget system entirely,
spawning the same hardcoded raider/chief/archer/archer lineup (power
7, unscaled, pre-dating the theme system) for every single battle. So
two hundred battles measured one easy early-game fight two hundred
times, with nothing varying but dice. A 100% win rate against that
lineup is correct and meaningless, and the ~85% target had no
encounter attached to it. The sweep exists so a win rate is always a
curve across the budget ladder, never a single saturated point — and
the first honest curve shows the game already gets harder with budget
alone, before enemy tier scaling (+4%/+5% per tier, which the sweep
deliberately excludes) is even in the picture. The companion finding:
heroes grow +2% per win while zone-1 warbands grow ~3.5x across the
ladder — the gap is meant to be closed by talents, trophies, and
relics, and whether it IS closed is now a measurable question instead
of a guess.

**Measure a real run (Batch S) — two instruments the tuning list was
waiting on:** damage share had only ever been measured against one
field size — the fixed four-enemy lineup, and then the sweep's pooled
report — while the flagged outlier (the Cryomancer at 45%) is an AoE
control spec whose share against a six-body Swarm and a two-body
elite band are different questions with different answers. The sweep
now breaks out damage share, average enemy count, and enemies still
standing at round 3 PER BUDGET, because field size is the confound
that makes the Cryomancer question answerable: a share that climbs
with enemy count is an AoE problem, a flat one is a numbers problem,
and those are different batches. And no tool had ever simulated the
progression that is supposed to close the enemy scaling gap — Batch R
measured warbands growing ~3.5x across a zone against the party's
x1.12 from node scaling, and the entire counterweight (roughly 35
talent points, trophies, relics, elite runes) had never once been in
a simulated fight. The run harness plays whole runs with progression
on both sides and measures the two power curves instead of modelling
them. Its bot is dumb on purpose — every choice is a fixed policy
printed in the report header, because a clever bot makes numbers
unattributable; shops buy nothing in v1 so the result reads as a
floor on real play, not an estimate of it. Whether progression closes
the gap is the central balance question of the game, and it now has a
measuring stick.

2026-08-01 — Batch U: an honest floor. The wipe cluster every tuning
decision leaned on was measured by a bot that walked past every rest
node into fights at 45% health — five of thirty map nodes are rests
and the old route policy treated them as a last resort behind combat,
so some unknown share of the tiers-4-7 cluster was a routing artefact
rather than a difficulty fact, and the two questions could not be
separated until the harness could play cautiously. The fix is three
route policies, deliberately dumb and one axis apart: greedy keeps
the old floor byte for byte so every prior number stays comparable,
default rests below 65% average party HP, cautious below 80%. One
number is a point; three are a band, and real play sits somewhere
inside it. The same batch retires the two loudest exclusions — shops
now buy (heal-first, then the priciest offer that fits, never dipping
below a 40-gold reserve so the next heal is always reachable; runes
only onto a free slot because the sim cannot visit a party screen)
and heroes drink a carried Health Potion when a turn opens below 35%
health. Both policies are conservative on purpose: they establish
that gold and items MATTER without making the bot clever enough to be
unattributable, and both flag off (DOD_SIM_SHOPS/DOD_SIM_ITEMS) to
reproduce the old floor. Nothing was tuned in this batch by design —
Batch T owns the numbers; this batch tells us what T's numbers mean.

## 2026-08-01 — Batch V: enemies that ask questions

Sixteen enemy kinds shared three special behaviours between them
(a shield, two heals), so fights had no decisions in them while the
heroes had nothing but: Burn into Detonation, Chilled into Freeze,
Ruin into detonation, Break into stuns — engines idling against stat
blocks. The rule for every new kind: pose a question a specific hero
spec is the answer to. Not a counter — a question; the player should
feel a reason to have BROUGHT someone. The Ritual Chanter asks "do
you commit to stacking?" (its cleanse strips the longest-lasting
debuff — one Chilled stack at a time, never the pile, or the answer
stops being a question and becomes a wall). The Ash Hurler asks "can
you interrupt it?" — the game's first telegraphed mechanic, and its
Constitution 90 IS the design: Breaking the wind-up is the
Swordmaster's whole loop given a reason to exist. The Bloodcaller
asks "what order do you kill in?" with no right answer — AoE feeds
it, focus leaves the warband standing. The Grave Totem asks "did you
bring the right damage type?" — trivially Broken, physically
resistant, and 50% soft to fire and holy, a resist puzzle whose
answer is party composition. The same batch caps mender-tagged kinds
at two per warband, counted by tag rather than by claiming pool: the
generator could previously roll three or four healers (2,007 such
warbands existed), and two heals plus a cleanse is a wall, which is
the one thing a question must never be.

## 2026-08-01 — Batch W: the outlier pass measures before it designs

Every simulation in this project had run the same four specs —
berserker, cryomancer, inquisitor, beastmaster, the default in
sim.sh, the sweep, and the run harness — so eight of the twelve
specs had NEVER appeared in a damage-share report. The number we
kept citing as the game's worst outlier (Sharpshooter 38%) predated
half the roster's rework and came from a party we no longer test:
we were tuning against a fossil. Rotation (DOD_SIM_ROTATE=1) exists
so a claim about a spec must come with a sample count attached.

Second, three specs were invisible rather than weak: damage share
was the only per-hero metric, so the Devout's 3–5% was an artefact
of asking a Warder how much damage he does. His work — barrier
absorbs, Faith mitigation, Break pressure — happened off the books.
The contribution metrics (healing done, damage prevented, Break
damage, statuses applied) are not balance targets; they exist so
"is this spec doing anything?" has an answer before anyone reaches
for a number to change. Base armor and resists are deliberately NOT
counted as prevention: a stat block is not a contribution, and if
they were counted every frontliner would read as a guardian angel.

Third, the Cryomancer: his share FELL as fields widened (48% at
budget 3 → 40% at 12), which acquits his AoE — an AoE outlier
climbs with field size. The culprit is concentrated single-target
burst, and the mechanism is Batch O's Ice Lance clause (+10% of
Attack per Chilled stack) sitting on top of permanent stacks and an
auto-crit. Halving the clause to +5% keeps its purpose (a reason to
lance outside the Frozen window) and removes the excess. Permafrost
permanence and Razor Ice's three shards stay: they fixed a real
structural fault, and reverting them would reintroduce it. One
change at a time; the freeze-remainder knob (Batch O's declared
lever) stays in reserve, measured before touched.

The rotation's first outing found three latent harness/kit faults that
eight-never-simulated specs had been hiding: _log building a UI text
buffer in headless sims until the TextServer RID pool blew (a 13-minute
sweep became 3 hours and 500 MB), a run harness that printed nothing
until the very end so slow was indistinguishable from stuck, and — the
real one — the Warden's Endurance stacking armor with no cap. That last
is a genuine softlock: armor grows each unhealed turn, which makes him
unkillable, which makes the fight longer, which grows armor. Measured at
+97,521%. It is a design fix, not a harness fix, so it is reported and
left for the designer; the sims get a counted, loss-scored stalemate
guard so the instrument can never wedge on a kit bug again. The general
lesson is the batch's own: an instrument that has only ever pointed at
the same four subjects is not measuring the game, it is measuring the
four subjects — and everything it never pointed at accumulates faults in
the dark.

## 2026-08-02 — the difficulty question, closed

Batches V and W both ended by handing the same question back to the
designer: the mender cap moved the wipe median more than a tier, and
Batch V's own rule says a move that size is a decision, not a side
effect. The answer is that the current difficulty stands — good for now,
and fine-tuning it needs many human playtesters rather than another sim
pass. That is the right call for a reason the sims themselves keep
demonstrating: the bot is a floor, not a player. It never retreats, never
optimises a build, never plays around a telegraph, and Batch W showed it
cannot even be trusted to represent the roster evenly unless explicitly
told to rotate. A floor tells you where the game is unplayable; only
humans tell you where it is fun. Further difficulty work waits on them.

## 2026-08-02 — the Warden softlock, and a lying chip

The first diagnosis was wrong and the correction is the interesting part.
Endurance was reporting +97,521% armor, so Endurance looked like the
runaway. But effective_armor() has always ended in minf(a, 0.85): that
number never touched the damage path. The chip was lying, not driving —
and a lying readout is a good way to send an investigator at the wrong
subsystem, which is exactly what it did.

The real loop is Tenacity feeding Unkillable. Tenacity grants +5 max HP
per Heavy Plating block with no bound, and Unkillable mends a PERCENTAGE
of max HP per block. Each block therefore enlarges the pool the next
block heals from — a percentage heal reading off a quantity that the same
trigger inflates. Max HP reached ~127,000 and each block mended 7,607.
At the armor clamp he takes 15% of incoming damage and out-heals it
forever, so the fight cannot end.

The general shape worth remembering: a percentage effect should never
read off a value that its own trigger grows without bound. Capping
Endurance at +75% was still right — a readout must never advertise what
the damage path cannot grant — but it fixes the display, not the loop.

The fix chosen was the Unkillable side rather than a cap on Tenacity:
Unkillable now mends off base max HP, so Tenacity keeps its full
identity (+5 max HP per block, unbounded, battle-long) while the
compounding link is simply cut. Cutting a bad dependency beats capping a
good effect — the cap would have bounded the symptom and left the same
trap in place for the next talent that reads max HP off a block trigger.

Then the fix was measured, and the stalemate rate did not move (5 → 6 per
50 runs). So that diagnosis was wrong too. The debug log of an actual
stalled battle settles it: one surviving Warden, three dead teammates,
against five enemies including two healers and a shieldmaster — 92
heal/shield events while he lands 17-damage strikes. He cannot die and
cannot kill. The runaway armor and the runaway mend were both things
that HAPPEN during a battle that lasts thirty thousand turns, not things
that cause one. Two diagnoses in a row mistook a symptom for a mechanism
because each was found by reading the log for the most alarming number
rather than asking what the log said about who was still standing.

The real question this raises is a design one: the game has no way to
resolve a fight neither side can finish. A durable low-damage survivor
against a healing warband is a legitimate board state, reachable in real
play, and today it simply never ends.

## 2026-08-03 — Batch Z: an alpha exists to answer one question

An alpha is not a small version of the game. It is an instrument for
answering a single question — *is this fun?* — and every property it has
should be judged by whether it sharpens or blunts that answer.

Judged that way, the build had two holes that had nothing to do with
content. At the front, a tester met an initiative timeline, a timing
check on every action, Pressure and Break, seven damage schools with
resists and vulnerabilities, a bleed meter that pops at 100, five
different spec resources, lane-gated talents on a rising cost curve,
runes with scopes and scars, boss trophies, and relics — with no
explanation anywhere. The tooltips are good, but every one of them
explains a *number*: this warband resists nature, this talent gives 4%
per rank. None of them explains a *system*. A tester who does not know
what Pressure does is not playing the game that was built, and their
feedback describes their confusion instead of the design. That is not a
tester failing; that is the instrument returning noise.

At the back, twenty minutes of play ended in two lines of text and a
button. No depth reached, no cause of death, no record of the build that
had just been assembled and lost. Both of the things a run ought to
produce were being thrown away: the player's sense of closure, and the
designer's data. A tester playing five runs in a session got five voids.

So this batch built the shell rather than more content — a glossary, two
orientation cards, and a real run summary. The glossary is deliberately
data-only (`glossary.json`, the same pattern as enemies and events), and
its authoring rule is the load-bearing part: **entries are written from
the code, never from the master document**. Batch Y is why. There, a
documented 70%-adjacent-link rule turned out to produce 53% single-link
nodes in practice, because the rule as written and the rule as
implemented had drifted apart. A glossary written from the doc would
teach a tester the intent and then let them be confidently wrong about
the game in front of them — which is worse than teaching them nothing,
because uncertainty at least prompts a question. Writing all sixty-six
entries from the read sites also served as an audit: this time the
document held up, and the corrections it did need were small (a relic
line saying "six damage schools" where the game has seven non-physical
plus physical, a shop-node count off by one, two stale lines in
CLAUDE.md). That the audit came back nearly clean is worth recording;
the discipline is working.

The one-time pointer at the skill check is the highest-value item in the
batch, and it is worth being explicit about why. The design's premise is
that the player's execution matters as much as their build. A tester who
never notices there is a timing window on every action experiences a
game where their choices are only half-connected to outcomes — and will
report, accurately from where they sit, that it feels shallow. That is a
review of the onboarding masquerading as a review of the combat system.
One card, shown once, removes an entire category of false feedback.

The run summary's Copy button deserves its own line. It is four lines of
code and it converts every wipe into a structured report a tester can
paste back — the run's depth, the party's build, the damage split, the
economy, and what killed them. That is telemetry-grade feedback with no
telemetry to build, no consent question, and no infrastructure. When the
cheap version of a thing gets 80% of the value, build the cheap version.

Two implementation choices were made against the tempting alternative,
both for the same reason. The summary needed run state that
`clear_save()` destroys, and the obvious fix — clear the save *after*
showing the summary — would have opened a window where a dead run is
still resumable. A missing summary is a disappointment; a resurrectable
corpse is a corrupt save. So the summary takes a snapshot first and the
save logic was not touched. Likewise, the per-run damage ledger had to
live outside the battle scene, because that scene reloads between
fights; it went onto `Run`, and it writes only in real play so the
simulation harness's own statistics path stays the single source of
truth for balance numbers. In both cases the rule is the same: when a
new feature wants to reach into load-bearing machinery, give the feature
its own path instead.

## Batch AD — the instrument was the finding

Two batches in a row concluded that the authored rune pool "does not move
completions beyond noise". Both were right about the number and wrong to
draw a conclusion from it, and the reason is worth recording because it
will happen again in some other system.

Completions sat at 2–12% on samples of fifty runs. That is one to six
runs. The smallest difference two fifty-run rows can actually distinguish,
at that rate, is something like fifteen percentage points — so a genuine
and large improvement would have been reported as noise in exactly the
same words. The measurement was not wrong; it was incapable, and nobody
had ever written down what it was capable of. The proof turned up for
free while setting the batch's control: the same commit, on the same
flags, measured three separate times, returned four per cent, ten per
cent and eight per cent. Nothing had changed at all.

The fix was not a bigger experiment. It was a better metric. Depth
reached — how far up the ladder a run actually got, averaged over runs —
gives every single run a vote instead of asking each one a yes/no
question about a rare event. It resolves a real difference at a quarter
of the sample size, and it turned a question two batches could not answer
into one that a single afternoon of rows answered decisively. Completions
was never the thing anyone cared about; it was just the number that was
easy to print.

There is a second lesson underneath the first, and it is the sharper one.
The batch existed to separate two hypotheses — the runes are too weak, or
the runes never arrive — on the assumption that one of them was right.
Neither was. Raising acquisition alone moved nothing. Raising power alone
moved nothing. Doing both together moved the primary metric by ten tiers
and completions from eight per cent to sixty-one. The two candidate
causes were never alternatives; they were two factors of one product,
both near zero, each perfectly masking the other. Any experiment that
varied one at a time — which is every experiment run on this system so
far, including the careful ones — was guaranteed to report "no effect"
no matter which explanation was true.

So the habit worth keeping is not "measure before you change things",
which this project already does. It is: when two explanations are offered
for one null result, check whether they multiply before assuming they
compete. And write down what your instrument can see *before* you ask it
a question, because an instrument that cannot resolve the answer will
still cheerfully print one.

## Batch AE — the lever went on, the magnitude did not

Batch AD found a system worth ten tiers of depth that was switched off, and
it deliberately did not choose which switch to throw. The designer chose:
one starting rune, dealt at the awakening, where a run can still be saved
by it and where a player will see it in the first ten minutes. That part is
straightforward and it shipped.

The interesting part is the half that did not ship.

AD had measured a dose-response for rune magnitude and found it "detectable
at ×1.5, unambiguous by ×2". Those numbers were measured with acquisition
held at the `rich` arm — four slots open from tier one and a free rune at
every zone half-mark, about three times what one starting rune delivers.
A dose-response curve cannot be read across acquisition levels, so the
whole sweep was re-run at the level this batch actually ships. That much
was planned.

What was not planned is that the re-run split. On the fixed party the
answer was clean: ×2.5 moved depth by +3.86 tiers against a resolvable
difference of 2.74, and ×1.5 and ×2 did not clear. On the rotated party —
all twelve specs, the arm that exists because a fixed party can only ever
roll sixteen of the forty-eight spec runes — the same ×2.5 moved depth by
+1.94 against a resolvable 2.52. Not a reversal. Not noise either. Just
short, on an instrument that had been deliberately powered up until it
could have seen the fixed-party result and then did not see it.

The rule for what to do had been written down before any row was read, and
it said stop. So the batch stopped, and `runes.json` is byte-unchanged for
the second batch running.

That is worth recording because the temptation to do otherwise was
specific and strong. A perfectly respectable statistician would point out
that both arms are individually significant at the five per cent level,
that they are not distinguishable from one another, and that combining
them gives +2.82 tiers with an interval nowhere near zero. All of that is
true and all of it is in the changelog. It is also an analysis chosen after
seeing the numbers, and choosing the analysis after seeing the numbers is
exactly how batches AA and AB produced two "no effect" verdicts that could
not have detected an effect. The threshold was set in advance precisely so
that it could be inconvenient later. Being overruled is the designer's
privilege; being quietly relaxed by the person who set it is not.

Three things fell out of preparing the pass that never ran, and they are
the batch's real gift to whoever runs it next. Five rune fields are read as
booleans — `if deep_focus > 0` and a hard-coded 150 — so scaling them is a
no-op in the data and would have been a lie in the tooltip; AD's own ×3,
×6 and ×10 arms never actually multiplied them. Rounding collapses the
sweep from five doses to three, because more than half the pool's benefit
terms are a bare `1` that rounds to `2` at both ×1.5 and ×2. And a
proportional cost on three runes that write `healing_received_mult` would
have summed past the floor `heal_amount` clamps at, silently converting
"heals are weaker" into "you cannot be healed at all" — a rule change
wearing a magnitude change's clothes, which is the single most expensive
kind of mistake a data pass can make, because nothing crashes.

The habit worth keeping: when a result holds in one arm and not the other,
the useful question is not "which arm do I believe" but "was the second arm
capable of seeing it". If it was not, buy more samples. If it was, you have
a finding about generality, not about magnitude — and a magnitude pass
authored on the strength of one party composition would have been tuned to
that party.


## Batch AG — what a Perfect should buy

Four of the seven changes in this batch are the same idea wearing different
clothes: an ability was charging for something it was not really selling.

Wildstrikes is the clearest case. It had no `bleed_chance` at all, which
meant the field defaulted to 1.0 and nobody noticed, because "35 Bleed on
every enemy, every time" reads like a designed number rather than a missing
one. Its Perfect then sold +50% on top of a guarantee — a magnitude bonus
on an ability whose whole problem was that it never missed. Moving the
reliability to 50% and making the Perfect *buy the guarantee back* costs
the ability nothing on paper and changes what the skill check feels like
entirely. A wide, swingy sweep should reward hitting the timing with
certainty, not with more of what it was already certain to do.

Inferno Master had a subtler version of the same fault. Counting burning
enemies rewards the Pyromancer for the one thing his kit does almost for
free — Flamewave puts a fire on everyone — and pays him nothing for the
thing his talent lanes actually spend points on, which is making each of
those fires deeper. Accelerant, Conflagration, Explosive Force and Cinder
Trail all grow Burn *turns*, and the passive was blind to every one of
them. Counting turns instead makes the lane's own investments legible in
the number on the chip. Pyromaniac raising the cap along with the step is
part of that: a node that deepens a rate against a fixed ceiling is a node
that stops working the moment you buy the third rank.

The consumption-ordering fix is the one that was a plain bug rather than a
design fault, and it is worth naming because it is the kind that never
crashes. Detonation stripped its target's Burn before the passive block
ran, so the cast that spent the field was paid on the ashes. Nobody would
have reported it — the damage number was always plausible.

Wildfire's rework is a scope decision more than a power one. Copying one
target's Burn to everyone at half duration is a *setup* tool, and the
Pyromancer's problem was never setup; Flamewave is setup. Worse, it worked
against Detonation, since diluting the deepest fire on the board is the
exact opposite of what the payoff ability wants. Two abilities that both
cash in a burning field should ask different questions of it, and now they
do: one deep fire, or a wide one.

Battle Shout is the odd one out, and the fault there was naming. A shout
is a thing other people hear. Making it party-wide and giving it a flat +8%
floor turns it from a solo cooldown that happened to be loud into the
warcry it was always described as — and the flat term matters more than the
scaling one, because the old version was worth almost nothing in the
opening turns when a berserker most wants to spend Rage.

On the initiative sweep: the rule as written ("a `special`, no damage, no
healing, no enemy target") catches more than the intent behind it, and the
section title — *self-buff* initiative costs — is what settled the
borderline cases. Deadfall, Snare Trap and Mass Hysteria all satisfy the
letter of the rule and are all pointed squarely at the enemy team; the
Summons satisfy it too, but a summon fields a unit rather than buffing
anyone, and Aguila takes an enemy target, so applying the rule literally
would have made two of the three cheaper and left the eagle behind. Where
a mechanical rule and its stated purpose disagree, the purpose is the
better guide — and the disagreements are worth reporting rather than
silently resolving, because the designer is the one who gets to overrule
either.

The Lone Bond bug is a reminder about shared bookkeeping. `kinds_summoned`
was written for Feral Momentum and Menagerie, which want to know "has this
kind ever been on the field". Lone Bond then borrowed it to answer a
different question — "have you spent your one summon" — and the two
questions agreed right up until Call of the Wild wrote all three kinds
without summoning anything. Two questions sharing one variable is fine
until an ability makes them disagree; the fix is a second variable, not a
cleverer read of the first.

## Batch AI — eight decisions, not an income curve

The old tree asked "how many nodes can I afford". The escalating ceil(N/3)
price curve, the multi-rank nodes and the ~35 points a run all pointed the
same way: talents were a budget you filled, and the interesting question was
allocation. Row exclusivity replaces that with a different question
entirely — "which eight" — and the numbers now enforce it. A run pays
exactly as many points as a complete tree costs, so no build is ever short
of points and no build ever has spare ones. Nothing is bought. Eight things
are *chosen*, and each choice visibly costs the two it was chosen over.

That is why the greyed siblings matter more than they look. A node the
player can no longer take is not clutter to hide; it is the price of the
node they did take, and the only place that price is ever shown. The same
reasoning runs forward: a node not yet taken names the two doors it would
close, so the cost is legible *before* the click as well as after.

The elite purse (§6 of the brief, taken rather than cut) is the one crack,
and its shape was the interesting call. Elite points could have been ordinary
points that simply arrive faster — but that would put elite-hunting back into
the income game the batch just left, and would break the guarantee that a run
buys exactly one tree. Restricting them to a *second node in a row already
picked* keeps the row count fixed at eight and makes the reward legible as
something else: not "climb faster" but "widen a choice I already made". The
third node in the row stays shut, so even a lucky run never gets a whole row
for free.

Two implementation notes worth keeping. First, `owns_ability` could not read
`Run.owned_ability_names` from a static in a `class_name` script — GDScript
does not resolve autoload identifiers there, the same constraint that already
made RunSim take Run injected. The fix was to move the implementation to
`Talents.ability_names` and have Run forward to it, which is better than what
the brief asked for: the two are now literally the same function rather than
two lists that agree today. Second, a payload whose `condition` is evaluated
with no context is inert rather than unconditional. Both directions are
defensible; inert was chosen because an effect that silently fails to appear
is a bug someone will notice, and one that silently applies everywhere is not.

The tree ships structurally correct and numerically weak, and that was the
instruction rather than an oversight. Rows are lopsided because the 21
existing nodes per spec were authored to *stack* within a lane — Savagery and
Hemorrhage were designed to be taken together and now sit as alternatives —
and single-rank values are the old rank-1 values, roughly a third of their
intended power. Tuning any of it now would be tuning content that four
batches are about to delete.

The size of the drop was worth measuring anyway, and one number in it is
more interesting than the rest. Thirty runs each side, same flags: depth
17.10±1.55 → 13.40±0.86, wipe median z2 t7.5 → z1 t11.0. Runs die a full
zone earlier, which is the expected shape. But **ratio@z1t8 — the measured
party-vs-warband power — barely moved, 0.97 → 0.98.** The party's raw stat
ratio is nearly unchanged; what vanished was conditional and proc power,
the armor pen per 20 bloodloss and the +3% per bled-out enemy that extra
ranks were buying. That is a useful thing to know before authoring 252
nodes: the ranks were never carrying the stat line, so a row that competes
on flat stats will feel much heavier than its numbers suggest next to one
that competes on conditions.

It also means the completion rate is the wrong instrument here. It reads 0%
on both sides and cannot tell them apart; depth and wipe median can. When
the class batches land, those two are the pair to watch.

## The duplicate rune triple — retry-and-hope is not a dedupe

The pick-of-3 rune offer could show the same rune twice, about one triple in
a hundred. The mechanism is worth writing down because the shape recurs.

The roller drew each candidate independently and, on a collision, rerolled
up to four times — then appended the result **unchecked**. Two independent
ways to lose. Every reroll could collide, which on a small per-rarity pool
is not remote. And the check sat at the *top* of the retry loop, so the
final reroll was never tested at all: four checks covering five draws, the
fifth appended blind. Either alone would have been enough.

The deeper problem is that rejection sampling was being used as a
correctness mechanism. It is a fine way to make something *likely*; it
cannot make something *guaranteed*, because the failure branch always
exists and someone has to decide what happens there. Here the failure branch
had quietly been decided as "ship the duplicate."

The fix was to stop sampling and start excluding: the names already in the
triple ride the same channel the owned pouch already used, so the pool a
candidate is drawn from does not contain its siblings. A rune already in the
offer is exactly as unavailable as one already worn — the same question, so
the same answer. That makes the duplicate unreachable rather than unlikely,
and it deleted the retry loop rather than tuning its bound.

The test story is the interesting half. Batch AF had frozen a **verbatim
copy of the old loop** as a reference and asserted the default path matched
it on a shared seed. The intent was right — prove the new `guarantee_spec`
parameter changed nothing for existing callers — but the implementation
pinned the bug in place: any correct fix to the roller necessarily broke it,
because the reference *was* the defect. A frozen transcription is a sharp
instrument for "did this change by accident" and a trap for "should this
change on purpose"; it needs to move when the thing it mirrors is
deliberately corrected, and the commit that moves it is the one that has to
justify why. What was genuinely missing was simpler: the default path had no
distinctness assertion of its own. Only the guaranteed path checked, which
is why this showed up as an intermittent failure on one spec instead of a
flat statement that the roller was wrong.

## Batch AN — the map scaffold (2026-08-07)

**Placeholders on purpose, and it matters that they are labelled.** The six
modifiers and the four ability upgrades in this batch exist so a 36-encounter
run is playable end to end before 66 pieces of new content are authored
against it. The alternative — author the content first, then find out the
pacing was wrong — is how a design ends up with twenty modifiers nobody wants
to take. Every placeholder is built out of a hook that already existed, which
is also what kept the batch's blast radius small: six modifiers cost four new
fields on `BattleUnit` and one stamp function.

**Severity is flat, and that is a design position rather than a
simplification.** A severity that read party composition would tax every
build for being good at something: bring a Cryomancer and Tinderbox gets
cheaper for you, so a composition-aware rating would pay you less for it. The
batch's own phrasing settles it — a modifier that happens to be cheap for
your build is a good deal you *earned by building that way*. Flat severity
also makes authoring a modifier a one-number job, which is the property that
makes twenty of them tractable.

**The severity-1-or-2 floor is guaranteed by construction, not by rejection.**
Rolling three and re-rolling until one is mild works until the table's shape
changes and the retry budget quietly starts failing. Drawing the first option
out of the low pool and the other two out of everything cannot fail on an
unlucky table, and the test samples 2,000 offers rather than trusting the
argument.

**The reward pays on victory because the modifier is a price.** Paying up
front would let a player bank a severity-4 rune and then lose the fight it
was supposed to cost them, and "a merchant follows the fight" cannot resolve
before the fight it follows. That one reward settled the whole question.

**Two purses became one by arithmetic, not by decision.** Batch AI split
elite points into a flex purse because 8 points against an 8-node tree left
no slack: a normal point had to be *barred* from second nodes or the tree
could be climbed faster than the schedule intended. At 12 points against 8
rows the structure does the barring on its own — rows are mutually exclusive
and there are only eight, so anything past the eighth has nowhere to go but a
second node in a row already picked. The flex purse survives in the data
because deleting it would strand old saves and close the door on a relic that
wants to grant flexibility without granting climb, but nothing feeds it now.
`Talents.purse_for` is the single place that answers "which wallet pays",
which is what keeps the greying, the tooltip and the spend from disagreeing —
the failure shape that hid Measured Rage for two batches was two read sites
answering one question.

**The awakening's talent point was kept, and the arithmetic is off by one
because of it.** §8 says 12 per run and a surplus of 4; the real totals are
13 and 5. The section enumerates *slot types* and the awakening is not a
slot, so removing it would have been a design change the batch never asked
for — and a real one: the first talent pick would slide from "the moment you
choose a spec" out to encounter 3. Kept, flagged, and pinned by a test that
asserts 13 explicitly, so if the designer decides §8's arithmetic is exact
the check is the thing that says so.

**Pre-v7 saves are refused rather than migrated.** A saved party standing at
tier 7, column 2 has no honest position on a line with no columns, and the
board it describes has rest nodes and a mini-boss row this build cannot
render. Batch AI made the same call about ranked talent purchases: a wipe
that says so beats a migration that invents state.

**The route-agency figure is kept at a permanent 0%.** A line has no route
decision, so the honest report of it is zero — but a *missing* figure reads
as a broken instrument, and the next person to run the sim would spend an
afternoon finding out it was deleted on purpose. Deleting a metric and
reporting a metric as zero say different things; this is the second one.

**Deleted, not left unreachable.** Nine constants and eight functions went
out of `run_state.gd`, and a test pins each of them ABSENT. The reason is the
edge-column adjacency bug this batch also deleted: it survived three batches
because the code that produced it still resolved, still ran, and disagreed
with its own comment. A constant that still compiles is a constant a later
batch reads by accident.

## Batch AO — the direction, the toll booth, and the switch (2026-08-07)

**Right-to-left was flagged, shipped, and read wrong.** AN said in its own
comment that horizontal run-maps conventionally read left to right and that
an English-reading player may parse the boss end as the start — then chose
the unconventional direction and shipped it behind a compass label. Playing
it settled the question the reasoning could not. Worth keeping is the shape
of the fix: the label went out with the direction, because a caption
explaining which way to read a line is a cost the line should not need. If a
layout needs a legend, the legend is not the deliverable — the layout is
wrong.

**A choice offered ten times a zone is a toll booth, not a decision.** The
offer was not weak, it was constant: eight plain fights plus two elites meant
the bargain screen sat between the player and every battle, so the interesting
question ("what will I accept for this?") flattened into a tax with three
tickets. Cutting it to four a zone — the elites and the mini-boss — costs
nothing about the mechanic and restores the thing that made it a decision,
which is that it does not always happen.

**The mini-boss gets a modifier deliberately, and the floor is what makes it
fair.** Every enemy in a mini-boss warband already carries 1.5× max HP, so a
severity-4 pick there is the sharpest gamble in the run. That is the point.
It only works because the severity-1-or-2 floor is guaranteed by construction:
without a survivable option the gamble would be a trap, and the floor is what
converts "the game punished me" into "I chose that".

**The gold moved because the price did.** Eight bargains a zone disappeared,
and a bargain paid for itself. Plain-fight gold rose 25–35 → 45–60,
deliberately below the old bargain payout — a fight that no longer charges a
modifier should not pay what a fight that did paid. The number is one line in
one place, which is the only reason it belongs in a batch that is otherwise
not doing balance work.

**Kill All Enemies is a switch, not a hit, and that costs something.** Routing
it through `take_hit` would have been fewer lines and would have fired
on-hit procs, overkill transfers and floating numbers on a kill nobody dealt
— a debug tool that quietly runs game logic is a debug tool that lies about
what it tested. Setting HP to zero and calling `_die()` skips all of it, and
the accepted cost is that on-death procs reading a killing blow (Seeding
Embers and friends) will not fire. Everything *after* the kills is the real
victory path on purpose: gold, points, the heal, the bargain's reward, the
spoils, the summary. The switch exists to reach that path, not to replace it.

## Batch AP — the mini-boss reward becomes real

**The bug was not in the upgrade, it was in the gap between the pick and the
fight.** Every visible part of the mini-boss reward worked: the offer rolled,
the card rendered, the pick resolved, the choice saved. Nothing read it at
spawn. That is the worst shape a bug can take, because the player has no way
to tell — the prize looks exactly like a prize right up until it silently
does nothing three times a run. It survived a whole batch because "placeholder
pool" and "unwired" were recorded in the same sentence, and the first one made
the second sound intentional.

**Two of the four descriptions were wrong, and only wiring them proved it.**
Text written for something nothing reads is text nobody has to check against a
field. "Effortless: costs no resource" is fine until you ask which resource,
and the Holy Cleric has two — one of them her entire identity. "Swift: +2
initiative speed" names a stat that does not exist and implies an arithmetic
the roster cannot survive: delays run 1.5–4.0, so subtracting 2 takes most
abilities to nearly nothing. Both read as authored numbers. Neither had ever
been arithmetic.

**Upgrades apply last because talents overwrite, and overwriting is silent.**
Several talents *set* an ability's field rather than adding to it — the node
that upgrades Lunge sets its cost to 15 — so an upgrade applied before the
tree does not conflict, it simply disappears. There is no error and no log
line; the ability just costs what the talent says. Ordering is the whole fix,
and it is the same ordering lesson Batch AH learned from the other side.

**An offer that can pair a reward with nothing is worse than a smaller
offer.** Honed on Heal, Effortless on a free ability, Quickened on something
with no cooldown — each of those is a pick that reads as a choice and is not
one. Dropping an upgrade with nothing to land on can leave two options instead
of three, and two real choices beat three where one is a decoy.

**The stale note is the same failure as the stale prize.** The `treasure`/Loot
node type had been carried as outstanding for six batches. It had been deleted
five batches ago, with the map generator it belonged to. A list of open
problems that nobody re-reads against the code becomes a list of problems that
are not open, and it costs exactly as much attention as a real one.

---

## Batch AQ — the pool at nineteen, and the prize you could not see

**A pool weighted evenly would have deepened the half nobody repeats.** Every
offer's first card is drawn from the mild pool. That means the safe slot on
every bargain, all run, is served by the low end alone — so the low end is
what a player actually meets over and over, and the harsh end rotates on its
own. Authoring six/six/four/three rather than five/five/five/five is not a
softening; it is putting the depth where the repetition is.

**Filling the other two slots from the harsh pool is what stops a bigger pool
being a blander one.** With nineteen modifiers and twelve of them mild, the
old "draw from everything left" fill put two cheap options on 86% of offers.
Three cheap options paying three cheap rewards is not a decision, it is a
formality with pips on it. One safe and two gambles is the same card every
time and a different question every time.

**Rot died at a line nobody would have looked at.** The risk that was flagged
in advance was arithmetic: what happens to the effects that read maximum
health as a percentage. Those were all fine, because they were all ratios. The
kill was a bookkeeping line — the battle writes the unit's max HP back onto
the party member on victory — so a modifier scoped to one fight would have
followed the party out of it and taken half their health for the rest of the
run. The lesson is not "check percentages"; it is that a modifier which edits
a stat has to be checked against every line that *copies* that stat out of the
battle, not just the lines that read it inside.

**The companion bug was invisible because there were only six modifiers.**
Four of the six wrote a field the beast never read, and the two that mattered
happened to ride the hunter's own stats. Nineteen modifiers would have made it
obvious within a run, which is the useful thing about scale: it does not
create the bug, it stops the bug being deniable.

**Twelve prizes a run, none of them visible while standing still.** A reward
you can only see by hovering the thing it changed, during the fight, is a
reward the player learns to stop looking for. The runes on the map card had
had this treatment since the card existed; upgrades getting nothing beside
them was not a design decision, it was an omission that read as one.

## Batch AT — the Arcanist: escalation

**A slope and a curve are different fantasies, and only one of them is a ramp.**
The Arcanist had always been described as the ramp spec, and he had never been
one: one stack per cast to a cap of five, +15% each, is not
nothing-early-everything-late — it is slightly-weak-for-four-turns. The fix was
not bigger numbers, it was a different *shape*. N(N+1)/2 means every stack is
worth more than the last, so the same spec that is genuinely feeble at five
stacks is frightening at twelve. That is why the batch tabulated the numbers
rather than describing them: a compounding figure nobody has written down is a
figure nobody can plan against, and a player who cannot plan against it
experiences it as randomness.

**Removing the escape hatch was the load-bearing change, not the passive.** A
ramp with a free vent button is not a ramp — every turn asks "should I cash out",
and the answer is usually yes, because the downside is immediate and the upside
is speculative. Stabilize did not need nerfing; it needed to stop being a
default. Making it earnable turns the same button from a tax on the fantasy into
a deliberate confession that you do not want the fantasy today.

**The trap this batch is really about: two multipliers that each look reasonable.**
+7.5% damage per stack on Arcane Cannon was fine against a linear passive and
catastrophic against a compounding one, because it turns a curve into a curve
squared. Nothing about the ability's own text changes when the passive changes,
which is exactly why it survives a rewrite. The general rule worth keeping: when
a passive's scaling shape changes, audit every ability that reads the same
resource — not for whether the number is still balanced, but for whether it is
still the same *kind* of number.

**And the measured surprise, which the node text actively hides: under a
compounding curve, build rate beats per-stack value quadratically.** The lane
selling "each stack worth more" lost to the lane selling "more stacks", by a
lot, because the payout is quadratic in the count and only linear in the step.
Both lanes read as symmetrical trade-offs; the mathematics is not symmetrical at
all. A tuning pass that priced these two lanes by how their text reads would get
it backwards.

**Shatter: the difference between a state and a charge.** It never fired because
it and Ice Lance answered the same question — "spend the hold" — and one was
cheaper. Scaling it on *stacks held* could never fix that, because an indefinite
hold pins every prison at the same stack count, so the two abilities were reading
a constant. Scaling on *turns held* gives the hold a second dimension the Lance
cannot reach, and it converts a binary the player has no opinion about into a
decision they have to make every turn. The tension it creates — the party's
damage window is also Shatter's fuse, and cashing the window kills the fuse — is
the good kind, and resolving it would have thrown away the reason to fix it.

## Batch AU — four things from the AT playtest

**A rule that runs one direction is not a rule, it is half a rule.** Talents
already refused to grant an ability a boss had handed over; nothing handled the
reverse, so earning Magi's Wrath quietly deleted a third of a capstone shelf. The
tempting fix — filter the boss pool — is the wrong one, and it is worth writing
down why: the spec pools and the trees deliberately OVERLAP, so anything that
filters tree abilities out of pools empties pools across the whole roster. The
overlap is a feature (a player can earn a piece early or buy it late), which
means the collision has to be handled where it happens rather than prevented.

**The generic fallback is deliberate reuse, and reuse is the whole argument for
it.** Four ability upgrades already exist, are already eligibility-filtered, and
already show a ◆ on three surfaces. Pointing a new rule at machinery a player has
already been taught costs one function and teaches nothing new; authoring a
fifteenth bespoke "if you already own this" effect per node would cost twelve
batches and a legibility problem. The general shape: when a new rule needs an
effect, look first for an effect the player can already read.

**Two steps, and the second one is not where it is for convenience.** The
decision "this node collided" belongs at the grant site; the resolution belongs
last, after every talent and rune that might `set` the same field. Batch AP
learned that ordering the hard way and it holds here unchanged — an upgrade
applied in the middle of the talent pass is an upgrade something later overwrites
without an error.

**Exclusivity was legible in the rules and invisible on the screen.** Three
sibling nodes drawn as three squares read as three independent purchases no
matter what the tooltip says, because the layout is the first thing the eye
believes. The band fixes the reading, the hover dim fixes the moment of choosing,
and the lock fixes the aftermath — and none of the three substitutes for the
others. The row-8 case is the sharpest version: a rule a player only discovers by
losing two capstones is a rule the interface never stated.

**The capstones were crossed, and the arithmetic says which way round they go.**
Doubling the damage step is what "each stack is worth more" means, so it belongs
in the lane that sells that; build rate belongs in the lane that sells stacks.
What makes the swap interesting rather than cosmetic is that the two are NOT
equivalent: under a triangular curve the payout is quadratic in the count and
linear in the step, so a build-rate capstone has to be deliberately restrained to
stay in the same weight class as a step capstone. Singularity's +2 per crit looks
timid beside "the step DOUBLES" and measures out at 1.74x against 2.00x. The
lesson is the one AT already recorded, arriving through a design door instead of
a measurement one: price build rate as the expensive thing.

**A debug toggle that shows you too much is not a generous debug toggle.** The
grant-all aid existed to review one spec's kit and was handing the reviewer three
specs' kits, which makes the thing it exists for harder rather than easier. The
class pool had to go, and the honest way to ship that is to name what it costs
(a class-pool ability is no longer covered) rather than to add a second toggle
that restores the confusion behind a checkbox.


**Read the right instrument or the hero looks broken.** The Holy Cleric's damage
share sits at 3-4% and moves in the wrong direction as she gets stronger: the
full Radiance build reads 1%. Contribution reads 29% -> 50% over the same change.
Any batch that tunes her against damage share will nerf the thing it meant to
buy, and the reason is structural rather than incidental — she attacks at 50, so
the number is measuring an activity she barely performs. Naming the instrument
before the measurement is the cheap half of that; the expensive half is that a
spec whose contribution lives in a different column needs its own reading habit,
and the two Cleric batches after this one inherit it.

**A magnitude priced as rank 1 of three is not a decision when it is a whole
row.** Her tree was already purpose-designed, so nothing about its SHAPE was
wrong — the numbers were simply left at the values they had when a node was one
third of a purchase. A 5% dispel chance and a threshold moved from 50% to 53%
are not weak choices, they are non-choices: nobody weighs them against the two
options they close. The Mage trees needed roughly 3x; this one needed 4-5x, and
the difference is worth remembering because "the tree is fine, it is just the
numbers" was true here and the numbers were nearly an order of magnitude out.

**The cost belongs where the effect lands, not where the button is pressed.**
Intercession pays its Mercy when a blow is actually refused. Charging on cast
would have made it an expensive gamble on the future; charging on trigger makes
it a promise she has to be able to keep, and "she is holding nothing" becomes a
real failure state rather than a greyed-out button. It also produced the nicest
accident in the batch: a hero falling from full health crosses the Mercy window
on the way down, so their own fall earns the stack their rescue spends.

**Say what a capstone must NOT do, in the payload rather than the prose.**
Serenity makes Resurrection free and near-instant, and the one thing it must not
touch is the health the ally comes back at — that is Empower's entire payload,
and a capstone quietly doing Empower's job for free is how a resource stops
mattering. Writing it as an ability payload rather than a stat means no field in
it *could* reach the return health; the prohibition is a property of the data
rather than a note somebody has to keep obeying.

## Batch AW — the Devout: investment

**The kit was already investment-shaped; what was missing was the other half of
investment.** Divine Shield, Afterglow, Healing Pulse, Purity's shield and the
Faith release all pay out percentages of *his* maximum health — he was already
lending out his own bulk. What he never did was collect: the returns went to
everyone else and he took a sip of Mana. Adding one clause (every Faith release
raises his maximum by 3% of base, and heals him for it) made the whole kit
escalate without building anything, because every one of those payouts already
reads the number that now grows.

**Escalation off other people's survival is a different spec from escalation off
your own casting.** The Arcanist's curve is self-driven — he presses buttons and
gets bigger. The Devout's is not: it only moves when a shield he gave somebody
else absorbs a blow, or when the party stands on his ground. That is the whole
reason the same mechanical shape reads as a support rather than as a second
Arcanist, and it is why the clause is worth more than the number in it.

**Linear on base, compounding through the kit.** 3% of base rather than 3% of
current is the load-bearing decision. The loop still compounds — a bigger
maximum makes a bigger shield, which absorbs more, which builds more Faith — but
it compounds through mechanisms a player can see and interact with. A clause
compounding against *itself* would be an exponential nobody could read off the
tooltip, and Apostle (which turns releases into a stream) would have made it
unbounded rather than merely large.

**A one-fight change that survives the fight is the failure mode to design
against, and it does not crash.** The battle-end sync writes each unit's
`max_hp` back onto the party member; anything that moves the maximum mid-battle
walks out of the battle unless something subtracts it. That is what killed `rot`
in Batch AQ, and it is invisible — no error, no log line, just a hero who is
quietly larger every fight. The pattern that works is a named field that
accumulates exactly what was lent and a subtraction at the sync. The test worth
writing is not "does the growth happen" but "is it gone afterwards".

**A lane named after the leftovers is a lane with no question in it.** Zeal's
old thesis was "everything else he casts" — the same fault Holy's Sanctuary had.
Re-aimed as "invest shallowly in everyone", it sits against Bulwark's "invest
deeply in one ally" and Faith's "invest in what the returns pay", and the three
become three answers to one question instead of two answers and a bin.

**Moving an effect down into the base kit is often worth more than repricing it.**
Fervor was a row-6 node fixing a problem the passive had from turn one: Faith had
a single source on a 2-turn cooldown, so a party-wide system delivered to one
ally at a time. No magnitude on that node could fix it, because the fix was
needed by players who had not bought it. Putting the drip in Consecrated Ground
and letting the node deepen it costs a node's worth of power and buys the passive
its stated identity.


## Batch AX — the Occultist: corruption

**A resource that resets is not a resource — it is a cooldown wearing a
counter's clothes.** Ruin climbed to five and then cleared, so the number on the
chip was never a record of anything; it was a timer. Removing the cap and the
clear costs nothing structurally and changes what the spec is *about*: his power
stops being something he does each turn and becomes something that has been done
to the enemy. The one design fact worth carrying forward is that the fantasy was
already in the fiction and only the mechanic disagreed with it.

**Moving a threshold out is a bigger nerf than it looks, and the honest thing is
to name the loss rather than hide it inside a buff.** Ten stacks at ~1.5 a turn
is about seven turns, and a trash fight ends in seven or eight — so pushing the
detonation from the 5th stack to the 10th very nearly removes his signature
payoff from most of the fights he is in. Making him the boss specialist by
construction is a real design position, but it is one that a bigger blast and a
persisting mark can easily paper over in a changelog. The batch shipped an
instrument for exactly that number, split trash vs boss, and named the fallback
variant (*first detonation at 5, every 10 after*) without shipping it.

**When you uncap one number, every effect that reads it needs deciding
separately — and "cap them all" is as lazy as "cap none".** Two effects read
Ruin per stack. The damage amplification is *supposed* to run away: that is the
payoff of a long boss fight, and Deeper Hex at twenty stacks doubling incoming
damage is the design working. The lifesteal is not, because per-stack lifesteal
against an unbounded number lets the party heal more than it deals, which is not
"strong" but "the fight cannot end". One got a ceiling and one deliberately did
not, and the reason lives beside each.

**A gate is not a hole when the player can see the key.** Every Madness effect
is refused by a boss until it is Broken, which reads as "this lane does nothing
in the fights that matter" — right up until you notice the same tree sells you
two nodes whose whole job is grinding Break. The fix was never mechanical. It
was that the plan existed and was invisible, so it got stated in the lane text,
the glossary and the tooltips, and the mechanic was left exactly alone.

**A unit change is not a magnitude change, and the difference matters most for
things you are not allowed to retune.** Rune magnitude has been closed since
Batch AF, so a rune re-pointed onto a re-priced counter must still pay what it
paid. That works right up until the *unit* moves: the Hollow Chalice bought "5%
more from a flat lifesteal", and after this batch there is no flat lifesteal for
that sentence to mean anything against. There is no faithful number, only a
faithful *relationship* — one node's worth of each dial, which is what it always
was. Reporting that is the whole job; quietly picking a number and calling it
unchanged is how a closed question gets reopened by accident.

**A stale premise in a brief is worth more as a finding than as a change.**
§7 asked for a Fervor cut whose stated end state — the ground paying 2 a turn
with the node learned — was already what shipped in Batch AW. The two readings
that *would* have been real changes each broke something the brief said to keep:
one leaves a node doing nothing, the other reverts AW's decision to put the drip
in the base kit. The measured overshoot it was aimed at is still there, and
saying so plainly is more useful than shipping a guess that makes the number
move for reasons nobody chose.

---

## Batch AY — the Beastmaster

**A resource with a ceiling is a node question; a resource without one is an
identity.** Loyalty capped at 5 and doubled the boon there, so "how devoted is
this beast" had exactly two answers and *raising the ceiling* was three separate
nodes' job. Making the boon a continuous curve did not add power so much as move
where the interesting decision lives: it is no longer "have I hit five yet", it
is "is this partnership worth keeping alive". That is the same beast, the same
numbers at five stacks, and a completely different question.

**Uncapping a meter is not a local change — it is a licence for every read site
to go somewhere it has never been.** Savage Presence reads `1 − 0.10 × boon` on
damage taken, which was fine forever at a maximum boon of ×3 and starts *healing
the hunter off enemy attacks* somewhere past ×10. The instinct is to cap the
curve; the right move is to bound the *mitigation*, because the curve is the
thing the batch is about and the multiplier crossing zero is an absurdity rather
than a balance point. Whenever a ceiling comes off, the work is finding every
place that quietly relied on it.

**The rule that stops being enforceable is worse than the rule that was never
written.** "One beast per fight" and "two beasts at once" were assumed to be
mutually exclusive because they sit in a tree with exclusive rows — but a
capstone shelf has no lane-purity requirement, so nothing barred the pair.
Building a picker-level exclusion for it would have been a new subsystem for one
case; resolving it where the number is actually read costs two lines and cannot
be bypassed. The part that matters is that *both node descriptions say so*: an
invisible resolution is just a different silent contradiction.

**A default that is only ever right by coincidence will fail the moment
something upstream moves.** The Pack replaced whichever beast held less Loyalty,
which read as sensible for as long as Loyalty had a ceiling everyone reached.
Uncapped, the newest arrival always holds the least — so the rule would have
evicted the beast the player just called, every time, and made rotation
impossible inside the capstone whose lane is named for rotation. Nothing about
that rule changed; the world around it did.

**Halving a multiplier tells you what fraction of a number the multiplier was
responsible for.** Apostle's growth was cut in half and the growth halved
exactly — but the FAITH row's contribution barely moved. That is worth more than
the fix: it says the growth was never the load-bearing part of that row, and the
next lever aimed at it should be expected to under-deliver too. A change that
lands precisely and moves the headline number very little is evidence about the
system, not a failure.

## Batch AZ — the Sharpshooter: patience

**A resource with no ceiling still needs somewhere for its payoff to go, and the
honest answer is not always "more of the same".** Focus bought critical chance,
and chance cannot pass 100% — so removing the cap on the meter would have
produced a number that stopped mattering long before it stopped growing. The
split at 100 exists because the meter and its payoff are different questions:
the meter is patience, and patience can be unbounded, but *what it buys* has to
change when the first thing it bought runs out of room.

**A fixed threshold beat the clever one.** "Convert once crit chance actually
reaches 100%" reads better in a sentence and is worse in every other way: a
built marksman crosses 100% chance at very low Focus, which makes the chance
half of his own passive vestigial and makes the conversion point depend on which
*other* nodes he happened to take. Three talents exist to buy reliable crits
while Focus is shallow; a self-adjusting threshold would have quietly deleted the
job all three do. The fixed number is also the only version that fits in a
tooltip — *the first hundred is your aim, everything past it is your force*.

**A spec's own lane is the last place its central decision should be for sale.**
Unwavering halved the Focus lost on a switch, in the lane named for the meter,
in a spec whose entire subject is not looking away. That is the same shape as
Flame Shield in the commitment spec and Stabilize in the escalation spec: an
escape hatch sold from inside the thing it escapes. The fix is not to price the
hatch higher — it is to point the node the other way, and to leave the real
opt-out (Spray of Arrows) somewhere it costs something the spine actually wants.

**Rewriting a node as an increment rather than an assignment is what lets two
nodes coexist.** Consistent Aim *set* the critical multiplier to 1.5, which was
coherent only while it was exclusive with the node that raised it — and the row
restructure had quietly dissolved that exclusivity two batches earlier, leaving
two live nodes contradicting each other. Written as −0.5 it composes with
whatever else is on the field. A "set" is a claim about the whole system; an
"add" is a claim only about itself, and only the second kind survives the system
changing around it.

**Reading Focus as a quantity is not the same as reading it as a fraction, and
uncapping the meter separates the two.** Most of the tree reads a *share* of the
meter and was untouched by the change. Two clauses read the raw count — a
per-point damage term and a "you are at maximum" gate — and both would have
broken silently in opposite directions: one scaling to absurdity, the other
naming a maximum that no longer existed. Uncapping a resource is not one edit;
it is an audit of everyone who was quietly relying on the ceiling.

## Batch BA — the Survivalist: attrition through craft

**A lane can be pointed at the opposite of the passive it feeds, and the numbers
will look fine the whole time.** His passive pays for the *count* of different
statuses on a target; his Venom lane built deeper poison. A poison build earned
+8% where a five-affliction build earned +40%, and no individual node was wrong —
each one made poison better. The fault was only visible from the spine. Hanging a
*different* affliction off each Venom node cost nothing in engine work and turned
the lane from a competitor for his own passive into a feeder of it.

**Reserving design space is a rule, not a set of edits.** Four nodes had drifted
into a future spec's fantasy — spreading rot, corpse transmission, field-wide
infection. Removing the four is the easy half; the half that lasts is writing down
*what is reserved and why*, because the next batch that adds "it also spreads to
another enemy" will do it innocently, and the idea will have been spent twice
before anyone notices. The line drawn here is worth keeping: poison is craft — a
hunter who knows which plant does what — and contagion is a plague that no longer
needs him.

**A ceiling is not automatically a fault.** Five specs in a row had theirs
removed, and it would have been easy to make it six. But his ceiling is the number
of distinct debuffs that exist, which is a design constant rather than a dial —
there was nothing to take off, only something to *say*, so the reason now lives in
the documentation where a later batch will read it before reaching for the same
lever.

**Instrument the thing the spine is about, not the thing that is easy to
measure.** Damage share moves for a dozen reasons. The average count of statuses
on a target when he strikes it moves for exactly one, and it is literally his
damage multiplier. It immediately paid for itself: the Guerilla lane reads the
higher damage share off the *lower* breadth, because its nodes multiply a count
they do not create — which the damage column alone would have read as the better
lane.

**A test that cannot fail is worse than no test, and only a negative control
finds one.** The check for "the capstone no longer infects the whole field at
battle start" read the board twenty frames after spawn, and the battle's opening
sits behind a real six-tenths-of-a-second timer. Reinstating the retired behaviour
sailed straight past it. The two source greps beside it fired, which is exactly
how a hole like this stays hidden — the control still trips, just not for the
reason you think.

## Batch BE — Communion, and the loop nobody had traced

**Two reasonable nodes can be one engine, and neither of them looks like the
problem on its own.** Communion's chance reads *the recipient's current Faith
stacks*, which is a perfectly sensible way to write "fervour spreads fastest
among the fervent" — the more of the gift someone already holds, the more
readily it takes. Apostle parks allies at 5 instead of resetting them, which is
a perfectly sensible capstone: the faithful stay faithful. Put them in the same
lane and the second one pins the first one's input at maximum forever, so a
chance written as a chance is a certainty in the only build that takes both.
Neither node was ever unreasonable. The *interaction* had simply never been
looked at, and looking at it required tracing what reads what rather than
reading either node's text.

**That is the third mechanism in this one row that only became visible when
somebody traced the reads.** The first was five effects crediting nobody at all;
the second was Communion's saturation point sitting at three stacks with two
separate nodes parking allies above it. All three were legible from the code and
invisible from the design. A row that has produced three of these is telling you
something about the method, not about the Devout: *a support's numbers are
composed of other numbers, and the composition is where the surprises live.*

**A frequency problem does not respond to a magnitude fix, and the reverse.**
Two prior batches aimed at the payout — one halved the growth clause with real
precision — and the row did not move, because the growth is 4% of it. The lever
that moved it is the one that changes how *often* the loop fires. Worth stating
plainly because the next repair will be tempted by whichever number is easiest
to reach.

**Reprice the input, not the output, when the output is a loop.** Dropping the
chance from 40% to 15% is a small edit with a non-linear effect: at 40 an ally
holding three stacks advanced with certainty, so a release *deterministically*
produced further releases and the chain sustained itself. At 15 nothing is ever
guaranteed, so the same chain decays. The interesting part is that the fix is
not "40 is too big" — it is "any value at which three stacks reaches 100% turns
a probability into a rule", and the design question is where that threshold sits
rather than how large the number is.

**Ship the number that was asked for; measure the interaction you are worried
about; take neither of the levers you thought of while worrying.** The concern
about Apostle was real and the re-measure confirms it, but a second change
shipped on the same batch as the first makes both unmeasurable — and the last
two attempts at this row were both shipped without a number in hand and both
missed.

## Batch BD — Deadfall becomes a placed hazard

**Two abilities can be the same ability and nobody notices for fourteen batches,
because nobody reads two tooltips side by side.** Deadfall and Snare Trap shared
a cost, an initiative, a cooldown, a trap cap and a one-turn stun springing at
the victim's turn start. The single distinction was that Deadfall does not let
you pick your victim — and its Perfect handed that back. Each of those numbers
was set in a different batch, by someone looking at that number, and every one
of them was defensible on its own. Convergence is not a decision anybody makes;
it is what happens when a spec pool grows without anything comparing its entries
to the kit they sit beside.

**The drawback was the design all along, and it was being apologised for.** The
whole re-spec turns on refusing to give the player a say in who the trap takes.
A snare catches one animal you chose; a deadfall sits in the trail and takes
whoever walks it. Once that is the *point*, the perfect cannot be "you name the
victim" — so the clause had to be deleted rather than reworded, because it is
precisely the sort of thing that survives a rewrite intact.

**Persistence is priced in slots, not in numbers.** Three springs at 20% is 60%
where one spring was 35%, which is barely a change in damage; what it actually
buys is three turns of denial spread across a fight, and what it actually costs
is a trap slot held for as long as the trap has charges. That cost is the
interesting part of the design, because it is the thing most likely to feel bad
— so it ships instrumented, at the gate that says no, rather than argued about.
A design decision with a counter attached to it is a decision the next batch can
actually make.

**A field that keeps its name and changes its unit is the most dangerous edit in
the file.** `deadfall_armed` counted armed traps and now counts charges. Nothing
crashes; the trap cap simply starts reading a three-charge trap as three traps
and quietly eats the talent node whose whole job is to grant more slots. There
is no compiler for this class of mistake, only the discipline of walking every
read site and saying out loud what the number now means.

**Three nodes tripled in value without being touched.** Bone Breaker pays 90
Break per spring, so a full deadfall is 270 — likely the most Break any single
cast in the game produces. Nothing about the node changed. Whenever an ability
gains repetitions, everything hanging off it multiplies, and the honest move is
to go and measure what those things now add up to rather than to notice it later
in a balance pass.

## Batch BK — the branching map, and what AN actually deleted

**Read the deletion note before rebuilding the thing it deleted, and then say
what it says rather than what it is convenient for it to have said.** This
batch's own brief asserted that Batch AN removed the old branching map for being
decorative, and that AN's forks "reconverged immediately, which is why it
measured 0% choice". Neither claim survives AN's entry. AN deleted the generator
as part of a *scaffold* batch — it wanted a playable end-to-end run to feel the
pacing before 66 pieces of content were authored against it — and the specific
thing it called out as needing deletion rather than repair was the edge-column
adjacency rule, whose comment said 70% and whose code did 53%, a disagreement
that survived three batches because the code still resolved. The 0%-choice
figure is not a measurement of the old map at all: it is AN's *line*, and AN
deliberately kept the metric reporting a permanent zero rather than deleting it,
on the grounds that a missing figure reads as a broken instrument. The old map
was never measured on this axis. Building on a premise that the previous author
never held is how a rebuild gets the same result twice, so the premise has to be
checked at the source and not in the brief.

**What the old map really guaranteed is the thing worth not rebuilding.** AN's
deletion list names `_ensure_key_route`, `_route_satisfied` and
`_guarantee_inbound` — a forward-DP check that every route reached the node
types it was supposed to reach. That is the opposite of this batch's rule, which
is that **nothing is guaranteed on a route**: route past every blacksmith and you
get no blacksmith. A guaranteed route makes every fork a detour, because whatever
you skip is waiting on the other branch. It is not that the old forks reconverged
too quickly; it is that a guarantee makes reconvergence *irrelevant*.

**A fork is only a decision if it changes what is reachable.** That sentence is
the whole batch. The mechanism that delivers it is not a rule but a shape: edges
reach the same row or an adjacent one, they never cross, and most nodes have one
exit. Nothing is sealed and nothing is announced — but a step down a row leaves
the corridor above unreachable for a measured 2.23 columns, because no edge
climbs back fast enough. The three rules that produce that number are each one
line long, and none of them mentions commitment.

**Constrain the draw; do not roll and re-roll.** Every legal edge assignment for
a column is enumerated and one is drawn weighted, and assignments that would
strand a column at a single node are simply never in the bag. Every elite spread
is generated through the standard non-adjacent-subset bijection, so an illegal
one cannot be *named*, let alone rejected. This is Batch AN's own severity-floor
argument reused: rejection sampling works until the table's shape changes and the
retry budget quietly starts failing, and the failure is invisible because the
rejected rolls leave no trace. The generator has no retry loop anywhere in it.

**Two weights are the entire feel of the map, and they should be two numbers
rather than a paragraph of special cases.** `FULL_COVER_WEIGHT` favours a step
that strands no row; `BRANCH_WEIGHT` favours a step with more edges. Everything a
designer would want to tune — how often a column is narrow, how many forks a run
offers, how deep foreclosure runs — moves with those two, and each was set by
generating a few thousand maps and reading the distribution rather than by
argument. Raising either one flattens foreclosure; that trade is the design
surface, and it is legible because it is two constants.

**A sink that shares a list with an award needs a flag, and the flag needs
exactly one reader.** The blacksmith writes bought upgrades into the same
`member["upgrades"]` list the mini-boss award writes, deliberately — one list is
what makes a bought upgrade land, wear its ◆ and hover exactly like an awarded
one. But `has_upgrade` reads that list to enforce AP's once-per-run rule on the
*mini-boss pick pool*, so without a `bought` flag, buying Honed in zone 1 would
silently delete Honed from that hero's mini-boss offers for the rest of the run.
That is a purchase eating out of the award economy, and it is precisely the kind
of coupling that ships unnoticed because nothing breaks. The flag is read in one
function and nowhere else; everything else in the project treats the two kinds of
entry as identical, which is the point of reusing the list.

**Untelegraphed is a design position, not laziness about icons.** The three event
kinds share one icon and one colour. A node visibly marked as a bane is not a
gamble, it is a wall with extra steps: the player routes around it and the node
has cost them nothing but a pixel. The cost of the position is that a bane must
be genuinely mild — it may take a resource and never a run — which is why the
negative control that matters is driving every bane against a party at 1 HP
rather than reading the JSON and agreeing with it.

**A structural change makes every derived constant a variable, and the honest
move is to say which.** AN's line held exactly two elites a zone, so talent
points per run were arithmetic: 12, 13 with the awakening, against a tree of 8.
On a branching map elites are routed *toward*, so the total is a function of the
route — a floor of 7 and a measured spread of two and a half points between the
greedy and cautious policies. Several documents stated the old number as a fact
about the game rather than as a consequence of the board. Every one of them had
to be found and re-derived, and a cautious route can now finish a run without a
complete tree, which is the elite economy working rather than a bug.

**The brief's arithmetic was wrong and the code should not repeat it.** §1 says
16 slots × 3 zones = 49 encounters. It is 48, by the same construction that made
the old number 36 (3 × 12) — the third zone's boss is the end boss, not a
fourteenth thing after it. Off-by-one in a headline figure propagates into every
document that quotes it, so it is corrected at the constant and the correction is
written down where the next reader will hit it.

---

## Batch BM — talents become meta progression (2026-08-12)

**Vertical meta progression is the thing this genre's audience is most hostile to, and it
works anyway when a difficulty ladder absorbs it.** Hades is the proof: nobody argues the
Mirror of Night ruined it, because the Heat system rose to meet it. A meta layer without a
ladder is not progression, it is the game slowly becoming easier until it stops asking
anything — which is precisely what §5 exists to prevent, and why the ladder shipped in the
same batch rather than in the next one. Shipping the tree alone would have been the version
that earns the hostility.

**The load-bearing decision is that unlocking a cell buys an OPTION, not a NODE.** Every
obvious way to build this collapses into a tree you fill in: buy the node, own the node, and
by the endgame every hero wears all twenty-seven. That version throws away twenty batches of
work — AJ through BA priced every row against the two doors it closes, and a tree with no
closed doors has no prices in it. Keeping the equip step separate means the row stays a
three-way argument forever. What the meta layer buys is not power, it is **which arguments
you are allowed to have**: a row where you own one cell has no decision in it, and a row where
you own three is the decision the spec batches designed. That is why filling a tree makes your
choices better rather than making them for you, and it is the one rule in the design a later
batch could delete without anything breaking, which is why it is stated three times in the
code and pinned by a negative control.

**The end boss is the load-bearing piece nobody would have asked for.** The tree needed a
gate that was not "play more" — a completion counter would have made rows arrive on a
schedule rather than on a demonstration. Tying rows to *beating a fixed boss at a stated
difficulty* means the player has proved they can use what they already have before being given
more, and it makes the difficulty choice at the draft the most consequential decision in the
run instead of a testing affordance. It also gives the ladder somewhere to put its teeth: one
encounter that is FIXED, so it can be learned, and that gains mechanics rather than only
numbers as the rungs climb.

**On reporting a gate number rather than fixing it.** Difficulty 1 with an untalented party
measures 12% completions. It would have been easy — and wrong — to move rung 1's multiplier
until that read like a number a first run should have. This batch created that baseline, and
the batch that creates a baseline must not correct against it; four consecutive Devout batches
went wrong exactly that way. The number is the deliverable. The lever is one float.

## Batch BO — the ability draft, and tranche 1

**The cap exists to make the draft a decision rather than an accumulation.** Without it, an
elite that always offers an ability is just a slow drip of strictly-more, and by zone 3 every
hero is holding everything their spec can hold. Seven slots turns each offer into a question:
is this better than the worst thing I already have? The number is deliberately just above what
a run can currently fill, so the cap only starts biting on a route that hunted elites — which
is the same axis the map's risk already runs on.

**The protected core is the half of the cap that keeps it honest.** A cap with nothing
protected would eventually let a player trade away the ability their passive is built on, and
that failure would be silent: nothing crashes, the spec just quietly stops working and reads as
badly balanced. The reason the minimum is decided per spec rather than by a rule is that the
passives genuinely differ in what they read — Overburn needs a Burn applier *and* a spender,
Blood Frenzy reads nothing but a health bar — and a rule general enough to cover both would
either over-protect the Berserker or under-protect the Pyromancer.

**Declining had to be free, and that is a statement about how a build should end.** The
alternative — take one or lose the offer — makes a finished kit worse the longer a run goes on,
because eventually every card on offer is worse than everything you hold and the game is asking
you to make yourself weaker. A settled build is a legitimate end state, and the no-return rule
is what stops "no thank you" from being asked again three fights later.

**Class-wide abilities are weaker on purpose, and it is the interesting half of the design.**
An ability that feeds no passive is unconditional, and unconditional is worth more than it
looks in the fights where your engine is not running — the first two turns, the fight after
your beast died, the boss that resists your status. If they were priced at spec strength they
would be the safe default in every draft and the spec pools would stop mattering. Slightly
weaker but always-on gives them a role instead of a rank.

**On authoring machinery before content.** The order was not a preference. The schema decides
what an ability has to carry, and eighteen abilities authored before the pools, the cap and the
protected cores existed would have been authored twice — once against a guess and once against
the real shape. The same argument applies to the ninety-six: the tranches exist so the shape can
be wrong early and cheaply.

**On shipping two cards whose stated reason turned out to be false.** Call the Wilds was
specified around a Loyalty loss that does not exist, and Called Volley around a Focus clear that
area attacks have never caused. Both still ship, because both name a real axis and the axis
survives the correction — rotation *is* taxed, just by a cooldown rather than by the meter, and
Focus surviving a volley *is* worth a card even when it is a guarantee rather than a
distinction. What changes is that the reason in the file is now the true one. A design note
built on a premise nobody re-read is how a system acquires numbers nobody can defend.

---

## Batch BP — the Warrior draft pools

**On paying a named debt rather than a discovered one.** BO shipped eighteen abilities and wrote
three empty arrays into the pool table with a comment saying why. That is a small thing that did
a lot of work: the gap was visible in the data, not just in a changelog, so it could not quietly
become permanent. A batch that had padded the Warrior pools with hurried content to avoid an
awkward empty array would have spent the good version of these six.

**The arriving-stance principle is the only genuinely new idea in the batch, and it came out of
a mechanical problem.** An ability that switches your stance is, on its face, a tax: you cast it,
you get a thing, and then you are somewhere you did not ask to be. The fix is not to make the
switch optional — that deletes the interesting part — it is to make the switch *the point*, by
having each branch pay out in the currency of the stance it leaves you in. The Aggressive branch
buying defence reads backwards for about two seconds and then reads obviously right. Which is
exactly why it is written down as a rule: the intuitive authoring produces the inverted card, and
the inverted card still looks fine on the tooltip.

**On bypassing armor instead of penetrating it.** Armor penetration in this game is a fraction
*of* the target's armor, so a clause promising "+50% armor penetration" does nothing at all
against an unarmoured enemy — and most enemies are lightly armoured. The upgrade pool already had
a rule against exactly this shape (an upgrade must be able to change the ability it is paired
with), and the same reasoning applies to a card's own text. A bypass is a smaller-sounding
promise that is always true, which is worth more than a bigger-sounding one that is sometimes a
no-op.

**Covering Guard is the batch's best card because it takes a stat somewhere it has never been.**
The Warden's Block is the only effect in the game that stops a blow *entirely* — no reduction,
no redirect, nothing on the other side of it — and until now it only ever protected the body it
belonged to. Lending the roll rather than the body keeps that property intact: nothing moves to
him, so it is not Interpose with extra steps and it is not a taunt. Reading it live rather than
snapshotting it is what makes it a build rather than a button: a Shieldwall raised after the ward
deepens the ward.

**Eye of the Storm ships flagged, and the flag is the honest part.** Two turns in which the party
takes nothing is a large effect and nobody should pretend otherwise. What makes it worth shipping
untuned is that its own scaling is the tension: it is best exactly when the situation is worst,
and worst against the small heavy-hitting fields where a Warden is already comfortable. That
shape is more likely to be right than any number we could pick for it in advance, so the number
waits for play.

**A negative control found a fault in this batch's own code, which is the entire reason to run
them.** Eye of the Storm's mitigation was written three times in six lines — the apply, the chip
text and the chip's power — and the last write silently won. A wrong figure in the first two
would have been unobservable. The repair is a local, and the general rule is the one this project
keeps re-learning in new places: a number written twice is a number that will eventually
disagree with itself, and the test that catches it is the one that deliberately breaks the first
copy.

## Batch BQ — the Mage and Cleric class pools

**The seam was the thing worth fixing, not the pools.** BO built a draft that draws roughly one
card in four from a class-wide pool, and then shipped with every class-wide pool empty. That is
not a missing feature, it is a quarter of every offer being dead — a hero was shown three cards
and only ever really offered two-and-a-bit. Filling half the seam is worth more than it sounds
because the half that was empty was *structurally* empty rather than thin: no amount of good luck
would have found a class card.

**The rule that makes class abilities interesting is that they are worse.** It reads backwards
and it is the whole design. A class card feeds no passive: a barrier does nothing for Overburn, a
heal does nothing for Ruin. If it were as strong as a spec card it would be the safe pick in
every build and every Mage would end up holding the same six. Slightly weaker but always-on makes
it the card you take when your spec's engine is not online yet — which is a real role and one no
spec card can fill, *because a spine that provided its own answer would stop being a spine*. The
Pyromancer having no defence is not an oversight AR left behind; it is what he is.

**And that rule cuts the other way too, which is what Chastise found.** Checking that a class
card is weaker than the *spec abilities* is not enough — it also has to beat doing nothing, and
"doing nothing" in this game means casting the free core attack. Chastise loses to Smite on
damage, costs Mana and a cooldown Smite does not, and wins only 4 Break. There is no board state
on which pressing it beats simply attacking. It ships as written because the numbers are the
brief's, but the lesson generalises past this card: **the floor for a class ability is the free
basic, not the spec kit.**

**Undying Vigil is the deliberate exception and the pool needs one.** Five of the six Cleric
cards are unconditional floors; one of them gets *better* the more spec-specific the build is —
Holy's big heals fork, the Devout's shield-conversion trickles outward, the Occultist's lifesteal
spreads. A pool where every card is a floor teaches the player that class cards are filler. One
card that rewards a real build is what stops that.

**Mirror Image and Magic Barrier exist to not dominate each other.** Two defensive cards in one
six-card pool is one too many unless each answers something the other cannot, so the images are
spent only by single-target attacks and the barrier eats a share of everything. The AoE clause is
not a balance patch bolted on afterwards; it is the reason there are two cards.

**Dispel's enemy half is nearly decorative and saying so is the deliverable.** Exactly one
beneficial status exists on the enemy side of this game, from two of nineteen kinds. The card
ships whole because the ally half stands on its own and because authoring enemy buffs is a
content decision rather than a repair — but a card whose text promises a symmetry the game does
not have is worth flagging before somebody balances around it.

**The exclusion list turned out to be the hard part of Dispel, and it is the interesting kind of
bug.** "Strip beneficial effects from an enemy" derived as "anything that is not a debuff" is
correct, obvious, and would have stripped the party's own marks — Covenant of Ash, Quarry's Mark,
the snare line, a Feint — because a *mark is deliberately not a debuff*. The rule that reads
cleanly at one site is wrong because of a decision made at a completely different one, and the
only defence is writing the exclusions down with their reasons attached.

## Batch BR — the Hunter and Warrior class pools

**The seam is closed, and the debt that remains is a different debt.** Batch BO opened a
one-in-four class card that rolled into an empty pool for every hero in the game; BQ filled half
of it; this fills the rest. What is left owed is not the seam but the *depth* — spec pools are
still two deep — and that distinction is worth keeping visible, because "the draft is finished"
and "the draft works for everybody" are different sentences and only the second one is now true.

**Iron Will's Break half had three plausible implementations and only one of them is the
ability.** "The meter cannot fill", "Broken is refused" and "the meter caps at 99" all read
identically in a short test: he does not break. They are three different cards. The first throws
the pressure away, so the enemy's work is erased; the second lets the meter sit full, so he breaks
on the very next point and the trance bought a turn rather than a window; only the third leaves
him at 99 — pressure counted, refused, and *deferred onto the turn he stops being immune*. That is
what makes it a delay rather than a negation, and it is the more interesting object: the cost
arrives, it just arrives later, and the player can see it coming.

**A card that reads damage taken is a different card from one that reads missing health, and the
second one is what you write by accident.** Battle Trance needs an accumulator; a share of current
missing health needs nothing at all. The lazy version is a plain low-health heal that pays most to
whoever is already losing; the real one pays most to whoever is being hammered *right now*, which
is a Warrior who committed rather than a Warrior who is dying. The accumulator is the whole design
and it costs one field.

**Hits, not casts, is a rule about what makes a build.** A charge bank that spends one per cast is
a flat bonus. A charge bank that spends one per hit means a multi-hit kit and a charge bank are
worth seeking out *together*, and that is the difference between a card and a combination. It is
also the kind of rule that has to be set once and applied everywhere, because the answer would
otherwise be decided by whichever loop each effect happened to be written inside.

**Two of the twelve collide with talent node names and both ship anyway.** A node's name is not an
ability name and nothing resolves it, so the collision is a label problem rather than a break —
but Iron Will collides with a live status label as well, in the same class, on a spec that can hold
both. The answer was to give the ability its own status id so nothing can overwrite anything, and
then to say so loudly rather than quietly picking a different word. Renaming is one string and it
is the designer's call; discovering the collision a year later is not.

**Warcry is bigger than the spec card it sits beside, and the term that saves it is the one nobody
would think to check.** On its headline number a class card beats a Berserker spec card, which is
exactly what the "weaker than spec" rule exists to prevent. What keeps the ceiling right is Battle
Shout's bleed scaling — a term Warcry has no version of — so in the build the spec card belongs to
it runs well past the class card. The lesson is BQ's own, arriving from the other side: compare
against what the ability actually does in its own build, not against the number on its card.

## Batch BT — tranche 2, the Mage nine

**The question a pool asks changes when it stops being empty.** At two cards a spec, the only
useful question was what *gap* an ability filled — the pool was so thin that anything coherent was
an improvement. At five, that question stops discriminating: five cards that each fill a different
gap are still five cards nobody plans a run around. So the rule from this tranche on is that every
ability names what it *builds with* — a talent node, another card, a capstone — and the line ships
beside the definition and in the table a player reads. It is not documentation of the design; it
is the design's own acceptance test. A card that cannot name what it is played beside has not been
designed yet.

**Slow Burn and Stoke are a deliberate two-card combo, and shipping a known-strong pairing on
purpose is different from shipping one by accident.** The Pyromancer's spine is deferred damage:
he is weak until he cashes in, and every payoff he owns reads a bank that shrinks under him while
he does nothing about it. Stalling the field and then doubling one stack is exactly the play that
spine should be able to reach — and it costs two cards, two casts and two turns, which is a real
price. The reason to say so out loud is that the next reader will find it and assume it was
missed. It was not.

**A card can be strictly worse than a talent node on every number and still be worth shipping, as
long as the reason is the acquisition channel and not an oversight.** Flash Freeze loses to Glacial
Prison on cost, initiative and cooldown. What it has is that a Winter or a Thaw Cryomancer can
actually get it: the node lives in one lane of one tree and has to be bought, and two thirds of his
builds will never see it. That is a real distinction — but it is only real if it is stated, because
the failure mode is a later batch reading the two side by side and "fixing" the card by making it
cheaper, which would make the node pointless instead. The perfect is what keeps the card from being
dominated outright, and it buys the one thing no node can: the boss exception.

**Correcting a brief's premise toward the code is worth more than implementing it as written.** The
brief said the Arcanist has no Resonance consumer at all and that Arcane Bolt would be the sole
exception to "nothing removes Resonance". Stabilize has been that exception since Batch AT, and it
is recorded as one. What was actually true — that his *draft pool* had no spender — is a smaller
claim, and it turned out to be the more useful one, because it forced the question of how the two
spenders differ. Stabilize vents to a floor and is a way out; Arcane Bolt halves and is a change of
slope. Two spenders with the same shape would have been one card with two prices.

**A one-tab indentation error made an effect fire only for players holding an unrelated ability.**
Arcane Echo's per-hit hook landed inside the Arcane Arrows block instead of beside it, so it
worked exactly as designed for anyone carrying five arrow charges and did nothing for everyone
else. Nothing crashed; the log simply never printed. It was caught because the suite drove the echo
directly rather than asserting that the cast returned — which is the whole argument for building a
check that a broken implementation still fails, restated in a new place.

**Watching a smoke run is a different instrument from running a suite, and it found three lies the
suite could not.** A perfect Flash Freeze announced that it had taken an unbroken boss when the
target was a raider; Inner Arcane reported the Resonance it asked for rather than what landed, so a
hero who cannot hold the meter read "+2 (now 0)"; Stoke printed "1 turns". None of the three is a
mechanical fault and no test would have been written for any of them. They are all cases of the
log describing a bigger or different event than the one that happened, which is the class of defect
that teaches a player the wrong rule.

## Batch BU — tranche 2, the Cleric nine

**The first two cards whose value is measured on somebody else's sheet.** Every draft ability
before these paid off on the sheet of the hero who cast it. Recant hands an ally back 30% of their
maximum resource and Anointing makes every ally's attacks apply Ruin — so both are worth a
different amount in every party, and the question they ask a player is about the *party* rather
than about the hero holding the card. That is a genuinely new axis for the draft and it is why
they lead the changelog entry. It also means neither can be balanced by looking at one hero's
numbers, which is worth remembering the first time somebody wants to tune them.

**Three of the brief's premises were stale, and all three were found the same way: by reading the
site before writing against it.** This keeps happening (AR, AX, BD, AY, BS, BT and now BU), and
the pattern is always that a claim was true when someone wrote it down and a later batch moved the
ground under it. Two of the three here were harmless once caught — nothing was the first thing to
restore an ally's resource, and Focus is a second resource rather than a third primary one. The
third was not: Ordination's lowest-Faith targeting was justified by an Apostle release loop that
Batch BG made impossible two batches ago. **The rule was right and the reason was wrong**, which
is the most dangerous shape a stale premise can take — a later batch reading only the reason would
conclude the rule no longer applies and "improve" the targeting into a player-chosen click. The
correction is therefore recorded as *new reasons for the same rule* rather than as a footnote.

**A temporary maximum-health change is the one leak this project has already paid for twice.**
`rot` was authored, implemented and dropped in Batch AQ because a mid-battle `max_hp` change
follows the party out of the fight through the victory sync, and Batch W's ~127,000 max-HP runaway
is the same fault at scale. Fortified Spirit is a third instance, and the interesting thing is that
the *right* fix was the smaller one: because the effect is explicitly temporary, there was nothing
to preserve, so a forced unwind beat adding a fourth sign to arithmetic that already carries three.
The general shape — **when a leak guard is expensive, ask first whether the thing being guarded
needs to survive at all** — is worth having.

**The clamp is the ability.** Fortified Spirit's decay would be invisible without one line that
pulls current health down under the shrinking maximum, and without it the card would be three free
turns of a bigger bar. It is a good example of a mechanic whose *interesting* half is a single
consequence rather than the headline number: an ally kept topped up pays for the loan, an ally
sitting at half does not, and that asymmetry is the whole decision the card asks a healer to make.

**"Landed" is not one thing, and the healing ledger had to pick.** `heal_amount` returns what a
heal was worth after multipliers, which is what this project has called "landed" since Batch BC —
but it includes the part that spilled off a full health bar. Reprisal needed the other reading, or
Sanctum's overheal spill would have been paid for twice: once as the overheal it came from and
again as the heal it becomes. The cost of getting it right was threading the recipient through
thirty-four credit sites, which felt disproportionate for one clause of one card and was not: the
alternative was an accumulator that silently over-counted in exactly the builds the card is
designed for.

## Batch BV — tranche 2, the Hunter nine

**An extra turn is the first mechanic in this game with no precedent to lean on, and the risk it
carries is not a balance risk.** Every other card in the draft can be wrong by a number; Preparation
can be wrong by an infinite loop. That changes what "decided" has to mean — the no-chain refusal is
not a nicety attached after the fact, it is the thing that makes the ability a mechanic at all, and
it belongs in the same breath as the effect rather than in a tuning pass. The other two rules fell
out easily once the first was fixed: the extra turn is a *whole* turn because that is what the
initiative loop already does with a unit it picks, and making it a partial turn would have meant
authoring an exception to a system that has none.

**The delay is what makes it a card rather than a bigger number.** "Take two turns now" is a
damage multiplier wearing a costume. "Take a turn after your next one" asks a question — what do
you spend the turn in between on? — and for a spec whose every status costs a whole cast, that
question is the entire subject of the ability. The counter armed at 2 rather than a bool is the
cheapest possible way to say it exactly, and it is a small reminder that the shape of the state is
usually the shape of the rule.

**A guard with no duration is a different design object from a guard with one, and the difference
is where the waste goes.** Bloodbond has no timer, so it is never spent on a turn where nothing
threatened the companion — which sounds like pure upside until you notice that it also means the
hunter can never be *sure* it is still there to sell. The cost had to go somewhere, and putting it
in the payment (half the blow, and it can kill him) rather than in a clock is what keeps it a
decision. A protective ability that cannot cost anything is a stat, not a choice.

**Reading a number "before" or "after" the blow that changes it is a design decision disguised as
an implementation detail.** Calibrating Shot's promise is "a fresh enemy pays nothing", and measured
after its own shot that sentence is false by a few Focus every cast — small enough that nobody would
ever file it, large enough that the card's stated identity would be a lie. The general point is that
a snapshot is worth taking whenever the ability's own effect moves the quantity it is paid on, and
the tell is a description containing an absolute like "nothing".

**Two readings of one sentence differed by a third of a card.** Ghostpack says "every companion he
has summoned this battle... including ones no longer standing", and the tempting implementation —
only the absent ones, so nothing double-dips with the beast already striking — makes the ability get
*smaller* the moment a beast arrives. A Pack build fielding two would be paid less than one fielding
none, which inverts the card's whole reason to exist. Where two readings are both defensible, the
one to take is the one whose magnitude curve points the same way as the build it is for.

**The most useful thing this batch produced is not a card.** It is the rule that an *ordered* action
goes to one companion while the passive strike-alongside goes to all of them. The Pack capstone had
been silently doubling anything that named the beast, and the reason nobody had noticed is that
until now only one ability named it. Writing two more forced the question, and the answer is worth
more than either card: it means the next Beastmaster ability has a rule to be authored against
instead of a precedent to be inherited from whichever line of code it happens to resemble.

## Batch BX — every hero drafts after an elite

**Reach and pacing are separate problems, and BO solved the wrong one.** BO's own objection to
offering a draft to all four heroes was that it would hand out ~26 picks a run — but that objection
is really about *the number of screens*, not the number of cards. Four sequential offers after every
elite would be tedious; four columns on one screen is a single decision that happens to have four
parts. The fix for "too slow" was a layout, and shrinking the reach to one hero at random was paying
for it with the feature.

**A screen that resolves as one action is a different screen, not the same screen with a button on
the end.** Once the promise is "reconsider the Devout before the Warden locks", every choice has to
be *staged* rather than committed, which means the screen holds state the run does not yet know
about. That is the whole implementation cost, and it is worth it for one reason: a player comparing
four columns is doing something a player answering four questions in a row cannot do.

**The rules had to stay in `run_state.gd` for the screen to be cheap.** The cap, the drop, the
no-return ledger and the fill-short rule were already there and already tested, so the second layout
cost a layout and nothing else. The tell that this went right is the drop step: the party screen and
the boss pick share one function and differ by a single Callable — one stages, one commits.

**A conditional instruction whose condition is false is not an instruction.** The brief said to add
a 1 HP post-battle revive *if none existed*. One existed, at 20% of maximum. Following the letter
would have cut a shipped number by 95% as a side effect of a rename-scale batch, and nobody would
have asked why. The cheap habit that catches this is reading the site before writing against it.

**Renaming prose is not a find-and-replace, and the failure is silent.** `\n` inside a GDScript
string is two characters, so the `n` makes "this\nbeast's gift" have no word boundary before the
word — a word-boundary regex skips exactly the hand-wrapped tooltips that matter most, and reports
nothing. A rename script that quietly does 90% of the job is indistinguishable from one that worked;
the only thing that found it was re-running the survey afterwards and expecting zero.

**A word that appears in both the code and the fiction should be renamed in one of them at a time.**
Doing prose and identifiers together would have produced a diff nobody could review, and the two
have completely different failure modes: a missed prose rename reads as a typo, a missed code rename
is a bug. Splitting them means the second half can be declined forever without leaving anything
half-done.

**Two copies of a rule disagree eventually, and "eventually" was two batches.** BV wrote the
ordered-action rule and applied it to the card it was authoring; the older card kept reading list
order, and BW saw it and correctly left it alone. Neither batch was wrong. What was wrong was that
the rule lived in a loop rather than in a function — so applying it to a second card meant copying
it, and copying it is what let the first card keep the old answer.


**A test that reports a verdict is only auditable by reading it; a test that reports a quantity is
auditable at a glance.** The two earlier hollow-verification cases were caught because a *figure*
looked wrong — a count that did not move, a rate that read zero. Nothing looks wrong about the word
`PASS`. That is the whole reason GATE 2 survived twelve batches of being quoted as evidence while
running no assertions at all: it printed a word, and a word has no shape to be wrong. So the repair
worth keeping is not the re-point, it is that gates now count. `GATE 2 PASS (165 checks)` carries
its own audit; a gate that runs nothing prints `(0 checks)` and is visibly broken to anyone
glancing at the line, which is the only kind of checking that actually happens every time.

**The corollary is that "zero" has to be loud rather than quiet.** An empty gate reporting zero is
only useful if somebody reads it, and the honest way to make sure somebody does is to fail. This is
the one place where silence is the failure mode — a gate with nothing in it is not neutral, it is a
gate that has stopped asking its question, and it should be as loud as a gate whose question got
the wrong answer.

**Making a failure legible and making it impossible are different jobs, and it is easy to stop
after the first.** Printing the check count fixes the audit — a reader who glances at
`GATE 3 PASS (2 checks)` and knows it should say 8 will catch it. But that reader has to exist, and
has to know the number, and has to be looking; the whole reason the original defect lasted twelve
batches is that nobody was doing any of those things. The count is worth having anyway, because it
is what makes the failure *explicable* once found. What actually closes the hole is the gate
asserting that it reached its own last line, because that needs no reader at all.

**A rule that only covers the case you happened to hit is a rule with a soft edge.** The reported
bug was a dead call at the top of a function, so the obvious rules — count the checks, fail on zero
— both key on the count being zero. Move the same dead call ten lines down and every one of them
passes again. The question worth asking of any structural fix is not "does this catch the bug I
found" but "what is the smallest change to the bug that gets past it", and here the answer was
moving one line.

## Batch CB — a conservative transfer hides its own bug

**The thing worth keeping from this batch is not a card, it is a shape: an ability that MOVES a
quantity from A to B cannot be tested by looking at the total.** Firedraw draws Burn off every
enemy except its target and deposits it on that target. The rule that matters is that it never
draws from the target itself — and every obvious assertion about that rule passes whether the code
follows it or not, because the transfer is conservative. Take four turns off the target and give
them straight back and the target is exactly where it started. The bug and the fix are
indistinguishable by arithmetic.

What made it testable was an unrelated card. Emberkeep doubles Burn at application, so under its
window the deposit is worth twice what was drawn — and suddenly drawing four extra turns from the
target is worth eight, and the two readings differ by four. **The general lesson is that a
conservation law is the enemy of a test, and the way past it is to find the thing in the system
that breaks the conservation and measure there.** It is the same move as measuring a mitigation
term at an amplified magnitude (Batch BS) — not because the shipped number is wrong, but because
the shipped number sits where the signal and the noise overlap.

**A second one, smaller and more embarrassing: the card whose text was false by one line looked
like it worked.** Frostbind promises that a bound pair reaching the freeze threshold freezes
together. It did not — the second freeze pushed the hold count past its limit and evicted the
first, so the pair took turns being held. Nothing crashed, nothing logged, and a smoke test showed
a frozen enemy and a bound pair, which is what the card promises if you are not counting. The
check that caught it asserts BOTH partners are frozen at once, and it only exists because the
brief happened to spell out the consequence ("which is how a one-hold Cryomancer comes to hold
two") rather than only the mechanic. **A design note that states the OUTCOME as well as the rule
is worth more than one that states the rule twice**, because the outcome is what a test can be
written against.

**And a note on stale premises, which this project keeps meeting.** Four things were named for
verification and two of them did not hold — including a name the brief believed had been freed two
batches earlier and which was, in fact, still attached to a live talent-granted ability. The
instruction to verify rather than assume paid for itself twice in one batch. What is worth
recording is that the failed premise was not careless: it was a reasonable inference from a real
change (BS did rename a node to dodge that exact collision — just a different node). **The most
dangerous premise is the one that is nearly true.**


## Batch CH — why three of the nine names moved, and what a name sweep is actually for

The brief for the Hunter nine predicted a crowded vocabulary and asked for the standing name sweep
to be run "anyway", with the instruction to treat a near-miss as a hit. That framing turned out to
be too generous to itself: the sweep did not return near-misses, it returned a live ability.

**HARVEST was already in the Survivalist's boss pool, and had been since Batch 33** — not a similar
name, the same name, on the same spec, resolving through the same keyed resolver. And the mechanic
matched too. The interesting question is why a brief written with real care could specify a card
that already existed. The answer is that the brief was reasoning from the SHAPE OF THE POOL rather
than from the pool: the Survivalist's draft pool has no spender, and "he needs a spender" is a true
observation about the DRAFT pool that is false about the spec, because his spender lives in the
boss pool instead. **A gap in one acquisition channel reads exactly like a gap in the design.**

That generalises past this batch. The project now has two ability pools per spec with different
acquisition channels, and the temptation each tranche is to audit the one being filled. The check
that would have caught this is cheap and is not the name sweep: *before authoring, list what the
spec can already have from every channel, not just the one you are adding to.*

**KINDRED and TRIPLE TAP are the ordinary case and are worth recording only for the rule they
confirm.** Both were flagged by the sweep working exactly as designed, and both moved rather than
shipping-and-being-flagged, on Batch BW's Vendetta precedent: when a name collides with something
whose id is save-bearing, the unshipped side is the side that moves. That rule is cheap to follow
and it keeps being right.

**The half of this worth carrying is about what a rename does NOT fix.** Renaming Harvest to Cull
would have satisfied the resolver and left two abilities doing the same thing in the same spec —
the Deadfall/Snare Trap failure, which took fourteen batches to notice and which this batch's own
brief cited as the thing to avoid. **A name collision is usually a symptom; the duplicate mechanic
underneath it is the fault.** Unleash is the same story without the name: it collided with nothing
and duplicated Primal Surge outright. So the sweep that matters is not the one over names, it is
the one over what the spec can already do — and the name sweep is valuable mostly because it is the
thing that makes you look.

**A smaller note, on tests finding this batch's own faults.** Re-running the older suites was not a
formality: `test_batch_bo` walks every draft entry and asserts each carries a perfect, which caught
Reacquire shipping with an empty one, and fixing that surfaced Drumfire promising a fourth arrow
while carrying the flag that suppresses it. Neither would have failed a parse, a smoke or a live
battle. **The suites that pay for themselves are the ones that assert a PROPERTY of every entry
rather than facts about particular entries** — a per-entry loop written three tranches ago is what
caught a card authored today.

## Batch CP — the clamp, and why the verification was the larger half

§0 is three lines in three places, and it is the smallest part of the batch. The reason it needed
doing is that CO's refusal was scoped correctly and therefore could not reach these three: an
ability that also converts a resource must still cast when its buff would not improve, so the
refusal stops at the door and the downgrade happens inside. Separating "this cast is pointless"
from "this cast is harmful" is what let both rules be right — CO refuses the first, CP clamps the
second, and neither had to widen into the other.

The census matters more than the clamp. The obvious tidy-up here is to clamp `update_status`
itself, once, and be done; the census exists to say why that would be a bug rather than a
simplification. Two sites read the standing power, subtract one, and write it back — they are
countdowns wearing the same function — and a global max would make Held Breath and Hunter's
Instinct unspendable forever, silently. That is the shape of nearly every fault this project keeps
finding: not a wrong number, but a right number read by something that wanted a different question
answered.

The rest of the batch is about instruments, and the finding is uncomfortable in a useful way. The
battery had not been run since CE. In that gap CN folded 105 orphaned Perfect bonuses into base
effects — a good change, deliberately made, well documented — and roughly seventy assertions across
seventeen suites have been asserting the pre-fold numbers ever since. Nothing failed loudly,
because nothing ran. CD had already built the one instrument that can see another suite failing,
and it did see it; what was missing was anybody running the battery CD lives in. The lesson is not
"write better tests", it is that a test suite is a claim about the present tense, and a batch that
ships without running them is a batch that has stopped making that claim.

Two of the four instrument faults were the harness rather than the code, and both were mine to
create. A hung suite takes the whole battery with it, so the counts after it go missing rather than
wrong — and a count-diffing rule cannot see a count that was never printed. Worse, killing the hung
suite's Godot does not kill the battery that spawned it, so a second invocation ran alongside the
first into one log directory and every number became whichever process finished last. Nothing
errored. That is the same failure as a check that can only pass, arriving through the reporting
layer instead of the assertion layer, and it is why the watchdog and the lock are in the script
rather than in a note.

The hint deadlock is recorded as a near miss worth keeping. Both orientation cards await a signal
only a real player emits, behind a guard that every hand-driven suite satisfies; CM answered that
trap by setting two Profile flags inside the one file it had just written, which fixed CM's own gate
and left four older suites to hang. A flag somebody has to remember to set is not a guard. The fix
was written and then reverted, because it did not unhang the four suites it was aimed at, and
shipping a product change that does not fix what it aimed at — in a batch whose §0 is the only
sanctioned code change — is the scope creep that makes a later failure impossible to attribute.
Reverting it cost nothing and keeps the batch readable.

Finally, two of the brief's own numbers were wrong and both corrections came from measuring rather
than arguing. The literal-digit rule is at 89 sites, not two hundred, and most of them are prose
that was never a resolved value — so CL's decision to report rather than assert was right, and the
honest form is a baseline that catches the next one instead of a gate that fails against correct
text today. And the Perfect biconditional is not a biconditional: the half that is project law
holds at zero violations, and the converse has been false since long before the batch that
supposedly caused it. Naming the five exceptions is worth more than enforcing a rule the corpus
never followed.

## Batch CS — a sequence that grows without getting harder

The Sharpshooter's basic attack is the action he presses more than any other, and it is now the
only ability in the game that runs more than one timing window. Everything difficult about this
batch follows from that one sentence: a mechanic that scales with a meter, attached to the button
a player hits most, is exactly where a scaling difficulty curve does the most damage.

The cap at four presses is the whole design, not a rounding. Focus has no ceiling by deliberate
choice — the spec's identity is that patience keeps paying — so "one press per 50 Focus" with no
cap makes 400 Focus a nine-press sequence with a tightening window. That is not a hard ability;
it is an ability a player without the reflexes cannot use at all, on the attack they press most,
and losing access to your basic attack because you played your class well is the failure that
sank timed hits in Legend of Dragoon and Mother 3. The cap is recorded in three places with its
reason attached, because a later batch reading "four" without the reason will read it as
arbitrary and raise it.

The harder half was §4: each press must be narrower than the one before, and the whole sequence
must be about as hard to land at four presses as at one. Those pull in opposite directions, and
the resolution is that the OPENING window widens as the count rises. What made that a real
decision rather than a slider is that **nothing in the project can measure it.** The bot never
runs the bar — it rolls a grade off fixed probabilities — so no sim, no battery run and no
telemetry can tell whether a four-press sequence is actually as achievable as a one-press cast.
The number had to come from a model, so the model is written down: difficulty is time inside the
window, which is the standing rule the profiles were already authored to; a player's timing error
is roughly Gaussian; a press's risk is that Gaussian's tail outside the window and a sequence's
risk is the sum of its presses'. Under it, holding the total risk flat costs a 1.86x opening
window at four presses rather than the 4x a naive reading suggests, because the tail is steep.
The gate re-derives the table from the constants rather than trusting it, so a hand-edited row
cannot pass silently — but the assumption underneath is a guess about human reflexes, and it is
flagged as one.

The Perfect window deliberately does not widen with the press count, and that is where §3 and §4
would have quietly contradicted each other. §3 says damage resolves off the first press so that
deep Focus makes him ramp faster rather than hit harder per swing. §4 says the opening window
widens with the count. Apply the widening to the Perfect window too and the first press — the one
that sets the damage — becomes easier to Perfect the deeper his meter runs, which is precisely
the damage increase §3 exists to prevent. Only the Good window widens, because "landing the
sequence" is defined in terms of Good or better, and that is what the constant-difficulty rule is
about.

Partial credit replaced the worst-grade combine rather than joining it. CN shipped multi-press as
a parameter with a placeholder rule — the set is worth its weakest press — and labelled it as a
placeholder. Leaving both reachable would have been two answers to "what is a sequence worth",
which is the shape of the `no_skill_check` scar: the flag and the criterion disagreed silently and
a test passed by reading the wrong oracle. The combine and its ordering table are deleted.

Two things in the brief did not match the repo and are reported rather than silently obeyed. The
brief describes the full-sequence bonus as "the Perfect bonus, +20 Focus"; Quick Shot's actual
Perfect bonus is +10 Mana, and +20 Focus belongs to Aimed Shot. Since Quick Shot is a protected
core the Beastmaster and the Survivalist also carry, changing its Perfect bonus would have
changed two other specs' basics, so the +20 was implemented as a named full-sequence bonus and
Quick Shot's own Perfect was left alone. And the brief's flagged sentence — that a full four-press
sequence should be worth meaningfully more than four single presses — only holds if the bonus is
read against per-press Focus rather than against four separate one-press casts. Both readings are
in the changelog for the designer to rule on.

The gate is live because it has to be. The bot cannot press a bar, so partial credit, the
tapering windows and the tell are exercised nowhere in the existing battery; `check_cs.gd` spawns
a real battle, drives the Sharpshooter's bar by hand at every press count the design allows, and
measures what the sequence actually paid. It was then broken on purpose five ways — the cap
raised, the per-press figure moved, partial credit removed, the Perfect window widened with the
count, the widening table flattened — and it caught four. The fifth, moving the per-press Focus
figure, passed clean, because every payout assertion was written in terms of the constant and so
followed it. That gap is the reason the payout numbers are now pinned to the values the
documentation quotes: a figure flagged as the designer's to move is exactly the figure that must
not move without the documents that quote it moving too.


## Batch CW — why the project guide got split in two

The knowledge sync had a ceiling and `CLAUDE.md` was eating it, but the size was the symptom.
The real problem was that one file was answering two different questions — "what rule binds me"
and "what happened here" — and the second kind of content grows without limit while the first
does not. A block per batch since the beginning meant sixty narratives around twenty rules, and
the rules lost.

The test that decided every line: does it tell a future session what to do or not do? Everything
else had somewhere better to be. What happened is the changelog's job and always was. What is
true right now needed a home that could not grow, which is why `state.md` is rewritten rather
than appended to — an append-only "current state" file becomes a second changelog within a dozen
batches, and then nobody trusts either.

The part worth defending is the gathering. A rule stated inside a story about the batch that
learned it reads as history, so it gets skimmed, and then it gets rediscovered the expensive way.
The `inquisitor` pool key is the sharpest example in the project: writing `devout` raises nothing
and resolves nothing, so the batch that gets it wrong ships cards no hero can be offered and
finds out later. That is not a fact about a batch, it is a landmine with a note beside it, and
the note belongs where someone will read it before stepping.

Writing the stamp-gate rule proved the point against itself. The first version was wrong — a grep
matched comments rather than assertions and reported half the real count — and it was only caught
by going and reading the suites. A rule asserted from a document about the code is exactly the
thing that rots; the fix was to check, and then to write the grep into the rule so the next
session checks too.

Reports moving into the repo is the same instinct applied to the other direction of the relay.
The reports were being retyped by hand between two instances, and a hand copy that drops something
is invisible — CL's overflow measurement was reported missing while sitting in the file it was
supposed to be missing from. A committed file cannot be mistyped in transit.


---

## Batch CX — the cut, and three rulings

Three of the four items this batch carried were one-line design decisions with real code behind
them, and the fourth was a decision not to spend a week. What is worth writing down is what the
work turned up on the way to doing it.

**The cut was never really about size.** 494 KB against a 400 KB threshold is a number, and moving
23 entries out is mechanical. The part that mattered is that eleven suites asserted their own
changelog entry against the live file, and **eight of them would have gone on passing after the
entry left** — a bare `contains("Batch BS")` is satisfied by any later entry that mentions BS in
prose, and later entries mention each other constantly. So the cut would have looked completely
clean: green suites, correct counts, and eight checks quietly asking nothing.

That has now happened three times here. BZ caused it in `test_batch_bb` and left it; CD found the
same shape in `test_batch_bo` two batches later and repaired one of them. The lesson is not
"anchor on the heading" — that was already written down. The lesson is that **the batch that moves
the entries is the only batch that cheaply knows which suites care**, and leaving the re-point for
later converts a mechanical edit into an archaeology problem.

**The verification found its own bug, which is the argument for writing verification you do not
believe you need.** Batch BF's `<h2>` wraps across two lines, so a line-anchored extractor counted
107 headings where the archive holds 108. Nothing about the split was wrong; the *checker* was.
It surfaced only because two different counting methods disagreed by one — and one is precisely
the error the byte-for-byte rule exists to catch. A checker that agrees with itself proves
nothing. The second script this batch ran re-derived everything from untouched backups rather than
from the splitter's own variables, which is the only version of that check with any independence
in it.

**Regalia is a good example of a bug that reads like a design question.** The state file described
it as one: wire it in, re-point it, or retire it. But the useful observation is that *re-pointing
alone would have changed nothing*, because the chooser names its candidates as literal strings and
Regalia was not in the list. An ability can be perfectly well-formed — correct payload, correct
target field, a description, an animation — and be unreachable because one function somewhere
enumerates six names and it is not among them. The data says nothing is wrong. Nothing throws.
It simply never happens.

And the two smaller faults underneath it were the same fault at different layers. The description
named `shield_charges` while the payload was `enemy_shield`; the log line named "Shielding" while
the ability was Regalia; and `battle.gd`'s comment counted two live shield sources when only one
had ever fired. **Three separate places asserting something the code did not do, none of them
checkable, all of them confident.** The comment is the one worth flagging — CU exists because a
comment is not evidence, and here was a comment that had been wrong since the day it was written
and would have stayed wrong forever, because nothing that could contradict it ever ran.

**The rename is the least interesting item and produced the most useful tool.** Sweeping a
candidate name against 700 abilities, nodes, statuses and runes is cheap once written, and it
rejected three of four candidates — including "Skullsplitter", which passes a word-level sweep
because it is one word and fails a human one because it reads identically to Skull Crack in a
combat log. The rule already said to treat a near-miss as a hit. What it did not say, and what
this batch learned, is that **the sweep has to be run against the components as well as the whole
string**, or a compound word walks straight through it.

**The thing this batch did not do is the one worth defending.** Per-hero relics is a good ruling
and the reason given for it is right — party-wide, a bar-swapping relic changes all four bars and
is a blunt object; per-hero it becomes a choice about which hero gambles. But it is a save-format
change with 25 read sites, four signature changes, two acquisition surfaces and thirteen relic
descriptions worded party-wide. The brief said to report the scope and stop
if it is large, and the value of actually stopping is that the four genuinely ambiguous
hooks — the victory heals, the rest heal, the resource floor — got reported as questions instead of
being answered by whichever way the implementation happened to fall. **A guess buried in a diff is
much harder to revisit than a question in a report.**

**And the suites found something nobody was looking for.** CW's `CLAUDE.md` split dropped every
batch narrative, and seven suites assert against text that went with it — ten red assertions and
an eleventh in the count-differ that notices them, sitting there for four batches because CT
through CW were all implement-only and no battery has run since CS. Two of the ten pass by
accident, matching a passing mention inside a surviving rule
rather than the block they were written for, which is the same "stopped asking its question"
pattern as the changelog case, arriving through a different door. That is the real cost of the
implement-only convention: not that things break, but that **the interval between breaking and
noticing is now measured in batches**, and the batch that finds it is never the batch that can
best decide what to do about it.


## Batch DA — the honest half of a two-part change, and the first copy-propagated defect

Two corrections, and they are opposite shapes. One is a magnitude going back; one is a refusal
going in. What connects them is that both were made possible by the *previous* batch reporting
something against its own interest.

**CZ discredited the measurement CZ was sized against, and shipped anyway.** That is the thing
worth writing down. Its §2 found that CY's Faith arrival row samples the Devout's own meter — the
one that holds and never releases by rule — so the "1.6 of the 5 a release needs" that motivated
the whole change had never been a measure of release frequency at all. The batch wrote that finding
up clearly, printed the row that *does* answer the question (0.81 releases a battle), and then kept
the magnitudes it had already sized against the bad number. Not dishonestly: it re-measured
afterwards and reported four combinations, one of which was the one this batch has now reverted to.

The general lesson is not "re-measure". It is that **a batch that discredits its own instrument has
acquired an obligation it cannot discharge in the same batch**, because everything it has already
built is sized against the discredited figure and unpicking that is a second batch's worth of work.
The right move is what CZ actually did — ship, flag hard, name the one-character alternative — and
the failure mode to avoid is the quieter one where the finding goes in the report and the
magnitudes never get revisited because the report reads as though the matter was settled.

**The half that survived and the half that did not split along a clean line, and it is not "how
big".** The threshold was sized against *structure*: a bar of five in a fight lasting three to five
turns per hero is too long, and that argument does not depend on the arrival figure at all.
The builders were sized against the *number*. So one stayed and both went back, and the
re-measurement confirms the split was real — the threshold alone still roughly triples releases at
every rung. **When an instrument turns out to be wrong, sort the decisions by what they were
actually resting on, not by how confident they felt.**

**The second reason the builders went back is the one that would have decided it even if the
numbers had been fine.** Three per absorb against a threshold of three means one absorbed hit is a
whole release, so a shielded ally never *holds* Faith — and Conviction pays on the high-water mark.
The mechanic did not get weaker; it stopped existing for allies. **A magnitude that changes what a
card IS is not a tuning change**, and it should never arrive as a consequence of a threshold moving
somewhere else. That is a different kind of reviewable event from "this number is too high", and
the two want different scrutiny.

**Glacial Prison is a small refusal with one interesting property.** Every other member of CO's set
calls `_apply_status` unconditionally and relies on `add_status`'s `max()` to discard a weaker
value; the gate's job there is to predict the max. Glacial Prison **guards its own write** — it
never calls the function at all on a Chilled target — so the prediction table has to mirror the
*guard*, not the value. Mirroring the value would make the gate propose a write the handler will
never perform, read it as an improvement, and stop refusing: CR §3's defect approached from the
opposite side.

**And it exposed how narrow this class of refusal really is.** The rule darkens a *button*, and a
button serves every legal target, so a picked-target card can only ever be refused when *no* enemy
would improve. On Glacial Prison one unfrozen enemy keeps it lit. That is not a flaw — Rime and
Bola have had the same scope since CO — but it is worth being explicit that **"refuse a cast that
would do nothing" and "refuse a cast onto this target that would do nothing" are different
features**, and only the first one exists. Building the second means a per-pick affordance, which
means a second decision site, which is the thing CO exists to prevent.

**The copied-helper rule is the first genuinely new failure mode this project has recorded in a
while.** Everything in the traps list is drift: one authority, edited, a stale copy left behind.
This is propagation — five gates carrying one enumeration hole because four copied the fifth's
walk rather than deriving one. The asymmetry is what makes it worth its own rule: **drift leaves
one wrong copy and a chance that a diff notices; a copy leaves N wrong copies, all born wrong, none
of them compared against anything.** Fixing the origin leaves four.

The sweep for others found the battle fixture `_spawn` in seven gates as four divergent bodies, and
the divergence has already cost twice — once when a copied `_report` drifted into two output
formats and the battery's grep silently missed one of them, and once when CQ removed two
`Profile.set_flag` lines from one copy on purpose and left them standing in two others with nothing
reporting the split. **Neither was found by a test. Both were found by someone reading two files
side by side**, which is the strongest argument for the rule: this defect class has no detector,
so it needs a habit instead.

## Batch DB — what a copied helper actually costs, and the shape that would not compile

DA named the failure mode and refused to fix it in the same batch, which was right: **a shared
fixture serving four legitimately different needs is a design problem, and getting it wrong breaks
seven gates at once.** This is the note on what the fix turned out to be, and on the two things
that were only visible from inside it.

### The divergence was worse than the census said, in a direction nobody would guess

DA reported `_spawn` as **seven copies, four bodies**, and that was exact. What it got wrong was
the *flag* half: it recorded CQ's removal as leaving the two `Profile.set_flag` lines standing in
**two** other copies. They were standing in **five**. The census counted bodies correctly and
described the divergence from memory, and the memory was wrong — **which is the copied-helper
failure arriving one level up, in the prose about the copies.**

### The interesting part is that the flags were dead, and had been for four batches

CQ removed them from `check_cm_live` because `battle._nobody_can_press()` had just made them
unnecessary. It is the same reason in the other five, and it was already true when CQ wrote it —
`_nobody_can_press()` is `sim or autoplay or headless`, and a gate is always headless. **So five
gates spent four batches executing two lines that could not affect any check they ran.**

They were not, however, inert. `Profile.set_flag` calls `_save()`. **The five gates were writing
the player's `profile.json` on every run** — a side effect nobody asked for, in a file no gate
reads, two hundred lines away from `check_ct` asserting that it leaves the player's save exactly
as it found it. **A dead line and a harmless line are not the same thing**, and the only way to
tell them apart is to follow the call rather than read the name.

### The shape that would not compile, and why that matters more than the fixture

The obvious consolidation is a base class: `extends GateBase`, every gate inherits `ok`, `_report`
and `_spawn`, **and not one of the several hundred `ok(...)` call sites moves.** It is the right
design and it does not work — **a `--script` SceneTree target cannot resolve its own base class**,
in either spelling, with the class cache present and correct.

**The way it fails is the point.** It prints `Parse Error: Could not find base class` on stderr,
runs **not one line** of the gate, and **exits 0**. A runner that trusts the exit code sees a pass.
A runner that greps for a check count sees nothing and prints `checks=?` — which four gates were
*already* printing for unrelated reasons, so it would not even have looked new. **The project has
been recording this fault since CP under `load()` returning a broken script; it is the same fault,
and the exit code is simply where it surfaces when the broken thing is the entry point.**

The fixture is a `preload`ed `RefCounted` instead, and it carries no `class_name` — that
registration lives in a gitignored cache only the editor regenerates, so a `class_name` here would
resolve on this machine and fail on a fresh clone. **Preloading by path needs no cache and cannot
rot.**

### A rule whose mechanism is right and whose list is wrong

CT's rule — *a `--script` harness can only compile files that name no autoload* — is correct and
was load-bearing here. Its written form lists "`Run`, `Profile`, `Talents`, `Classes` or `Relics`".
**`project.godot` registers three autoloads: `Run`, `Settings` and `Music`.** The other four are
`class_name` script classes, safe at compile time, and the gates have been naming `Talents` since
before the rule was written. **A rule that over-reaches gets quietly disbelieved**, which is worse
than one that is narrow and exact — the fixture needed to name `Talents`, and a literal reading of
the rule says it may not.

### What the battery cost, and why it is the batch's real finding

Five implement-only batches banked **72 failing assertions across 26 suites**, zero throws. Almost
none of them is a bug in the game: they are suites asserting a Faith threshold of 5 against a game
that releases at 3, and initiative literals that CY moved. **The stale-assertion bill is not paid
by the batch that runs the battery; it is paid by the batch that repairs them**, and DB deliberately
did not, because §0 bound it to changing no behaviour and a repair pass is a ruling per assertion.

---

## Batch DC — the Faith threshold assertions

### Why these came out ahead of the consolidation

Twenty-three of DB's seventy-two failures were one cause, and **none of them needed a ruling**.
CZ moved `FAITH_RELEASE` to 3, the code has been right ever since, and the assertions were simply
behind. The other forty-nine each need a decision about what the check should ask *instead*, which
is a different kind of work and a different kind of risk. **Taking the free ones first shrinks the
pile that needs judgement without spending any judgement**, and it leaves a known red rather than
a green that blesses an unreviewed value.

### Repairing to intent, when intent and the code agree anyway

Every one of the twenty-three was repointed to 3 because that is what the designer ruled — not
because that is what `battle.gd` currently does. Here the two agree, so the distinction bought
nothing on the day. It is still the right habit: the one time it matters is the time the code is
wrong, and you cannot tell which time that is while you are repairing. **CQ §3 learned this on a
talent that had been changed by accident, and re-pointing the assertion at the accident would have
made the accident permanent.**

The corollary is the reason the check counts are published beside the failure counts. A repair
that leaves the count alone is a repoint; a repair that lowers it is a deletion wearing a repair's
clothes. **Publishing both numbers makes the difference impossible to hide, including from
yourself** — which matters most when the temptation is strongest, at the end of a long pass with
one stubborn check left.

### The half of "stale" that was not stale

`test_batch_bi` asks that the Devout's passive block say his shield pays **2 Faith an absorbed
hit**. It was red, and every other red in that suite was an assertion that had fallen behind the
code. This one was the opposite: **the assertion was right and the game's own text was wrong.**

DA rolled the builders back from CZ's tripled rates and rolled back the constants only. The
Devout's passive description and his in-battle status chip both went on promising three. What
makes it worth writing down is *why it survived four batches*: the master document already said
two, so a reader comparing the docs to the game would have caught it in a second — but nothing
compares them automatically, and the suite that asks the question directly was already failing for
an unrelated reason. **A red check does not announce a second, different problem hiding underneath
it.** That is an argument for keeping the red pile small, and it is the second argument for doing
this batch before the consolidation rather than after.

### A moved threshold moves the instrument, not only the number

The repair that did not work first time is the one worth keeping. `be` measures how often
Communion advances an ally, by parking one at the top of the eligible band and counting fires. The
band moved from four down to two with the threshold, the literal was repointed — and the row still
read zero percent, next to a measurement of the same node at 29.8%.

At four-of-five, an advance left the ally at five and his stack count rose, so counting stacks
detected the fire. At **two-of-three, an advance takes him TO the threshold, which releases and
resets him to zero** — so counting stacks reads every fire as a miss. The detector had to become
the release counter.

**A threshold does not only invalidate the numbers an assertion pins; it can invalidate the way
the assertion looks at all.** The uncomfortable part is that `bf` already knew this — BF moved the
same band once before and left a comment saying the release counter is the only honest witness
there. The comment was in the right file, attached to the right function, and the repair was made
without reading it. Notes only work where somebody looks; **the ones that survive are the ones
attached to the thing that fails, and even then only if the reader is looking for a reason rather
than a value.**

### Batch DE — an instrument that got more expensive exactly as it got more useful

CD's count-differ watched five suites. DD widened it to forty-five, which was plainly the right
direction, and the battery went from 29.6 minutes to about fifty. Nothing was implemented badly.
The suite answered its question by running the suites, so **widening the coverage nine-fold
widened the cost nine-fold**, and the only lever anyone had left was to watch less.

That is worth naming as a shape rather than as an incident. **A test that spawns tests squares the
work when you widen it.** The tell is not slowness — slowness is ordinary — it is that the price
tracks the coverage one-for-one, so every improvement to the instrument argues against itself.
Once the cost curve looks like that, the fix is never a faster implementation.

The question that dissolved it was not "how do we make this cheaper" but **"what does this suite do
that the runner cannot?"** For the differ half the answer was *nothing*, and it had been nothing
all along: `run_battery.sh` was already spawning every target, already capturing stderr, already
running the same two greps. `test_batch_cd` was re-doing the run in order to look at it. The
comparison — the one thing the runner genuinely did not do — is about four hundred lines of
GDScript over files that already exist on disk.

**Redundancy is hard to see when the duplicate is in a different language.** The grep is in bash in
one file and a `RegEx` in GDScript in the other; the spawn is `"$GODOT" ... &` in one and
`OS.execute` in the other. Nothing greps as a duplicate. The comment at the top of `cd` explained
at length *why* a suite must run the suites to see a throw, and the explanation was correct and
the conclusion did not follow, because the runner was already doing the running.

Two smaller things fell out of it, neither of them planned.

**The asymmetry was already there.** The brief asked that a falling count be an error and a rising
one a notice. Writing it, it turned out to be the rule `an`'s band already carried — floor tight,
ceiling generous, "the floor is the half that catches a real fault". A convention for how to WRITE
a band and a rule for how to READ one are the same rule, and it had been sitting in a comment
being applied by hand.

**And one open question closed itself.** `state.md` carried an observation nobody could settle: the
battery read `an` at 6053 and `cd`'s sweep read 6055, and whether the two-check gap was draft
randomness or a difference between launching from the shell and launching with `OS.execute` needed
a deliberate experiment. There is one launcher now. The question is not answered; it is gone, which
is the better outcome and was not the reason for the change.

The part that should stay uncomfortable: **the failure baselines are worth more than the check
counts, and the check counts are what the brief was about.** With 47 known failures across 20
suites a 48th is invisible, and that is not a hypothetical — `bi` was right and the game was wrong
for four batches, hidden behind a suite that was already red for an unrelated reason. Baselining
the failure count per suite was three fields in a JSON file and one comparison. It closes a hole
that four batches walked past, and it arrived as a §3.

And it proved the point on itself within the hour. `test_batch_bo` has been recorded in every
document as `1025 /0–1 (the known flake)`. It is not: its floor of 1 is a stale documentation
assertion from CW's split, and the flake is a *second* failure that would read 2. **The band
admitted the observed value, so nothing ever contradicted the label** — DD read `bo` at 1, recorded
0, and reasoned that the flake had not appeared that run. The arithmetic worked either way, and
nobody looked at which check was red, because **a suite already excused by a known cause does not
invite the question.**

That is the failure mode the §3 field was built for, arriving from an unexpected direction. The
danger is not only that a NEW red hides behind an old one; it is that a *plausible reason* attached
to a red stops anyone reading it. **`bi` hid behind an unrelated failure for four batches. `bo` hid
behind an explanation.** The second is harder to see, because it does not look like an
unanswered question — it looks like a settled one.


---

## BATCH DH — WHAT A CROSS-SPEC CLAUSE IS ACTUALLY FOR, AND THE THREE THINGS THE BRIEF HAD WRONG

The gap the batch closed is easy to state and was invisible for the whole life of the draft: **all
120 abilities were authored inside their own spec**, one pool at a time, so no card ever referred
to another spec's vocabulary. Nothing was broken by that. It just meant the draft screen asked
"what does this hero want?" and never "what does this *party* want?", which is the more interesting
question and the one a four-of-twelve spec selection was built to pose.

Two cards already crossed the line by accident. Fault Line gives the Sharpshooter Break, and
Breaking Darkness amplifies every source of Break; Downwind copies whatever debuff an ally applied.
Neither was authored as a coupling — they are couplings because their authors reached for general
vocabulary instead of spec-local vocabulary. **That is the whole technique, and it costs nothing:
write the clause against the game's shared nouns rather than against the spec's own.**

**The rule that matters most is the one about naming, and it is not documentation.** A coupling the
player cannot see on the draft card is not a coupling, because the draft is where the decision
happens and the decision is made under time pressure against two other cards. Breaking Darkness is
the proof: DH changed nothing mechanical about it. It amplified allies' Break the day it shipped.
The clause is four lines of card text naming Fault Line and Turn the Blade, and it converts a
combo people found by accident into one they can draft toward. **Discoverability was the whole
deliverable and it was worth a slot in the batch.**

### The three claims that did not survive contact with the repo

The brief was careful and specific, and three of its load-bearing statements were wrong. All three
were wrong in the same direction — **they described the game as of a mental model, not as of the
code** — and each would have produced a different kind of damage.

**"Canis's strikes apply Bleed."** Asked for as new work. `Summon Canis` has read *"attacks with
you for 20% of your Attack, building 20 Bleed"* since the Beastmaster shipped, its arrival lays
Bloodhowl's 15 on every enemy, and its Loyalty gift is +2 Bleed a stack. Writing this would have
been **BD's Deadfall/Snare Trap duplication exactly** — the fault the brief's own §0 warned about,
reproduced in the same batch that warned about it. The tell was cheap: the clause named a card, and
nobody read that card's text. **The roster BR §1 tells you to sweep includes what the cards already
say they do.**

**"Battle Shout already reads enemy Bleed."** Battle Shout reads `bleed_buildup`, an integer meter
on the unit that bleeds out at 100. There is no `bleed` row in `STATUS_INFO` at all — it was
deleted at BJ §1 as unreachable, and the chip a player sees is *synthesized* from the meter in
`unit.gd`. An implementation that took the brief at its word would have called
`_apply_status(_, "bleed", …)` and indexed a table with no such key. **The distinction between a
meter and a status is invisible in prose and total in code.**

**"If statuses do not currently carry a source, say so and report the cost."** They have carried
one since Batch W — `_apply_status` stamps `src_name` so that later mitigation can credit its
caster. The brief had budgeted this clause as possibly-too-expensive-to-build and had given it
permission to wait; it cost a read. **The interesting half is that the brief was right to ask.**
The infrastructure exists but is *partial*: 53 of 204 single-line call sites pass `src`, so a
status applied by one of the other 151 reads as unattributed and Harvest pays it the base rate.
That is the safe direction — a missed bonus rather than a false one — but it is a real
under-payment, and it is the kind of fact that only appears if you measure the call sites instead
of confirming the field exists. **"Does the data exist" and "is the data populated" are two
questions and the second one is the one that bites.**

### The coupling that is worth more than the other eight

Shared Grief reads how many allies stand below half health, and it is the only clause in the batch
that couples two *engines* rather than two vocabularies.

Mercy accrues on the **crossing** below half — `_check_below_half` fires once, gated on
`was_above`. A hero who drops below half pays Holy one stack and then, for as long as they stay
there, pays her nothing at all. Meanwhile the Berserker's entire Blood Frenzy band **lives** below
half on purpose: Blood Offering exists to buy the band deliberately, and the spec is built to sit
in it. So the party composition that keeps a hero parked in Holy's generator is precisely the one
her generator cannot see, because it measures a transition and he is a steady state.

**The two specs are inverted from each other and that is what makes them fuel.** She is starved
when the party is healthy; he is strongest when it is not. One clause reading a *level* rather than
an *edge* converts his standing state into her resource. Nothing else in the batch has that
property — the other eight couple a status one spec applies to a status another spec reads, which
is useful and mechanical. This one couples two design intentions that were authored years apart and
never told about each other.

**The general form is worth keeping: when a meter pays on a transition, ask which spec parks in the
state it transitions into.** That spec is a partner nobody has written down.

## BATCH DI — A CLAUSE THAT LOOKS LIKE IT WORKS

DH shipped a good rule and half a mechanism, and the half that was missing could not be seen from
anywhere. Harvest pays the Survivalist more for a wound an ally opened than for one he opened
himself. The clause is four lines, it reads a field that has existed since Batch W, and it is
correct. It was also, in practice, paying almost nothing — because only a quarter of the code that
applies a status was telling the status who applied it.

**The interesting property is not the bug. It is that the bug had no symptom.** An unstamped status
and a status the Survivalist laid himself are the same value to that loop: both are skipped, both
pay the base rate. There is no log line, no warning, no visible difference between "the party
opened seven wounds and you were paid for one" and "you opened them yourself". A player would have
read the card, watched the number, and concluded the bonus was small. **The mechanism degrades into
a plausible design.** That is a much worse failure mode than a crash, and it is the one this
project keeps finding: BA's Harvest over-count, the Stalking Horse species, the vacuous assertions
in `as`/`at`/`aw`. A thing that is wrong loudly gets fixed in the batch that ships it.

**So the general rule is about ORDER, not about `src`.** When a clause starts reading a field it
did not previously read, the batch that writes the clause owes a count of how many writers actually
write that field. Not a survey of the field's existence — DH's comment correctly noted that
`src_name` had been stamped since Batch W, and that was true and useless. The question is never
"does this field exist"; it is "what fraction of the paths that should write it do". DH asked the
first question and got a reassuring answer.

**The second lesson is about how the coverage figure itself rotted.** The recorded number was 53
of 204. It had been quoted into `docs/state.md`, into DH's own source comment, and into this
batch's brief, and it was wrong — the true figure was 63, because 25 of the calls wrap across lines
and a single-line grep cannot see them. Nobody introduced an error; the measurement was simply
never re-derived, and a measurement that is easy to take badly will be taken badly and then
propagated. `check_di` §1 balances parentheses instead, and it skips the two *comments* that name
the function — which is the same fault one layer down, and would have made the new number wrong by
two.

**And the third is about what "the party" means.** DH's comment states that `heroes` carries the
companions. It does not, and the belief is not silly: `_living_hero_with` filters
`not h.is_companion` as though it might, four sites write `heroes + companions` because the union
is real, and `_hero_side()` exists solely to build it. A codebase that has *three* idioms for "the
party" will eventually have a walk that picks the wrong one, and the walk that picked wrong here is
the one deciding whether Aguila's Exposed counts as the party's work. **DI did not fix it**, because
fixing it moves a magnitude and this batch forbade itself that; it asserted it instead. An assertion
is how a belief stops being a belief.

## BATCH DJ — THE FIX THE LAST BATCH RECOMMENDED WAS THE WRONG ONE

DI ended by naming the thing it would not do and writing down how to do it: *"the fix is one word in
DH's loop (`heroes` → `_hero_side()`)"*. It was right that the batch should stop, right about why,
and **wrong about the word** — and the way it was wrong is the whole lesson of this batch.

`_hero_side()` is the union of the *living*. Harvest's loop is deliberately not: DH's own comment,
three lines above the line DI was proposing to change, says *"a hero who has since DIED still opened
the wound, so neither is filtered on `dead`"*. Taking the recommendation would have closed the
companion gap and opened a fresh one **in the same loop, in the same shape, in the same batch** —
a wound opened by a fallen hero would have dropped from paying 1.5 to paying 1.0, measured here at
**0.6664**. The second defect would have been introduced by the fix for the first, and it would have
been just as invisible, because the same thing is true of both: nothing logs it, nothing tests it,
and the number it produces is a perfectly ordinary number.

**A recommendation from the batch that found the bug is not evidence, and it is the most persuasive
kind of non-evidence there is.** It arrives with the finding, in the same voice, from the process
that was demonstrably paying attention. DI's report was careful, correct about the diagnosis, and
correct to refuse the fix. It still got the fix wrong, in one word, in a place where being wrong
costs nothing visible. The only reason DJ did not simply apply it is that the union had to be
*written out* to be typed at all, and typing it out is what made the `dead` question appear.

**That is the argument for spelling a thing rather than calling a helper.** `heroes + companions` is
uglier than `_hero_side()` and it is four characters longer. It also states, at the site, the two
decisions the site is actually making — which collections, and whether the dead count — where the
helper states one of them and hides the other behind a name that does not mention it. **The helper
is not wrong. It answers a different question, and its name does not say which.** A codebase with
three idioms for "the party" does not need a fourth; it needs the three to be distinguishable at the
point of use, and `_hero_side()` is only distinguishable if you go and read it.

**The second thing this batch found is what an `is_companion` filter is worth.** CV §4 recorded that
23 nodes are *"shorted by an explicit `is_companion` filter"*, and the sweep behind that number was
real — all 23 filters exist, exactly where it said. Every one of them filters `heroes`, which cannot
contain a companion. **They remove nothing.** They are, all 23, the author writing down an intention
against an array that had already satisfied it.

This is a nicer kind of wrong than it looks. The filters are *evidence of intent* — someone thought
about companions at that site and decided against them — and that is genuinely useful when you are
trying to sort a deliberate exclusion from an accident. What they are not is a mechanism, and the
consequence runs the other way and bites: **a site with no such filter is not thereby including
companions.** CV read the presence of the filter as the exclusion and, reasonably, read its absence
as inclusion — which is how four node texts came to be moved *to* "ally" on the strength of read
sites that reach no companion, and how `wd_tank_spank` came to be cited in the rule file as the
proof that the distinction works.

**None of those four were reverted here.** Reverting the text is one ruling; fixing the code is the
opposite one; and a sweep is not entitled to make either. What a sweep is entitled to do is put the
eleven sites in a table, say which each one *looks* like and why, and pin every one of them so the
table cannot rot — which is what `check_dj` §5 does. **A finding that is only prose has a half-life.**
DI's own §3 is the proof: it recorded the companion gap accurately, in three documents, and it also
recorded the fix, and one batch later the accurate part was still accurate and the fix was still
wrong, and nothing in the repository could tell the difference between them.

---

## Batch DK — the widening that did not land, and why it is the one worth writing down

DJ put eleven ally-worded effects in a table and ruled on none of them, because sorting a deliberate
exclusion from an accident is a designer's question. DK is the answer, and the answer was four and
seven. That part is bookkeeping. **The part worth recording is the one the brief got wrong.**

The brief listed five to widen and said of them: *"Empowerment, healing received, Break reduction,
healing and cleansing are all things a beast can plainly receive. Nothing in the code ever said it
shouldn't."* Four of those five are exactly right. The fifth is Tank and Spank, and the code did say
it shouldn't — in a comment, in the same function, a hundred and eighty lines below the line that
reads the status: *"a beast's blows go through `_companion_hit`, which never reads this block, so the
companions are correctly untouched."*

**Empower applies to a companion perfectly cleanly.** The status attaches. The chip renders. The
tooltip is correct. Forty seeded blows with it standing dealt exactly the same damage as forty
without it — not approximately, exactly, because the beast's damage path never asks. Widening that
loop would have produced a card that says "ally", a collection that contains the beast, a status that
lands on it, a visible chip, and no change to any number in the game.

**That is worse than leaving the word narrow**, and the reason is not subtle: a narrow word is
honest and a chip that does nothing is a lie the player can see. Somebody would have drafted around
it.

So the rule DK earns is not about companions at all. It is that **a widening is finished when the
effect arrives, not when the collection widens** — walk the chain from the loop to the number that
moves, and measure it on a live body. There are three places a widening dies and only the first is
the collection: the loop is narrow; a filter downstream removes it; or the read site below never runs
for that body. CV believed the second was the mechanism. DJ proved it never was — all 23
`is_companion` filters walk `heroes` and remove nothing. **DK found the third, which is the one no
source grep can see**, because there is nothing at the site to grep: the absence is a hundred and
eighty lines away, in a function with a different name.

**The second thing worth recording is what the ruling cost the rule file.** `CLAUDE.md` cited
`wd_tank_spank` as the worked example of why hero and ally are worth distinguishing. It was the
example precisely because it reads so cleanly — a party buff, an obvious beneficiary, a word that
tells you which. It was also, for the whole time it was cited, false. The distinction is still worth
having; this was never the proof of it, and a rule whose worked example is wrong is a rule people
half-remember. The example is Hold the Line now, and it is the example because it can be *measured*:
a summoned bear banks 20 Break from a blow that used to cost it 40.

**And the negative control is the whole of why any of this is believable.** Four effects paid four
units instead of five for the life of the project, and nothing anywhere said so — not a log, not a
suite, not a battery. A check written after the fix passes on the fixed tree, which is no evidence at
all. So `check_dk` empties `companions` for the length of one arm — precisely the collection these
sites walked before this batch — and asserts the beast gets nothing: Sanctuary heals it 0, Hold the
Line leaves it the full 40. **The control is what makes the measurement a measurement rather than a
description**, and on a failure this quiet it is not optional.

The last thing is small and is the kind of thing that comes back. Rallying Shout was grouped with the
two pure resource refuels, on the reasoning that a beast has no resource bar. True — and the card
also sheds 30 Pressure from *"the whole party"*, which a beast can plainly receive. Only the
ally-worded clause moved, because "party" is not one of the two words the sweep was about, and a
batch that quietly rules on a third word is a batch nobody can audit. **It is recorded as owed,
which is the honest place for it.**

---

## BATCH DL — THE CLAUSE IS THE UNIT, AND A WORD THAT MEANS EITHER IS A WORD NO SWEEP CAN CHECK

DK's last note ends with "it is recorded as owed, which is the honest place for it." This batch is
that debt paid, and paying it turned out to say something larger than the card.

**The interesting thing is not that Rallying Shout was wrong. It is that it was wrong in a place two
consecutive sweeps were standing in.** DJ §2 swept every broad ally-worded text in the project and
found eleven. DK §2 ruled on all eleven. Rallying Shout was *in both passes* — it was named, read,
and ruled — and the clause that was actually broken was never looked at. Not overlooked: **not
visible**. Both sweeps were sweeping for the word *ally*, and the broken clause said "the whole
party", which is neither of the two words. It was the half of the card nothing in the project was
searching for.

**So the failure was not a missed site. It was a unit-of-analysis error.** A sweep that iterates
abilities finds the ability, reads it, sees an ally-worded clause, rules on that clause, and moves
on satisfied — and the card is now half-ruled, in a way that looks exactly like a card that has been
ruled. The gate that pinned it made this worse rather than better: `check_dk`'s entry for Rallying
Shout pinned the PRESSURE loop as evidence the card was correctly narrow, while the ruling it was
recording was about the RESOURCE loop. **A pin on the wrong clause of a two-clause card is a pin
that certifies the thing you did not check.**

**The rule that falls out is one line: read a card clause by clause.** It is in `CLAUDE.md` now, and
the survey that came with it found six more cards with two clauses of different shape under one
word — Bulwark of Fortitude carries three shapes in a single sentence. None were ruled on. Naming
them is the work; ruling on six cards in a batch scoped to one is how a sweep becomes a rewrite.

**The second half of the batch is a vocabulary retirement, and it is instrumental rather than
tidy.** "Party" reads as either *hero* or *ally*. That is not a style complaint: it is precisely why
this clause survived. A word that means either cannot be swept for, cannot be checked, and cannot be
wrong in a way anybody notices — a text saying "the whole party" is *unfalsifiable* against its read
site, because whichever collection the code walks, the word was arguably right. **Retiring it is
what converts a judgment call into a check.** Every use is now *hero* or *ally* (or *warband*, where
the group is the enemy side), and `test_batch_bx` §4b keeps it retired in the same place and by the
same construction §4 already keeps "beast" retired.

**The check was shown to bite before it was trusted, on three surfaces**, because an instrument
added without a control is an instrument nobody has tested — and the previous retired word's check
had already earned that discipline by catching seven live uses in DK before its battery.

**And a smaller thing worth keeping, because it is the second time this shape has appeared in three
batches.** DK recorded the reason for the resource clause as *"a companion is built with no
`resource_name` and `max_resource` 0"*. The first half is true. **The second is not** —
`max_resource` is `unit.gd`'s default 100 on a companion, never overridden at the summon. Nothing
depended on it being 0, so nothing failed, and the sentence sat there reading as an explanation. It
would have become load-bearing the first time somebody widened that loop "because a beast's bar is
zero anyway". **A reason recorded beside a decision is a good practice that creates a new place to
be wrong**, and the fix is the same one the project already applies to numbers: derive it, do not
recall it. Rallying Shout's resource loop now carries the `resource_name` guard the other two
refuels already had, so the reason is true *at the site* rather than only in a comment.

**One admitted asymmetry.** §2 corrected four false *ally* words it did not strictly own — three
battle-log lines and Consecrated Ground's Faith clause — because each sat in the same card or one
screen away from a text §2 was moving, and leaving them would have made those cards newly
misleading rather than merely imprecise. Texts with a false *ally* and no "party" anywhere near them
were reported instead. **That line is arbitrary in the small and defensible in the large**: the
batch's remit was one word, and every departure from it is named.

---

## Batch DM — a batch that widened nothing, and why that is the measurement

DL listed six more cards carrying clauses of two different shapes under one word and ruled on none
of them. DM read all six clause by clause: **sixteen clauses, fourteen of which carry a collection,
and all fourteen collections were already correct.** Bulwark of Fortitude's four, Consecrated
Ground's three, Divine Wrath's two, Battle Shout's group clause, Hold the Line's two group clauses,
Sacred Resolve's two — every one of them says what its read site walks.

**That is a finding, not an absence of one.** A thread that has run nine batches, each finding the
next thing, has no way to end except by someone doing the work and reporting that the work came
back clean. The alternative is abandonment, which reads identically from outside and leaves the
next author to start again from the same suspicion. **A batch that widens nothing has still
measured something, and the measurement is what closes the thread.**

**What was actually wrong was a scope this thread had no word for.** Battle Shout and Hold the Line
each hand five Rage to the *caster* — one body, which is neither the four nor the five. The whole
vocabulary the thread built (hero, ally, and no third word) is about groups, and a payload that
reaches exactly one unit sits underneath it. Battle Shout's card put that payload inside "A roar
every hero answers:", so the group clause's colon-list promised four heroes something one unit
gets. **Nothing in nine batches of sweeping for *hero* and *ally* could have caught that**, because
neither word was wrong; the card had a clause with no word at all.

The fix is the most reassuring kind available: **Hold the Line already worded the identical payload
correctly**, one tree over, as its own sentence — "Refunds 5 Rage." So the correction was to copy
the sibling card rather than to invent a phrasing, and the wording is one the project had already
chosen and lived with. It is also worth noting where the fact *was* recorded correctly:
`check_co` and `check_cy` have both carried "hands the caster +5 Rage" since CO. **Two gates knew.
The card was the only surface that disagreed** — which is the inverse of the usual failure, where
the code is right and every document is stale.

**The other correction is the one that should be uncomfortable.** DL fixed Consecrated Ground's
Faith clause on the card and left four prose copies of the same clause saying *ally* — three in
`master.html`, one in the glossary — for a payload `_gain_faith` refuses outright. This is the
DA/DC/DG shape for the third time: **one surface of a clause gets fixed, the batch feels finished,
and the rest are carried.** The rule the project already has ("sweep the number, not the field")
turns out to need its twin: **when a clause moves, sweep the clause across every surface, not the
card across one.** The instrument that found these was the literal sweep run before and after, and
it found them because it pairs every suite needle against every document — the same instrument
that then caught a claim in this batch's own gate.

**Which is the last thing worth recording, because it happened to this batch and not to a previous
one.** `check_dm` §1 asserts that Bulwark and Consecrated Ground share their walk byte for byte,
and it asserted the count was **two**, because two is how many of them the batch was looking at.
**There are five.** The gate failed on its first run, on its own author's unverified number — the
count-in-a-brief fault landing inside the instrument written to prevent it. The assertion is now
the property the reasoning actually rests on (the walk is *not* unique, so the anchor must be the
clause) and the live count is printed rather than written down. **A number you did not derive is a
number you are quoting**, wherever you happen to be writing it.

**And a seventh family was found and deliberately not swept.** Both *upgraded* cards drop "Refunds
5 Rage" while the code still pays it, and the pool-pick Battle Shout shows the node's numbers
because there is one `description` in the project for three magnitudes. Neither is a clause that
mis-says; both are clauses that under-say. **Adding a clause to a card is authoring, and correcting
a wrong word is repair** — so both are reported and neither is taken. The thread ends here on
purpose: nine batches of "and then we found the next thing" is long enough that the discipline
worth keeping is the one that says where to stop.

---

## BATCH DP — WHEN A RULING MAKES THE DEFECT

DO settled the talent charter and implemented it, and in doing so it broke four cells that were
correct the day before. Mind Flay and Mass Hysteria are the only appliers of Psychosis and Hysteria
in the game; DO moved both into the draft; four Occultist Madness nodes that had been reading a
**tree-internal** dependency — which the charter explicitly permits, because a cross-row condition
bets on a node the player *chooses* rather than a card they are *dealt* — were reading a **drawn**
one by the time the batch ended. Nobody made a mistake. **A ruling can manufacture a defect, and
the batch that makes the ruling is the one that owes the report.** DO reported it and left it
unruled, which is the whole reason this batch had somewhere to start.

**The instrument could not have found this, and that is the more useful half.** DN's pass matched
ability NAMES against node text, and every one of these four cells names no ability whatsoever.
`sm_precision` was the same shape and was found by a person reading. A status has appliers the way
an ability has a source, but the node reads the *status*, so a name-matching sweep looks straight
through it. **The ability rule and the status rule were always one rule; only the instrument made
them look like two.**

**Four cells re-pointed onto one currency is how you flatten a lane, so the brief asked for the
difference and it was worth asking for.** Madness was authored as a theme — enemies turned on each
other — and "stacks of Ruin" four times would be one idea with four price tags. The four read an
application, that application's magnitude, an event, and a depth threshold; and **none of them
reads a detonation**, because three cells in the Ruin lane already do. The constraint that produced
that spread was not aesthetic: every one of those quantities was *already spoken for* somewhere,
and finding the four unclaimed ones is most of the design work.

**Two of the four turned out not to need code at all, and one of those was invisible from the
text.** `oc_delirium`'s card named Psychotic and Hysterical enemies; its read site names no status
and never has — it fires on any enemy strikes-a-fellow, which the code's own comment explains is
madness-driven by construction. **The bet was three words of prose over a correct implementation.**
The repair was to make the text say what the code does, in the words the node one row down already
uses for the same trigger. It was deliberately *not* narrowed to "Bewitched", which would have been
the obvious minimal edit: that would under-state the payload the moment Mind Flay is drafted, and
an absent clause does not mis-say, so no test in the project would ever catch it. **The cheapest
correct edit and the smallest edit were not the same edit.**

**The cost nobody had written down was a rune.** The Rune of the Whispering Dark writes
`spread_ranks` and `spread_ruin` — the two fields Spread of Madness owns — and sells both clauses
on its card. Re-pointing the node onto a fresh field name would have left two of that rune's four
clauses paying nothing, silently, for a 100g purchase. The fix was not to notice it in review; the
fix was to keep both fields and re-point their *meaning*, which cost one line of card text and no
payload edit. **The general property is asserted now** — every stat field any rune writes has a
live read site — because the next batch to re-point a node will not remember this one. That is the
same lesson as "cutting a clause means cutting its payload term", read backwards: **a field is a
contract with everything that writes it, not just with the node that named it.**

**And the boss-immunity exception is where to put a thing, not what to put there.** The obvious
implementation splices a condition into the `if` that refuses the status. Two suites pin that `if`
line as a literal, on purpose, because the boss rule is exactly the kind of promise a later batch
dissolves by widening one condition — so the obvious implementation would have moved the needle out
from under both tests while looking like a clean one-line change. Nested inside the refusal, both
literals survive and the exception reads better besides. **When a test pins a line, the line is
load-bearing prose as well as code.**

---

## Batch DV — why a lost feature is not dead code, and why a list can be a no-op

**The brief made a deletion conditional on its own provenance, and that condition is the whole
value of the section.** `CLASS_POOLS` presents as textbook dead code: 61 authored entries no run
can reach, with the file's own comment saying nothing reads them. The standing rule is that dead
code is deleted rather than zeroed, and applying it here would have been defensible and wrong.
**What separates the two cases is not visible in the structure — it is visible in what happened to
its READER.** Batch AH built an award that drew one card from the spec pool and two from the class
pool; Batch AN §4 re-pointed the award and deleted `roll_ability_offer` outright. So the pools are
not scaffolding that was never wired, they are **the surviving half of a feature that was
deliberately switched off**, and `test_batch_an` asserting the function *absent* is what makes that
checkable rather than remembered.

**The second reason not to delete is one the brief did not anticipate, and it only appears if you
ask what is reachable ONLY through the dead structure.** Of the 61 names, 27 are some spec's opening
kit and 27 sit in a live pool — but **seven are reachable nowhere else in the game**. Rallying
Shout, Mana Shield, Arcane Surge, Reality Fracture, Dawnbreak, Sanctuary and Divine Wrath are all
authored, all resolve, and all have handlers, chips and glossary prose; the dead pool is the only
list in the project that names them. Deleting the container would have deleted the record of the
contents, and nothing would have reported it. **A census of a dead structure should count what dies
with it, not only what it holds.**

**§3 is the other half of the same lesson, one layer down: a membership list is only a door where
the machinery behind it reaches the member's shape.** The brief said `ashes` joins `RECAST_GATED`,
which is the right instinct and the wrong mechanism — that system reasons about status writes, and
`ashes` writes an integer field. Driven live on an armed Mage, `_recast_targets` returns an empty
array and `_recast_refused` returns **false** with the phoenix fully armed. **The change would have
been a string in a table and nothing else**, and its one visible effect would have been `check_co`
listing the card as never exercised — which reads like coverage rather than like a no-op. The
honest place was a bespoke condition in `_ability_usable`, beside the ones Overcharge and
Preparation already use, which is the same door rather than a second path.

**And the exactness of that condition is not pedantry — the negative control shows it changing the
answer.** CO §1's rule is that refusing a cast which would have done something is strictly worse
than the waste being fixed. Written `ashes_return > 0` the refusal is one character shorter and
refuses a genuine 25→40 improvement; written `>= ASHES_RETURN_PERFECT` it does not. The two forms
agree in every state the game can currently produce, because `ASHES_RETURN` has no caller — **so
the difference between them is invisible today and the cheap version rots the day that changes.**

**What the bot knew that the door did not is a source worth mining and a source worth distrusting.**
The autoplay heuristic has refused an armed phoenix since BB, so the bot has been playing better
than the player was permitted to, and `check_co` could never have found it — it saturates the
members of the list, which measures the list rather than the candidates for it. Comparing the two
lists across the whole population turned up two more abilities whose entire payload is a status and
which are not gated (Mark of the Hunt, Intercession) and one narrow case under a talent (Deadfall
under Deadfall Network). **It also turned up four guards that look identical and are not**: the bot
refuses Hold Breath on a standing trance, but the handler also pays 40 Focus, so promoting that
guard into a refusal would have been the strictly-worse bug arriving through the fix for the first
one. **The bot tells you where to look; only the handler tells you what the condition is.**

**§4 is procedure rather than design, and the one thing worth recording is what the verification is
for.** The rule forbids asserting file sizes, and the reason is precise: sizes agreeing is entirely
consistent with a duplicated entry and a dropped one. So the assertion that matters is that the two
halves rejoin **byte-identical to the original**, checked by a second script reading untouched
backups rather than by the splitter checking its own arithmetic. The cut cost nothing beyond that,
and **the reason it cost nothing is CX's work rather than this batch's**: all fourteen
changelog-reading suites already anchor on their own `<h2>` heading and follow the archive path out
of the live file's own header, so a cut that moves eighteen entries re-points none of them.

**§5 is the one that changes what to distrust.** DU taught the corpus walk to apply the kit
overrides, and fifteen gates inherited the fix by doing nothing — but `test_batch_cp` carries its
own hand-rolled walk, so its literal-digit rule still cannot see any of the four abilities DU made
visible, nor the twelve spec-kit abilities that were never in a pool. It pins its population as
exactly `["Shatter"]`; run over the real corpus the answer is eight. **Nothing went red, because a
green equality over a short walk reads exactly like a green equality over the right one.** The rule
against hand-rolled walks exists and is enforced — it just sweeps gates, and matches the accessors
where this walk reads the constants. **An enforcement rule has a scope, and the scope is part of
the rule; the place a defect survives is the place nobody thought to point the instrument.**

---

## Batch DY — THE VAULT IS EMPTIED

**The thing worth recording is not that seven abilities got homes. It is that "kept, ready to
return" was a decision that outlived its own reasoning by eighteen batches, and nothing in the
project was built to notice.** `vault_ability()`'s header promised its entries would *"return as
earnable picks without a line of new mechanics"* — true, and the promise came with an exit,
`CLASS_POOLS`, which Batch AN §4 closed while re-pointing something else. From that day the vault
was a room with no door, and the header still read like a plan. **Three separate batches then spent
measured engineering inside it**: DK widened `sanctuary`'s heal and drove it on a live bear, DL
widened Rallying Shout's Pressure clause and authored a new guard for it, DM read Divine Wrath's
two clauses in a scope audit. Not one of them was wrong, and not one of them could have known.
**A KEEP IS A DECISION, AND A DECISION WITH A REASON ATTACHED TO IT NEEDS THE REASON RE-READ, NOT
JUST THE DECISION HONOURED.** `test_batch_bj` is the sharpest artefact of this: it swept for dead
symbols, deliberately KEPT `CLASS_POOLS`, and wrote the keep's reason into its own failure message
— *"stands ready for the day the class draw reopens"* — beside a second assertion whose message
said the seven were *"reachable only through the dead class draw"*. **The suite recorded both
halves of the problem in adjacent lines and neither line could see the other.**

**§0's ordering is the transferable part and it is smaller than it looks.** Re-home first, delete
second, and the corpus never moves. Backwards, the corpus drops 227 → 220 for the length of one
batch, and roughly fifteen gates print a different population — every one of which would have to be
moved and then moved back, and any real movement hiding among them would be indistinguishable from
the bookkeeping. **The cost of the wrong order is not a failure; it is that a batch full of
expected movement cannot see an unexpected one.**

**§3's real cost was the readers, and the shape of the miss is worth more than the count.** Nothing
in a run read `CLASS_POOLS` and `pool_ability()` never consulted it, so the deletion looked cheap.
Eighteen suites and gates read it — and a grep for the CONSTANT found only some of them, because
`class_pool()`, its accessor, had callers whose lines never mention the constant at all. **The
symbol you delete and the symbol people call are not the same symbol.** The same shape turned up
one layer further out: DX's sweep for equalities against the draft matched conditions naming a pool
accessor, and missed `test_batch_bq`'s `live.size() == 6`, where `live` was assigned from
`class_draft_pool()` two lines above. It was the exact site the next batch to author a class-wide
card would trip, and this was that batch.

**§2 is where the fix and the finding point in opposite directions, which is the useful part.**
Holy's boss pool held one card against three awards, and two vault heals closed it for free. But
re-measuring every spec afterwards says the Devout is worse off than Holy ever was: two cards
against three awards, **and both of them draftable**, so all three of his awards can pay nothing.
Holy's was the visible case because it was structurally short; his is invisible because it depends
on what the player drafted. **A fix that closes the loudest instance of a problem is the moment the
problem is most likely to be recorded as closed.** So the re-measurement was the deliverable, not
the fix, and `check_dv` §2 derives all twelve every run.

**§5 turned up a disagreement rather than a number.** The draft audit's §2 counts decisions at one
primary axis per card; Batch DR reported its own repair to the Swordmaster as "four → eight
decisions" by counting one card's secondary clause as well. Neither is wrong. **Both were written
into the same page, and the page has been quoted from since.** The refresh keeps DQ's method and
names the disagreement at the site, because a per-card table exists precisely so a later pass can
disagree with a row rather than with a conclusion — and it cannot do that if two counting rules are
in the document without labels.

---

## Batch DZ — why the fallback comes back as options, why §2 names no culprit, and why the prune

**§1 is priced and not built, and the reason is that the four options are not four
implementations of one idea — they are four different answers to "what is a zone boss for".**
A card from the hero's own draft pool is the closest thing to what the screen promises, and it is
also the option that dissolves the distinction between a boss and an elite; a rune changes what the
reward *is*, which is either the point or the objection; gold is the only one that leaves the
fourteen empty awards empty. **Nothing in the code decides between those, so nothing was built.**

**What did change is the argument, and it changed because a previous batch fixed something.**
DV priced these same four when the Holy Cleric's boss pool was one card, and its sharpest point was
that the card-shaped options were worth least to exactly the hero who needed them most — she carries
four protected cores and has the fewest earnable slots in the game. **DY closed her half, and the
worst case moved to the Devout, who has the normal four slots.** So the objection survives only
against Holy's single remaining award. **A ruling's supporting argument can expire without the
ruling being revisited**, and this is the second time that shape has shown up in three batches.

**§2 was asked which of two cards is mispriced and the honest answer is neither, because only one
of them has a price.** Divine Wrath's initiative is written as `Ability.BUFF_DELAY_CAP` and it is a
member of the table that clamps to it, so the number is a consequence of membership rather than a
decision anybody made. **A comparison between a clamped number and an authored one is not a
comparison.** What the measurement did settle is that both memberships are *correct* — Zeal moves a
cooldown at cast and Arcane Surge moves Resonance, and the table's own header names exactly those
two exclusions for other cards — so the thing worth reporting is structural: **the delay cap is the
only instrument in this project that prices an initiative, and it only binds the cards it does not
need to.** Every card excluded for carrying a second payload is priced by hand against nothing.

**That is why the family table is the deliverable rather than a verdict.** Read across the eleven
cards `ability.gd` itself names as second-payload exclusions, Mana tracks initiative — and the one
card that breaks the pattern is Arcane Surge, not either of the two the brief was about. **A
population is what makes a single card's price legible**, and neither of the two open pricing
questions could be answered without one.

**§3 was owed for eleven batches and the reason it kept being declined is worth recording: it is
not a risky edit, it is an edit whose risk is invisible.** Roughly thirty-five suites assert against
`CLAUDE.md`, and a broken assertion there does not look like a broken assertion — it looks like a
suite going red for a reason nobody caused. **So the prune was built around its instruments rather
than around the cutting**: a needle verifier green at HEAD before a line moved, a literal sweep, and
a subset battery run *before* the certification run. **The last one is what earned its keep** — it
found the assertion the first two were structurally unable to see, and it cost minutes.

**The gather found two things the brief did not ask for and they are the more interesting half.**
The file stated six of its own rules twice, in two sections that had drifted into being copies of
each other — in the file whose oldest recorded defect is a second copy of a number. And it carried
eight live counts that had gone stale against its own rule that live counts belong in `state.md`.
**Both were removed rather than corrected**, because correcting a second copy is how you get a third.

## Batch EA — why the fallback pays a card, why six pins tested the wrong thing, and why §3 is a measurement

**DZ priced four fallbacks and authored none; EA takes the one it recommended, and the reason it is
the right one is not that it is the strongest reward — it is that it is the only one that cannot
reintroduce the hole.** A rune is cheaper to build and costs no ability slot, but
`roll_rune_candidates` returns `[]` in a runes-off run, so the option that avoids the problem in the
common case brings it back in a configuration the project already supports. Gold is worse in a
quieter way: it does not move the depth table at all, because all fourteen awards are still lost
*as ability awards* — the reward changes and the defect does not. **A spec-draft card is the only
candidate whose pool can be shown, by arithmetic rather than by hope, never to empty.**

**The thing that made this a one-line change rather than a feature is that both channels already
write the same list.** `bm_abilities` is what a drafted card and a boss pick both land in, which is
precisely the mechanism that empties these pools — and it is also why the fallback needed no new
storage, no new screen and no new save field. The award site already banks a triple; the map's
owed-pick overlay already resolves one; `_pick_ability` is pool-agnostic and takes a name. **The
whole ruling cost a second roll and a comment explaining which pool it reads.**

**The half worth stating plainly is that the defect was never the reward, it was the silence.**
`award_ability_pick` returning false was correct behaviour for the question it was asked. What was
wrong was one layer up: `_award_ability_picks` skipped that hero and the victory card said nothing,
so a boss died and a player who had drafted well was told less than a player who had not. That is
why EA's control drives a real zone boss and reads the announcement off the end card rather than
asserting that `battle.gd` contains a line — **an announcement is a claim about what a player sees,
and only a run can make it.** The second arm exists for the same reason: a control that only fires
in the passing direction cannot tell an announcement apart from a constant.

**§2 looks like tidying and is not.** Six checks read `CLAUDE.md.contains("BATCH XX")` and all six
passed, which is the only reason they had survived CW's split, DZ's prune and every battery in
between. They passed off *standing rules that name the batch in passing* — the difficulty ladder's
attribution line, the governor table's rewrite marker, the content-batch convention. **A check whose
message describes a structure that no longer exists, and which passes off a sentence about something
else, is a check that has stopped asking its question while continuing to report an answer.** That
is worse than a red, because a red gets investigated.

**And the fourth pin is the argument for sweeping mechanically even when the reading feels
complete.** DZ read the tree carefully, found three, and wrote down that a fourth existed and would
not be found by reading. It sat one line below the third, in the same suite, in the same block. What
found it was matching *the variable holding the document* rather than the filename or the literal —
and scoping that per function, because one suite binds the name `master` three times and two of
those are stripped copies. **A file-scoped version of the same sweep reports a violation that is not
there, which is how an instrument gets switched off.**

**§3 is deliberately a measurement, and the discipline that makes it one is the counter-argument
being recorded beside the number.** Thirteen of seventeen comparable pairs favour the protected
core, on two axes, with the delay cap controlled out — that is a real and consistent signal, and it
generalises DZ's single-card finding to the whole layer. **But a protected core arrives free with
the spec and a draft card costs a pick**, so "cheaper to cast" is exactly what you would author on
purpose if you thought of the core as the baseline the spec is built around. Nothing in the code
distinguishes those two readings, and choosing between them is a balance decision across twelve
specs. **A gate that asserted the numbers would be encoding a ruling nobody made**, so what EA's
gate pins is the *direction* — enough that the day somebody re-prices a core, the report is
announced stale instead of quietly describing a game that moved.

## Batch EB — why a consistent measurement is a ruling and not a bug, and why a sweep's noise is the finding

**The 13-of-17 was never the thing to assert.** EA measured seventeen comparable pairs and found
thirteen favouring the protected core, on two axes, with the delay cap controlled out. That is a
real signal and it is consistent across twelve specs — and consistency is exactly what makes it
*look* like a systematic mispricing. It is not. A protected core arrives free with the spec; a
draft card costs a pick out of a capped set of slots. **A draft card paying that pick in initiative
and in resource is the correct relationship**, and a measurement that finds it is the design
working.

**What made this worth a ruling rather than a shrug is that nothing in the code distinguishes the
two readings.** Both fit the same numbers. So the ruling is recorded with its reasoning *and* with
the counter-reading, because the next reader to run the same measurement will find the same
thirteen and reach for a retune — and they should know they are overturning a decision rather than
fixing a defect.

**And then the property to assert is the mirror image of the finding, not the finding.** A gate
pinning "thirteen of seventeen favour the core" pins the intended state, which moves whenever a
pool grows. What cannot be allowed to happen silently is the INVERSION: a draft card that is
cheaper to cast *and* comes back sooner than a comparable core — a card that pays no pick and gives
none back.

**The brief's version of that property was not assertable, and finding out why was worth the
detour.** Written without the equal-initiative control it reads *cheaper and faster*, and 21 of 96
same-spec same-role pairs already satisfy it: Kindled Mind at 15 Mana and initiative 1.5 against
Death Ray at 55 and 5.0. That is a cantrip beside a nuke, and a gate asserting it is RED on the day
it is written — which is the fastest way to get an instrument switched off. **At equal initiative
"faster" is impossible by construction**, so the tempo axis that survives the control is cooldown,
and that is the axis the gate asserts. Exactly one crossover exists, it is Divine Plea against
Renewal, and it is NAMED rather than folded into a count — so a second one reds the gate, and the
named one disappearing reds it too.

---

**§2's real lesson is not that four comments went stale. It is that the assertions proving a symbol
is dead are what hide it from a sweep.** `check_dv` asserts `not rs.contains("func
roll_ability_offer")`. `test_batch_an` §1 holds the bare literal `"roll_ability_offer"` in its list
of deleted functions. Both are correct and both are load-bearing — and together they put the dead
name into the tree's text twice, so a resolution sweep built on grep reports it as resolving. The
first version of this sweep did exactly that, and it was the brief's own named instance it missed.

**The universe has to be a symbol table of declarations, matched by equality — and the declarations
have to be read with the string literals masked.** An unmasked `func\s+(\w+)` scan reads *inside*
`"func roll_ability_offer"` and declares the dead name back into existence out of the assertion
that pins it absent. That is the needle extractor's bracket-depth bug wearing a different hat, in a
different instrument, found the same week: **an extractor that reads inside string literals
measures the wrong population, and it always errs toward the safe-looking answer.**

**The noise is the finding, not an annoyance to be filtered away.** The sweep raised 118 unresolved
names. Sixteen were defects. **Seventy-one were correct records of a deletion** — `CLASS_POOLS IS
DELETED`, `_overburn_drain is deleted` — and repairing one would erase the project's memory of why
a symbol is gone. Thirty-one were noise of a kind no rule can remove: suffix conventions
(`the _step house form`), names composed at runtime (`cy_meter_bloodrage`), live cards written in
id casing (`sever` for Sever), engine identifiers, and suite shorthand.

**That ratio is the whole answer to "should this be an instrument".** It can be built — it was
built, and it ran. But 118 rows to find 16 defects is 5.5 false alarms per real one, and a check
that cries wolf gets suppressed rather than investigated. **A rule that a batch applies when it
deletes something is cheaper and lands at the moment the information exists**, which is why §2
ships a rule and no gate.

---

**The one §2 finding that was not prose is the one that became a gate.** `test_batch_bp` §7's
comment explained its three hand-written fillers were chosen because they "are in no DRAFT pool at
all". Rallying Shout is in the Warden's. The repair is still correct, for a narrower reason the
comment never gave: §7 is a Swordmaster flow, and `draft_pool_left` offers his own spec pool and
the Warrior class pool and nothing else.

**A comment stating a stronger invariant than the code has is worse than one stating none**,
because the next batch relies on the strong version. And this particular invariant is exactly the
kind that breaks without anybody touching the file that depends on it — the pools grow, and a name
that no draw could reach becomes a name a draw can. That is how DR's one-in-eight flake arrived in
the first place. **So it is asserted rather than described**, through `draft_pool_left` itself
rather than through the two pool accessors, which also keeps the gate clear of `check_da` §3's
fingerprint.

---

## Batch EF — why the guide was split before the ceiling was reached, and why the census had to be committed

**A number with no reproducible source was never a measurement.** DJ §3's rule says a number quoted
from one document into another stops being one. EC's census script was never committed, so the
33.3% that EC, ED and EE all quoted was already one step past that: nobody outside the batch that
ran it could re-derive it at all. Committing the script is not tidiness — it is the difference
between a figure and a rumour.

**And the first thing the committed script did was disagree with the record.** It reads 22 blocks
asserted where ED reported 24, on both trees, at every quotation length swept. The 5,415-character
gap between the two is matched by exactly one pair of blocks in the whole file, and no pin in the
manifest reaches either. **Which instrument is right cannot be settled, because ED's is not in the
repo** — so the disagreement is reported beside the figure rather than resolved by picking the
number that was published first. A census whose definitions live in the head of whoever ran it is
the same defect as one with no script, which is why every definition this one uses is written into
it: the sync set, the segmentation, what ASSERTED means, what QUOTED means, and why `docs/state.md`
is out of the corpus.

---

**The split was taken with fifty-two kilobytes of headroom, and the timing is the decision.** EE
ruled that the answer at the ceiling is a SPLIT and never a prune, and measured the seam. Waiting
until 290 KiB would have meant taking the cut under pressure, on whatever the file looked like
then. **A seam is cleaner measured than reached.** The prune was the wrong instrument for the same
family of reason: it caps the rules rather than the read, and it fires on whoever happens to be
writing when the number is hit.

**The seam that works is what a rule BINDS, not what it is about.** "About the instruments" is a
topic and topics blur — the save-version rule is about the save format and binds a suite; the
comment-staleness rule is about `battle.gd` and binds a sweep. What a rule binds is answerable one
block at a time: does this govern how a batch verifies itself, or what the game may contain? **Nine
blocks did both, and every one of them stayed.** The tiebreak runs one way only, because a batch
that reads only the guide must not be able to miss a rule about the game — and a batch that reads
only the guide is the situation the split has to be safe under.

**The one thing that must not be duplicated is the rules themselves.** CW's split left a `CLAUDE.md`
that contradicted itself 1900 lines apart and DL found it still live four batches later. So the
guide carries an INDEX of headings and no summary of any moved rule: a summary is a second copy,
and a second copy is the thing that rots. The two dangling pointers the cut created — a rule
pointing at "the standing rule above" and one at "the DEBUG SURFACES table below" — were repaired to
name the file instead, and both are listed in the report rather than left to be found.

**The cheapest test of a seam is the pins, and it was run before anything moved.** All 70
assertions pinning a literal into `CLAUDE.md` were mapped to their block first. Sixty-six sit in
blocks that stayed; four moved and were re-pointed in the same batch with their needles unchanged.
**A suite breaking on a moved block would have been the seam telling you where that block belongs**,
and none of the four was that: all four pin rules about instruments, written by instruments.

## Batch EO — why the measurement had to come first, and why forgiveness on health is not forgiveness

**The brief ruled that the starter rung should keep the full game and soften only its blows, and
it made that ruling conditional on a measurement it insisted come first: does rung 1 strip enemy
ABILITIES, or only scale NUMBERS?** The two branches led to completely different batches — the
first a content restoration, the second a tuning pass — and the brief was explicit that the second
must not be assumed. The designer's complaint, *too weak to punish carelessness*, is consistent
with both.

**It only scales numbers, and finding that out is what made the batch small enough to be right.**
Config-diffed at rung 1 against rung 3, 20 of the 21 enemy kinds are identical; 48 of the 50
authored enemy abilities carry no rung tag at all, and `Enemies.config` defaults an untagged
ability to rung 1, so the starter rung is the BASELINE kit rather than a stripped one. The two
tagged abilities are both on the end boss and are an authored escalation ADDED above rung 1 —
the ladder doing exactly what a ladder is for. Encounter counts, elite and boss composition, gold
and the relic ladder read no rung at all. A batch that had assumed the first branch would have
spent itself restoring abilities that were never removed.

**But the same measurement found the thing that actually made the rung boring, and it was not in
the list the brief expected.** The rung's multiplier applied to enemy `max_hp` and `attack`
together. **Halving the health pool is not forgiveness — it is the removal of the fight's
LENGTH, and length is the only thing that lets an enemy ask a question at all.** Enemy
`stability` is a flat 100 at every rung and ability `pressure` is flat too, so the Break gate
needs the SAME number of hero turns at rung 1 as at rung 3 — and the enemy was dying before the
heroes got there. The same half took the 2.5–4.0 delay telegraphs, the statuses worth cleansing
and the turn of pressure an item is for. **Every one of the four questions the brief listed —
read the intent, cleanse the debuff, open the Break gate, spend the item — was authored, present,
and unreachable.**

**The general lesson is worth more than the fix: a difficulty knob that scales the enemy's HEALTH
is not scaling difficulty, it is scaling how much of the game the player meets.** Damage scales
what a mistake costs. Health scales whether there is time to make one. They read as the same
lever on a spreadsheet and they are opposite in play, and the reason this one survived so long is
that the completion sweep it was tuned against could not tell them apart — a 97% clear looks the
same whether the fights are easy or merely short. **The instrument that CAN tell them apart is
rounds-to-resolution**, which is measured over a thousand-odd fights rather than thirty runs, and
which moved 5.7 → 9.1 where completion moved 92% → 73%. **When a lever is suspected of changing
how much game the player meets rather than how hard it is, the fight-length number is the
measurement and the win-rate is the confounded one.**

**Why the change is confined to rung 1 by construction rather than by care.** The health path
wraps the rung in `maxf(difficulty_mult(), 1.0)`, so rung 2's ×1.00 and rung 3's ×1.30 come back
untouched — proved bit-identical on 6 of 6 products rather than argued, and the attack path
bit-identical on 9 of 9. A brief that says *do not touch rungs 2 and 3* deserves an implementation
where touching them is impossible, not one where it merely did not happen.

**And why §3's retirement keeps twelve runes it will never offer.** The Melted Armor contract —
kept, and SAID to be kept — is usually justified as honesty toward a later reader. This batch
found a second, harder reason: `test_rune_battle` drives every authored spec rune through a live
battle, and it walked the OFFER pool. **The negative control corrected the first version of this
paragraph, and the correction is the better lesson.** Retiring twelve runes does not make that
suite go quietly under-covered — it makes it read **17 failures**, because the clause assertions
name specific runes and specific values, and one of the twelve is the rune whose Break tick the
previous batch had authored a field for eight hours earlier. **The silence is one repair away,
not zero.** There are exactly two ways to get the file green again: walk the authored set, or
delete the twelve runes' clause assertions — and the second is the tempting one, because it is
the smaller diff and it is the same shape as a repair this very batch made one file over. **A
coverage loss almost never arrives as silence; it arrives as a red that is cheaper to delete than
to understand**, and the suite that tests whether a clause PAYS has to walk the authored set, not
the offered one. Whether a rune is offered is a different question and it is
asserted in both directions somewhere else.

---

## BATCH ER — why a conversion is not free, and why the shape had to be measured before it is built

**Why the ruling's own argument needed testing rather than accepting.** The case for converting
rather than flattening is that the loss column is zero, and Focus is the proof. But Focus's zero
rests on two properties that were never stated as conditions: its first half **saturates**, so the
points that convert were already buying nothing; and its **rate is untouchable**, because
`FOCUS_STEP` is a constant no node modifies and Deep Focus moves the split POINT instead. Loyalty
has neither. Its first half keeps paying at full rate for ever, and every rate in it — the boon
step, the strike step — has a node and a rune on it. **A shape borrowed without its preconditions
is a shape borrowed without its guarantee**, and the whole of §1 is the arithmetic of that
difference: converting at nominal costs the companion strike step about a fifth, measured at the
site the step is read.

**Why the loss was measured at the read site rather than over the peak.** The peak is what the
report has always printed, and it is the wrong weight for a payout that is applied at every blow:
pricing every blow at the fight's deepest moment reads 17.9% where the blows themselves read
20.4% and the meter's own time-average reads 6.0%. Three weightings, three answers, one mechanism.
**The instrument that settles it is the one hooked into the function that does the multiplying**,
because that is the only sample whose population is the thing being paid. It also caught EQ's
table pricing the strike step at the base 0.05 while every arm it measured was wearing Wild
Communion at 0.12 — an honest, stated assumption that happens not to describe the arm.

**Why the currency is left unchosen, and why that is not a hedge.** Two of the four candidates run
straight into decisions already written into this code. Paying the converted half in Break meets
`UNLEASH_BREAK`'s own header, which refuses a per-stack Break term on this meter by name and cites
three other cards that refused the same thing from their own side. Paying it in companion
durability pays into **the meter's only governor**: the companion's death is what bounds Loyalty,
and buying survival with depth is positive feedback on the one thing holding the meter down. Both
are buildable and both are the designer's to take — but a batch that picked one would be
overturning a standing decision inside an implementation, which is the shape of change this
project has spent twenty batches learning to refuse.

**And why the Deep Bond waits on the currency rather than on the curve.** A rune that moves the
split point is the exact item the game retired at EO §3 — the Rune of the Deep Sight, whose
retirement note names the loss as *the one item that changes WHEN his patience converts rather than
how much it pays*. The shape is proven and the slot is empty. What cannot be decided yet is the
**direction**: moving the point down is a buff only if the converted half is worth more than the
half it takes from, and that is precisely §1's open question. **A depth rune authored against an
unchosen currency would be authored twice, and this is the arithmetic that shows it rather than the
assertion that claims it.**

---

## Batch EV — a converted stack never pays nothing

**Why a fallback rather than a raised clamp.** EU's finding had two possible repairs and only one
of them is an implementation. Raising `BOND_MITIGATION_MAX` is the shorter fix and it is the
designer's, not a builder's: the clamp's existence is forced (an uncapped bear mitigation crosses
zero and starts *healing* the hunter off enemy attacks) but its value is not — anything under 1.0
satisfies the guard, and 0.75 is a choice nobody has revisited. **A batch that raised it would be
taking a balance decision inside a bug fix.** The fallback takes no such decision: it changes
nothing about what the boon pays, at any depth, which is the property that made it shippable
without a ruling. The measurement is that plain — over 228 companion blows at rows=9 the boon was
genuinely lower on 183 of them and the two terms it feeds differed on none.

**Why it is per stack, and why that mattered more than it looked.** The tempting shape is a hero
test — *is this hunter's bear boon saturated?* — and it would be right most of the time. But the
clamp fills partway up a meter, so at the untalented boon step Loyalty 21 is a hunter with twelve
stacks still buying cover and one stack buying nothing, in the same battle, on the same blow. A
hero test has no way to express that. **The window in which a converted stack is worth anything is
one stack wide at the deep step**, so the difference between correct, one-stack-greedy and
one-stack-shy is invisible in the source and decisive in play — which is why the gate pins Loyalty
9 by name rather than asserting a range.

**Why the later-binding clamp governs.** Savage Presence spends the bear's boon twice, on a draw
and on cover, and they fill at different depths — the draw at a boon of 6.67, the cover at 7.50.
Between them sits a band where a converted stack is worthless to one and still worth something to
the other. Taking the *first* clamp to fill would have been the cheaper reading and it would have
paid the strike step with a stack the cover was still spending. **A stack comes back only when it
is worthless to everything.**

**What the batch found and deliberately left alone, which is the larger number.** The bear's boon
is the one with clamps and it is *not* the one that is most wasted. Aguila's party crit is spent as
a bare probability with no ceiling written anywhere, and at rows 1–9 **58.7% of the rolls where its
boon is live are already at or past a certainty** — mean total crit 1.93, against a maximum useful
1.0. **60.3% of every point of crit the eagle delivers at that depth lands above the ceiling**, and
the conversion pours stacks into it. It is not a
clamp, though, and that distinction is load-bearing rather than pedantic: the eagle's ceiling is
**shared with every other crit source**, so whether a given stack is wasted depends on who is
attacking, with what, and whether the target is Broken. A saturation test for the bear can be
answered from the hunter alone; one for the eagle cannot. **That is a design question with a real
cost attached, and it is now priced rather than guessed at.** Canis, for contrast, genuinely never
saturates — its term reached ×30.16 at rows 1–9 and was still climbing.

## Batch EZ — why a condition needs a partition, and why a ruling shipped as a list

**The two conditions the designer wrote are fractions, and the reason is the ladder rather than
elegance.** A hero drafts four earned slots at zone 1 and seven by the end — `ABILITY_SLOTS_BY_BOSS`
runs 7→10 against a three-slot core — so a fixed count means two different commitments at those two
moments. "Hold three DEBUFF cards" is three quarters of an opening loadout and under half of a
finished one; it is one rule that quietly gets easier as the run goes on. A fraction is the same
commitment throughout, and — this is the half that makes it a design rather than a tidy-up — **it
can be tipped by benching one card**. That is what makes the loadout lever reach the rune layer at
all. EG split the pool from the loadout two dozen batches ago and made only the earned half
swappable; nothing had yet had a reason to read that split, and this is the reason.

**The counted set is where a static check goes blind, so it is the thing worth writing down.** Three
sets are candidates and all three produce a sensible number: the hero's POOL (everything drafted,
nothing ever leaves), his BAR (the protected core plus what he carries) and the DRAFTED HALF he is
carrying. The pool answers "what has he collected", which turns a threshold on once, late, and never
off — a flat increment with a delay wearing a decision's clothes. The bar answers "what does he
fight with", which sounds right and is worse: **the Occultist's protected core alone carries the
DEBUFF threshold**, so Deepening Hex would be on from the first fight and no bench could turn it off.
ES §4 printed that table every battery run for exactly this moment and it is the first time anything
has been authored against it. Only the third set is both the thing the player chose and the thing he
can change, and it is the set the two swap doors already write.

**Why the count is primary-only when the census counts both tags, and why neither is the other's
repair.** `Classes.tag_count` counts both tags on a card, deliberately: a card that Breaks and
DEBUFFs is a member of both populations, and a screen showing a player his loadout must say so — 61
of the corpus's second tags would otherwise be decorative. **A condition needs something a census
does not: a partition.** Under the both-tags count the per-tag numbers sum past the card count, so a
tag could exceed a third while every tag did, and "at least half carry the tag" could be met by two
different tags at once on the same three cards. The two conditions are written as fractions of one
denominator, and they can only be read against a denominator the parts add up to. So the primary-only
counterparts sit beside the originals rather than replacing them, and the gate proves they are
different numbers on a card where they disagree rather than asserting it.

**And the vacuous reading was found, implemented literally, and reported rather than patched —
and Batch FA is the designer closing it.** An empty drafted list met both conditions: nothing
carries the tag, so nothing fails to be half of it; no tag exists, so none exceeds a third. It was
0 ≥ 0 and 0 ≤ 0, the literal reading of both rules, **and it was reachable** — a player can bench
everything and switch on a THRESHOLD rune and a BREADTH rune at the same time, which is the one
state the two shapes were designed never to share. A batch does not alter an authored condition, so
EZ shipped it as written and named it; **FA is the ruling, and both conditions now require at least
one drafted card.**

**Three things about that closure are worth keeping, and none of them is the clause itself.**

*The reachability was wider than the report claimed, and the second route is the ordinary one.* EZ
named benching as the way in. But `equipped_ability_names` is the EARNED subset, and its own comment
says so: *"a hero who has drafted nothing carries a full bar through it that reads EMPTY."* **A hero
who has simply not drafted yet reads the same empty list as a hero who benched his whole bar.** The
degenerate state was not an exotic thing a player had to construct; for a THRESHOLD rune it was the
opening state of every run.

*The guard's PLACE was the decision, not the guard.* One clause in `loadout_condition_met` would
have been cheaper than two in the predicates, and wrong. The hero sheet and the loadout panel call
`threshold_met` and `breadth_met_fraction` directly for the tick they draw beside the
`RUNE CONDITIONS` line — so a guard at the door alone would have refused the rune while both screens
went on showing a ✓ on an empty bar. **A guard a display surface cannot see is half a guard**, and
the file's own ONE BUILDER rule (one function builds the printed line, so two screens cannot render
one fact two ways) had already argued the point one layer down.

*And the assertion that made this cheap was the one written in the direction it was then true.*
`check_ez` §1 asserted the vacuity deliberately, *"so the day it is changed the gate says so."* Run
unmodified against FA's code, that gate goes three red — and **the third red is the one nobody
predicted**: §4's *condition MET* arm was an empty drafted list for all twenty-one payloads, and it
worked only because an empty list met both shapes vacuously. Eight gated runes stop landing. Nothing
in the diff points at it and nothing in §4 mentions emptiness. **A gate asserting today's behaviour
is not a tautology; it is the instrument the batch that changes that behaviour reads first.**

**The Shared Hide is the batch's real divergence and the interesting part is why it was not
avoidable.** The ruling was explicit and its reasoning was good: the companion inherits *everything*,
not a share and not a named list, because a named list is the stale-list trap this project has now
hit six times — it goes wrong the day a thirteenth term is added and nothing announces it. What
shipped is a named list. The obstacle is not judgement, it is shape: **the hero multiplier block is
about eighty-four terms written inline inside the strike loop**, interleaved with reads of the
Ability, the target, the grade and local state built forty lines earlier. There is no function to
call and no expression to reuse, and extracting one is a refactor of the largest function in the
project — which this batch's own charter forbids twice over.

**What made the list defensible is that a different population is available and it is one a function
can be complete over.** DK measured Empower attaching to a beast perfectly — chip, tooltip and all —
and paying exactly 1.0000. That is not a story about the hero's terms failing to reach the companion;
it is a story about **terms the companion is already wearing and has never read**. That set is
finite, it is visible, and a rune can turn all of it on. Eleven terms off the beast, plus the
hunter's two that are by construction about a bond which already broke. And the thing the rune
cannot do is stated rather than implied: DU §2 enumerated the block and found 76 of its 78 absent
terms unreachable *by shape* — 26 ability-keyed against a function that takes a float, 10 gated on a
`passive_id` a companion never has, 20 talent ranks a companion is never allocated. A term the beast
cannot be given is not turned on by any rune, and a rune that claimed otherwise would be the exact
failure DK's 1.0000 is a record of.

**Two of the twenty-one were written against premises the code does not support, and both were
built rather than refused.** Hex of Ruin already strikes three enemies — `choose_three`, since the
Old Gods rework — so "strikes two instead of one" is a nerf as transcribed; and Wrath of the Old
Gods already marks two Ruin on every debuff the Occultist applies, so "also marks 1 Ruin" reads as
+1 rather than as turning something on. The useful discipline here is narrow: **implement the
direction the words point, never the magnitude they imply**, and report the gap. Split Tongue
widens (the line, not two of three) and the reduction it names is applied to the Ruin, where 1 is
the only integer below 2 that is not nothing. Neither magnitude was chosen by the batch, and both
premises are on the record where the designer will meet them.

**Batch FA prices the widening EZ flagged and the same discipline applies to the ruling itself.**
The designer ruled Split Tongue's damage 20% → 12% of Attack on the rune's version, and the stated
reason for 12% rather than 10% was that halving *"risks making it a downgrade against the
four-enemy warbands a player meets most."* **Measured, 12% is already that downgrade.** Damage per
cast, twenty casts an arm on isolated boards: ×0.61 at three enemies, ×0.79 at four, ×1.02 at five,
×1.18 at six. The break-even is arithmetic — N × 12 = 3 × 20 at N = 5 — and it sits above the board
the ruling was reasoning about. **The ruling was built as ruled and the number was put beside it**,
because a magnitude is the designer's and a measurement is the batch's; what a batch owes is the
number, not a second opinion wearing one.

**And the board the nerf was priced for is not the board the game fields.** The premise was that
`compose` floors elite and mini-boss rosters at six or more. It floors the *budget* at 6, which is a
different quantity: a budget of 6 buys three power-2 enemies, and over 200 compositions a tier it
buys exactly that — **three enemies at every draw at tiers 1 and 4**, 3.12 at tier 8, a mean of 4.87
only at tier 16. The board caps at six slots regardless. **So the large board the rune was nerfed
for is mostly the small board where the nerf costs the most**, and ×1.18 is the best it can ever do.
That is a design question and it is left as one.

**Batch FB reverts that nerf, and the interesting half is that the ruling followed the measurement
rather than the argument.** FA built 12% as ruled and reported that the reason given for it did not
survive contact with the code — the board it was priced against is three enemies, not six, and at
three a 12% field is a 39% loss for nothing. The designer read the measurement and removed the
clause. **A batch that had patched the number instead of reporting it would have left the ruling
standing on a premise nobody could see.**

**The clause is REMOVED rather than set back to 20, and the difference is the whole discipline.**
`{"aoe": true, "damage": 20}` behaves identically today and is a second copy of a magnitude the card
already authors: the day Hex of Ruin is re-tuned, the rune quietly keeps the old number and nothing
announces it. This project has now found that shape in a comment, a header, a document and a
manifest, and the rune layer already ships the correct form one file over — **Pandemonium's payload
is `{"aoe": true}` with an `add` for its Break and says nothing about damage at all.** The rune
widens the target set; the card owns its own magnitude.

**And the measurement the revert owes says the rune is not strictly better — it is strictly WORSE on
the board the game fields most.** With the damage clause gone, damage and Break both scale purely
with the target count: ×1.00 / ×1.33 / ×1.67 / ×2.00 across three to six enemies, the two columns
now identical because they are the same ratio. **At three enemies `aoe` and `choose_three` strike
the same three bodies for the same damage and the same Break** — the rune changes nothing except
halving the Ruin, 6 stacks a cast to 3, and over twenty casts that is six primings instead of
twelve. **Three enemies is every elite and mini-boss draw at tiers 1 and 4**, which is FA's own
roster measurement. The rune breaks even on Ruin only at six, the board cap, where it is finally
strictly better.

**There is a second strictly-worse case and it is a talent, not a board size.** Pandemonium — the
Occultist's own row-9 Madness capstone — already sets `aoe` on Hex of Ruin. A hero holding it has
the whole line cursed before the rune is bought, so Split Tongue's only surviving clause is the Ruin
halving: measured at ×1.00 damage and ×1.00 Break against ×0.50 Ruin **at every board size from
three to six**. That is not a defect a batch corrects — the rune is built exactly as ruled — but a
100g purchase that is a pure downgrade for anyone down that lane is a design question, and it is
the same shape the batch was called to fix one layer up.

**Long Draw's cost lives in a table that was deliberately not extended, which is worth naming
because it looks like an omission.** `SS_SEQ_OPEN` is four entries solved so a one-, two-, three- or
four-press sequence lands with the same probability — CS §4's demand that a deeper sequence must not
be likelier to break. The rune adds a fifth press; the table stays at four. The fifth press opens at
the four-press widening and takes another taper step, so the sequence genuinely is harder to hold
together, and that *is* the "but the windows are narrower" half of the card. A later batch reading
four entries against five presses as a bug and adding a fifth would delete the rune's entire cost
and turn it into a pure upside — with nothing else in the tree noticing. The brief's own phrasing is
the trap: "each press is 15% narrower than the one before it" is `SS_SEQ_TAPER` = 0.85 and has been
shipped since CS, so read literally it describes the status quo and buys nothing.

**Batch FC retires Split Tongue rather than repricing it a third time, and the note worth keeping is
about repricing, not about the rune.** Two batches moved that number — FA down to 12%, FB back to
the card's own 20% — and both were built exactly as ruled and both were measured. Neither number was
the problem. **The card was authored against a base that did not exist**: the brief that transcribed
it said Hex of Ruin *"strikes two enemies instead of one"* when `choose_three` had already made it
three, so `aoe` at a three-enemy board widens onto the same three bodies and the halved mark is the
only clause left standing. **A magnitude is the only lever a reprice has, and no magnitude reaches a
false premise.** The retirement string carries the whole history — both numbers and the premise —
precisely so a later reader does not conclude that the pricing was the fault.

**The replacement was chosen so that it has no target-count premise to be wrong about.** The Rune of
the Shared Ruin moves half a detonating mark onto the enemy carrying the most Ruin; there is no board
size at which that does nothing, and there is no talent that already does it — `_detonate_ruin` reads
the Occultist's Attack, Grim Focus and Unraveling, and no rune writes either of those. **All four of
the Occultist's other runes move how much or how often; none of them changes what a detonation
DOES**, which is why this was the axis available.

**And it was perpetual motion before it was bounded, which is the transferable half.** The jump goes
through `_gain_ruin`, so it arms the receiver — that is the cascade the rune exists for. But the
jump MOVES stacks rather than granting them, so the pile is conserved, and a conserved pile crosses
its threshold forever: **two enemies seeded once and then never marked again produced 80 detonations
over 40 rounds**, against 2 without the rune. Every existing guard in this area would have read
clean — there is no recursion to break by identity, the target is deterministic rather than random,
and nothing re-enters, because a primed mark waits for its bearer's own turn. **The loop is across
turns and it comes from conservation.** The bound is a rule and not an amount: a mark the Occultist
primed himself jumps, a mark a jump primed detonates in full and stops. 80 → 3, and over 60 marks
the rune still turns 6 detonations into 16.

**FB's Wide Rite collision outlives Split Tongue in general shape but not in particular.** The
specific anti-synergy is gone with the retirement — nothing pays a hard `1` against
`_old_gods_mark()` any more. Read across the surviving five, the shape that replaces it is the
opposite sign: **the Shared Ruin compounds with Deepening Hex and Wide Rite** (both raise detonation
frequency, and every detonation is a jump), and **it makes Open Wound's cost strictly worse** — that
rune bleeds 1 Ruin a turn off *every* bearer, and the Shared Ruin's whole purpose is to put the mark
on more bearers. Over the 60-mark measurement the mark sat on one body without the rune and on two
with it, so the decay bill doubles. **Standing Mark is the one where the reading is not obvious and
is therefore reported as arithmetic rather than as a measurement**: the draught is
`min(0.02 × stacks, cap)`, so halving a pile halves the draught on that body wherever the pile is
under the cap — and the Standing Mark's raised 60% cap puts *more* of the pile inside that linear
region. The stacks are not destroyed, they move, so whether it nets out depends on which body the
party strikes. **Nothing is ruled on any of this.**

## Batch FD — why one hole produced two bug reports, and why a ruling was not widened

**The brief offered two explanations and the answer was neither.** Either the retirement flag was
not read at every offer site — a bug, one line — or ET's live drive had missed a whole offer path.
The population was derived from the WRITE rather than from a list: a rune reaches a hero exactly
where something appends to `member["runes"]`, and there are four such sites. All four reach the
pool through `eligible_ids`, driven 1,200 times on the designer's own saved party with zero leaks.
**The flag is read at every offer site. The designer was still right.**

**The distinction the project had not drawn is between a ROLL and an OFFER.** `runes.gd` says, in
as many words, *"THE FILTER LIVES HERE BECAUSE THIS IS THE ONLY DOOR … one `continue` retires a
rune everywhere it could be offered"*. That is true of every roll. The elite cache does not roll at
the offer: it rolls at the DROP, stores its triple on the member, and the triple rides the save
until the player answers it — possibly whole batches later, across a retirement. **A rule enforced
at the producer is not enforced at the consumer, and `check_et` §2 drives the producer.** Both
reports were true simultaneously and neither instrument could see the other's.

**The second symptom is what makes it a hole rather than a stale-save story.** Two triples queued
before either is answered are rolled against the same pouch and share a name in 265 of 400 trials;
a queued candidate is also the Peddler's offer in 127 of 400. The designer's live save carried it:
one hero wearing Heavy Bolts twice, both equipped, under a shop header promising *"one of each"*.
**Two symptoms of one hole is a better finding than two patches**, and the brief said so before the
evidence did.

**The repair is a re-ask, not a reroll, and the difference is the whole design.** BATCH X ruled
that a cache does not reroll when a screen opens — an offer that changed under the player would be
a different feature and a worse one. So `Run.rune_choice` drops only what is no longer legal, tops
the triple back through the same door, and **writes the repair back**, which makes it idempotent:
repaired once, stable across every later open, and the array the buttons were built from is the
array the handler indexes. The arm that earns this is the one that hands it a clean triple and
requires it back unchanged — without it the section passes on a function that simply rerolls.

**The Peddler's draft column was not a bug and saying so is part of the work.** BO §3 built it
deliberately as the third of four sources, and it asked the same door every other source asks. It
is withdrawn because the designer ruled it, and the record now says which of those two things
happened — a reader who finds the removal later must not conclude that a defect was fixed.

**BREAK's demotion is a vocabulary decision and the reasoning is what makes it stick.** BREAK was
the only one of the seven naming a *mechanic* where the other six name a *role*. A straight removal
would have been simpler and would have destroyed the thing the word is on the card for, so it is
demoted and kept. **The cost is stated rather than discovered later**: two tags is the ceiling and
BREAK takes the second slot, so 30 rows lose a secondary. That is cheap for one specific reason —
**a secondary feeds no condition** — and if EZ §0c had counted both tags it would not have been.

**And one card is where a rule met an older ruling on the same slot.** EL §2 had already ruled that
Feint carries MARK second. FD's binding half is *no BREAK primary*; its retained-secondary half is
the reason it is a demotion rather than a removal, and on Feint the two cannot both be had. **The
older ruling keeps the slot**: Feint reads `["OFFENSE", "MARK"]` and is the one card of the 54
where the demotion became a removal. It was found by running `check_el` unmodified against the new
code before anything was re-pointed — which is the whole point of that ordering, and it is the
second time in three batches that it has paid.

**THRESHOLD is untouched and BREADTH only gets harder, and both are derivations rather than
measurements.** The transform moved cards between exactly two columns, so a threshold's count can
only have moved if it names one of them; none of the four does. And `primary_tag_peak` folds a
hero's BREAK column into his OFFENSE one, so the peak rises or holds and never falls. **The
warning `master.html` carried is now inverted**: it said a rune asking for 2+ BREAK would be on from
the first fight for almost everyone. It can now never be met by anyone. That is the kind of claim
that does not decay — it simply becomes false and waits.

**`RUNE_TAGS` was left alone on purpose, and that is the harder call in this batch.** Five rune rows
still carry BREAK first and the vocabulary is shared, so the primary vocabulary is not uniform
after all. The ruling names CARDS four times. **Widening a ruling is not implementing it**, so the
five are pinned at five and reported: the day the designer rules on them, the gate says so.

**And the rename is one string that was worth a rule.** 61 of 66 retired entries are
"Rune of …" and every one of the 21 live entries is one or two words — so the naming shape had
quietly become the marker of a withdrawn pool, and the newest rune was the only live entry wearing
it. The generated stat family keeps the long form and that is now written down as deliberate rather
than left as an inconsistency somebody will "fix" later.

## Batch FE — why a refusal is not a repair, and why "nothing reads it" had to be measured

**The two items in this batch look unrelated and share one shape: a claim that had gone unchecked
because checking it was nobody's job.**

**§1 is a consistency change and the honest thing to say about it is that it does nothing.** FD
demoted BREAK on 54 cards and left the five rune rows, asking whether they should follow. They
should, and the argument is the one the project has already paid for three times: a vocabulary with
two rules is the defect, and `inquisitor` reading as Devout has misled two briefs on exactly that.
But the brief's stated reason — that EZ established the conditions count PRIMARIES, so a rune's
primary is not merely descriptive — **is not true of RUNE tags.** Both conditions count CARD
primaries over the hero's drafted cards. A rune's own primary feeds nothing.

**And it is worse than "display-only", which is what four documents call it.** `rune_tag_line` has
zero callers. The table does not reach a screen either; the rune-offer surface EK deferred was
never built. **That is the more interesting fact, and nobody had it because nobody had asked the
question in that direction** — "is it read as a condition?" gets you to "no, it's display-only",
and only "what displays it?" gets you to "nothing does". The gate asserts both now, because a
consistency change whose justification is *it changes nothing* is exactly the change that becomes
wrong silently.

**§2 is where the batch earned its keep, and it is a lesson about the SHAPE of a guard rather than
about its presence.** `_pick_ability` had the right test — it refused a name the hero already held
— and the wrong response: it **returned**. The illegal option stayed in the offer and stayed on
screen, so the button was drawn, pressed, and did nothing. **A guard that declines without removing
is not a repair; it is a dead end with a correct opinion.** Where every option was illegal the pick
could not be answered at all, and the badge sat on the hero card for the rest of the run.

**FD's table said that queue was unguarded and the other was too, and both rows were wrong in
opposite directions.** One had a guard that was sufficient for the fault it named and useless for
the fault it had; the other had no guard and a worse fault than the one implied, because six of the
eight upgrade stamps compound and the once-per-run rule was being held up by the roll alone.
**Reading a table of resolution doors tells you whether a check exists. It does not tell you what
happens when the check fires, and that was the whole of it.**

**The population was five and FD had four**, and the fifth — the item swap — was already guarded,
with a comment explaining why. So the project had solved this problem before and had not noticed it
was the same problem. That is the argument for writing the idiom down as a rule rather than as
three repairs.

**One number is worth keeping for its own sake: the collision rate was 400 of 400, and that is a
property of the POOL, not of the queue.** Boss pools hold two to five entries and an offer takes
three, so below four entries two offers are the same set — certainty, not chance. A rate quoted
without its denominator's size reads as a probability when it is arithmetic.

---

## BATCH FH — THE ARCHIVE COMES IN, AND THE FIRST THING THAT PLAYS THE GAME

**§1 is small because the problem was never the one it looked like.** The archive sat outside the
repo for four cuts and three batches wrote down what that cost — not in version control, not backed
up by GitHub, recoverable only from one old commit — and every one of them ended with *it is still
the designer's call*. The reason it was ever outside was knowledge-sync capacity, and **the file
picker had solved the capacity problem the whole time**: tracked and deselected is exactly what the
44 test suites already are. Two tools, two problems, and one of them was doing both jobs badly. The
move cost one header edit, because CD's pattern means the fifteen readers resolve the archive
through the live changelog's own header rather than by naming it — **the value of that pattern is
only visible on the day the file moves, which is four cuts after it was written.**

**And the new pointer is `res://` rather than a new absolute path, which is a second thing the move
bought.** The old one was `/Users/zipples/Documents/DoD-archive/...` — correct on exactly one
machine. The suites open whatever the header says, so making it a project-relative path made
fifteen assertions portable without touching one of them.

**§2 is the batch, and the argument for it is one line of `map_screen.gd`:**
`if Run.sim_run: return`. That line is the reason `run_sim` and a player are two different
programs. RunSim walks `Run` directly and never loads a screen, so every defect that lives in a
screen — a button with nothing connected, an offer that cannot be answered, a label drawn once and
never redrawn — is invisible to a battery that is otherwise very good indeed. The last four
player-visible defects were all found by a person playing and none by 46 suites and 45 gates. **A
battery that cannot fail the way the player fails is not covering the player.**

**What the drive is, precisely: a real run with `sim_run` false, walked by pressing buttons.** Not
`_pick_ability(idx, name)` but `emit_signal("pressed")` on the Button the card drew — because a
button whose signal was never connected is exactly the defect being hunted, and calling the handler
hides it. Everything the run put in front of it was answered the way a player answers it, and the
three things that made it possible are each worth keeping:

- **`Engine.time_scale` has to be re-asserted every frame.** `_break_impact` restores it to a
  literal `1.0` rather than to what it was, so the first Break of the run silently cancels any
  scale a driver set. **561 seconds for ten battles set once; 15 for the same ten re-asserted.**
  It is invisible in play, where the scale is always 1.0 — which is why it survived.
- **The player's run save is a file the gate must own.** `Run.SAVE_PATH` is a `const`, so it
  cannot be redirected the way `Profile.save_path` is by every suite in the tree. An in-memory
  backup is not enough: three `SCRIPT ERROR`s while this file was being written aborted the
  coroutine before the restore, and a real 62,360 B run was destroyed. The backup is a file now
  and the gate recovers from it at the top of the next run.
- **The drive owns no scene.** A `--script` SceneTree has no `current_scene` of its own, so
  `change_scene_to_file` — which is what every real button calls — behaves the way a button makes
  it behave, with nothing of the gate's in the way.

**THE MOST USEFUL THING §1 PRODUCED IS A NUMBER NOBODY SHOULD ASSERT.** The autoplay bot reached
slot 47 of 49 on rung 1 and wiped at the third zone. That is not a balance verdict — the bot rolls
a flat `good` on every skill check, never drinks a potion in a fight, and takes the first reachable
node every time — and asserting it would make the gate red on ordinary tuning work. **What is
asserted is that every screen the run opened could be answered.** A stall, a screen with no way
off, or a button that does nothing is this batch's business; where a bot dies is the designer's.

**THE TWO CENSUSES ARE THE PART THAT GENERALISES.** Asking whether a Button has anything connected
to `pressed` needs no press, so it is safe on Sell, Discard and Confirm — 120 buttons across 13
screens, none dead. And reading the RENDERED string against the run's own number catches the one
defect class every instrument in the tree is blind to by construction: every gate reads `Run`, and
so does the label, so the two can only disagree on a screen. **Buying something and asserting the
gold line MOVED is the half that catches a screen which draws a correct first frame and never
again.**

**THE EXEMPTIONS ARE MECHANICAL, AND THAT IS THE difference between a census and a list.** The
hero sheet draws 27 enabled Buttons that do nothing when pressed — deliberately, as hover surfaces,
documented in `party_screen.gd`. Exempting them by name would go stale the day the sheet is redrawn.
Exempting them by SIGNATURE — `focus_mode` NONE, an arrow cursor, and something connected to
`mouse_entered` — means a control that lost its handler still fails, because it would match none
of the three.

**AND THE BATTERY'S OWN GATES DELETE THE PLAYER'S RUN.** Neither is doing anything wrong on its
own terms: `gate_fixture.spawn` sets `sim_run = false` because a `sim_run` battle is not the battle
a player fights, and a battle that ends calls `Run.clear_save()`. **The cost is invisible because
the symptom is silence** — the next run of anything simply reports there was no save to protect. It
is reported rather than repaired here, because it is not a crash and the brief's rule is that the
designer rules on what matters before he plays.

**THE FIGURE IN THIS PARAGRAPH WAS WRONG AND IS CORRECTED AT BATCH FI.** It read *"`check_da` and
`check_cs`, measured by bisection"* — the first measurement, which sampled eight gates, drew mostly
document gates and reported the population as two. FH corrected it to 24 in five documents and
missed this one, which is its own small lesson: a superseded number survives wherever the sweep for
it was a sweep for the NEW figure rather than for the old.


## BATCH FI — NO TEST WRITES THE PLAYER'S SAVE

**THE POINT IS THAT NO DISCIPLINE IS REQUIRED.** Everything before this batch asked somebody to
remember: back the save up before a battery, restore it afterwards, scope the backup to the gate
that needs it. Thirty batches of that guidance did not stop the designer losing a run, and the
reason is structural rather than careless — a rule you have to remember is a rule you will forget
on the day you are thinking about something else, and the census says a quarter of the battery
destroyed the save individually, so it did not even take a battery.

**THE REJECTED ALTERNATIVE IS WORTH RECORDING BECAUSE IT IS THE OBVIOUS ONE.** A wrapper script
that copies the save aside, runs the battery and puts it back would work — until somebody runs one
gate by hand, which is exactly how the save went missing. The redirect is a property of the
PROCESS instead: `Run._ready()` decides once, from how the process was launched, so a gate run by
hand is protected on the same terms as the battery.

**WHY THE PLAYER'S PATH IS OPT-IN RATHER THAN THE TEST PATH BEING OPT-OUT.** The two are not
symmetrical. A test that forgets to opt out destroys a real run and says nothing — the symptom is
silence, and the next run of anything reports there was no save to protect. A player's build that
somehow failed to opt in would show an empty Continue button on the main menu, which is visible in
one second and destroys nothing. **The cheap failure is the one the default should produce.**

---

# BATCH FK — WHY THE DEVOUT SHIPPED FOUR

**The rune authored for his fifth slot said *"Consecrated Ground grants Faith to allies standing in
it, not only to its caster."* That has been the base kit since Batch AW §2.** The `cons_ground`
handler stamps every living non-companion hero and `_ground_faith_tick` pays whichever hero holds
it — the comment above the call literally reads *"the holy ground is a Faith engine in the BASE KIT
now."* The rune would have installed and changed nothing.

**THE INTERESTING PART IS THE SECOND PREMISE, WHICH FAILED IN THE OPPOSITE DIRECTION.** The brief
also warned that *"Fervor is the node that already extends the ground to allies"* and asked how the
two would interact. **Fervor extends nothing**: its own text says *"It grants no extra Faith at
all."* It is a payout multiplier. So one claim said a mechanic exists that does not, and the other
said one does not exist when it does — **and both were about the same three lines of code.**

**WHAT THAT SAYS ABOUT WHERE TO LOOK.** BR §1 sweeps NAMES and `docs/spec-recon.html` catalogues
FIELDS and CARDS. Neither catches this: the name is clean and the field is real. **What collided
was the CLAUSE, and the only place a clause lives is the handler.** The recon's own coverage
statement names this edge — *"a rune that duplicates a node's payload FIELD would be caught; one
that duplicates a node's EFFECT through a different field might not"* — and this is that edge
arriving at the BASE KIT rather than at a node.

**WHY IT WAS NOT RE-AIMED.** A batch may not alter an authored rune, and a rune that ships inert is
worse than one that does not ship. Those two rules have exactly one intersection and it is
"report it". **Two alternatives are priced in `docs/reports/FK.md` §7 — deepening the ground's
kindle, or kindling the Devout's own count at a second rate — and neither is recommended over the
other, because rune content is written with the designer one rune at a time.**

**AND THE REASON IS IN A GATE.** `check_fk` §6 asserts the rune's absence AND the two code facts
that cause it, so the day a batch narrows the ground to its caster the battery says the rune is
authorable. A reason recorded only in a report is a reason nobody re-reads.

---

## BATCH FM — WHY REMOVING A FALLBACK IS NEVER A LOCAL CHANGE

**The generated stat family came out of every offer path, and the removal itself is four lines in
one function.** The batch was not four lines. **The floor is what had been making five consumers
look correct**, and every one of them had a branch for the empty case that had never once executed
in a real run.

`Runes.generate` returned a stat stick when the authored pool came back empty, so
`generate_rune` could only return `{}` under `DOD_SIM_RUNES=off` — and each site's
`if rune.is_empty()` was a runes-off guard wearing an ordinary `if`. Reading any one of them, it
looks handled. **`check_et` §2 is the proof rather than the suspicion**: at HEAD it drives 540+
draws through five doors and asserts not one comes back empty, and it passes.

**So the question a removal has to ask is not "what calls this" — it is "what does its absence now
reach".** The answers, in order of how bad they were:

1. **The cache's re-ask could return NOTHING, and the owed pick could then never be answered.** The
   overlay drew *"Warden 2 — RUNE, choose one"* over a single *Not yet* button, `rune_picks_owed`
   never came down, and the hero's card kept its purple border for the rest of the run. **That is
   FE's dead-button defect with the button removed instead of left behind**, which is worse: FE's
   at least looked wrong.
2. **`roll_rune_candidates` was discarding partial offers.** It drew three without replacement and
   `return []`'d on the first empty draw — correct while the floor guaranteed three, and firing on
   a pool that is not empty now. **A Pyromancer who owns one of his three drew a triple of zero**,
   so the next elite paid nothing and said nothing.
3. **The bargain paid a blank line for a reward the player had fought a modifier to earn.**
4. **The Peddler drew a header over white space, and the elite cache omitted its line entirely.**

**AND THE BRIEF'S ARITHMETIC WAS WRONG IN A WAY THAT CHANGED THE BUILD.** It said *"five per hero,
so a hero who has seen his five gets an empty offer"*. Authored depth is four to six; **reachable
depth at spawn is three to six**, because seventeen live runes name a `requires_ability` and ten of
those name something outside the spawn kit. **A rune pool DEEPENS as a hero earns abilities.** So
the empty offer arrives one purchase into a run rather than at the end of one — and the message had
to fork, because telling a Pyromancer holding three of five that *"he carries every rune written for
that awakening"* is a lie, while *"the rest wait on abilities he has not earned"* is both true and
actionable.

**THE ONE THING THAT MADE ALL OF THIS FINDABLE WAS DRIVING IT.** None of the five is visible to a
source read: an empty panel is a draw-time fact, and a spoils line that is simply absent looks
exactly like an elite that never carried a cache. `check_fm` presses the real buttons on the real
screens and wins two real elite fights to read what the card actually says — which is the same
reason `check_fh` exists, and the same reason the last several player-visible defects were all
found by a person playing.

**AND A GATE THAT PASSES IS NOT A GATE THAT ASKED.** `check_et` §2 read 25 / 0 against the new tree
while `test_runes` went red fifteen times over the same property, because its "exhausted" member
was never exhausted — it filled the pouch with the six TEMPLATE names, which was exact while that
family WAS the whole pool and matches nothing the authored pool returns. **A sample is part of an
assertion's territory**, which is `check_es` §1's own lesson arriving four batches later in a
different file.


## Batch FN — the eight gated runes come off their conditions

**A gated rune at a flat price is strictly worse than a bare one, and that is the whole ruling.**
Every rune costs 100g. A condition does not lower the price, so it is pure cost: the player is
offered the same item, at the same money, that sometimes does nothing. FK retired THRESHOLD and
BREADTH going forward; FN took them off the eight that still wore them.

**The measurement is the part worth keeping.** Nothing had ever priced what the eight conditions
were costing, and the spread is enormous — Deepening Hex held on 69–86% of an Occultist's reachable
loadouts, which is near enough a free clause, while Heavy Bolts held on 0–8% and the Wide Rite on
0–4%. **Two of the eight were unreachable at a full bar**: a Sharpshooter carrying seven drafted
cards cannot meet a MARK threshold at all (his whole pool holds three MARK primaries against the
four the fraction needs), and an Occultist cannot meet a breadth at five or at seven. A rune that
is dead at the top of the ladder is not a design that needs re-tuning; it is a shape that does not
work, which is what FJ said and what this measures.

**And three of the eight turn out to carry a second gate that was never the secondary.** Bracing
Line's Heavy Plating +32% was already on the record. The two that were not: Deepening Hex is worth
exactly zero to an Occultist who has taken Avatar of Ruin, because the capstone already pushes
detonation to every fifth stack and the rune's `mini` cannot make it shallower; and the Wide Watch
is worth exactly zero to a Sharpshooter holding Overkill, whose node text carries the rune's own
clause word for word. **Both are flagged and neither is retuned** — a rune that is now redundant is
a design question, and design questions are the designer's.

**The machinery came out rather than being left at zero callers.** Nine functions, one door and two
screen lines, all of which existed to evaluate or display a condition that no longer exists. What
stayed, stayed for a stated reason: the both-tags census is older than the conditions, it answers
what a SCREEN shows rather than what a rune asks, and the core-kit baseline it prints every battery
is what the next tag-reading rune will have to be authored against. **The tags are player-facing on
the draft card and are not conditions** — that distinction is the whole of what survives.

## Batch FO — why a floor is a ruling, and why "word for word" was the wrong reason

FN flagged two runes as worth exactly zero to a hero holding one talent node and retuned neither,
which is what its brief required. This batch took both. Neither fix is complicated; **what took the
work was that in each case the obvious repair was slightly wrong, and slightly wrong in a way the
repair itself could not see.**

**Deepening Hex first.** The rune installed 8 through a `mini`, and Avatar of Ruin installs 5, so a
capstone holder bought the rune and got nothing — `mini(5, 8)` is 5. The `mini` was not a mistake.
EZ wrote it so a rune sold as *deepening* the hex could never push a capstone holder's detonation
back from every 5th stack to every 8th, and `check_ez` §5 asserts that in both directions. **The
correct behaviour was what made the rune inert**, and that is the whole shape of the finding: there
was nothing to fix in the code, only a decision to take about what the rune should be.

Subtracting 2 instead of assigning 8 pays every build the same two stacks and keeps the property
the `mini` was protecting — a subtraction can only ever lower the number. **But it changes the
shape of the arithmetic in a way that is easy to miss: the `mini` was CLOSED at the bottom and a
subtraction is OPEN.** Nothing in the game could compose with `mini(step, 8)` to produce a number
below 5. Everything composes with a subtraction. Two more effects like this one and the threshold
is on the floor, and at the floor the rune is worth exactly zero again — **the same hole FN
measured, arriving by a different route.**

So the floor had to be chosen rather than defaulted, and this is the part worth writing down.
`_gain_ruin` arms on `st % step == 0` and the chip prints `int(stacks / step)`; both are divisions,
so a threshold of 0 is a runtime error. **Any floor answers that, and a floor chosen only to answer
it is 1.** But at a threshold of 1 every single stack detonates. That is not a deeper hex — it is a
different mechanic wearing the same name, and the entire Ruin lane accumulates against a period
that would no longer exist. **The number to pick is the one at which the mechanic stops being
itself, not the one at which the code stops working.** Three is the exact bottom of the live tree
(5 minus 2), so it changes nothing today, refuses everything below, and forces the next batch that
wants a shallower period to take that decision deliberately.

**And the assertion had to be sharpened, not just re-pointed.** EZ's property — *the rune never
makes it shallower* — is still true and is kept. But a property arm cannot catch the hazard the
floor creates, because `mini` satisfies *never shallower* perfectly and pays a capstone holder
nothing. The arm that actually guards this is a STRICT inequality on every build, asserting the
rune is worth something rather than merely not worth less than nothing.

**The Wide Watch is the other half, and its brief was wrong about why.** The brief said the rune
duplicates the Sharpshooter's Overkill *word for word*. It does not. Measured, the longest phrase
the two texts share is `rather than` — two words — and the node's clause appears verbatim in zero
rune descriptions. **What made the rune worth nothing was the code**: it sits one `elif` above the
arm Overkill would otherwise reach, so a holder of both gets the rune's log line and the talent's
effect, and the talent's own line can never print.

That distinction is not pedantry. *"Word for word"* sends a future author looking for a literal
duplicate, and a text sweep returns nothing. **A duplication invisible to a string search is
exactly the class FK §7 named on the Standing Ground**, where the name was clean and the CLAUSE was
the base kit — found by reading the handler and by nothing else. So the retirement string records
*authored against a base a node already provided* and names the node, rather than repeating a
claim about wording that does not survive being checked.

**The replacement raised the one genuinely open question, and it is about a word.** *ALLY* means
heroes and companions; *HERO* means the four. The new rune pays when an ally strikes the
Sharpshooter's mark, so the word decides whether a beast's blow counts. None of the five recorded
reasons a companion cannot receive something applies here — **the companion is the attacker, not
the receiver**, and the Focus goes to a hero with a bar.

But a companion cannot stand beside a Sharpshooter at all. A party is one of each class, he is the
Hunter, and the Beastmaster is the other Hunter spec; summoning is the Beastmaster's exclusive axis
besides. **The tempting move is to write `hero` and record that as the reason**, and it is wrong
twice: it would be a sixth kind of reason where CLAUDE.md says there are five, and it is a fact
about the party rather than about the beast — it evaporates the day any other class fields one.
**Writing ALLY costs one call in `_companion_hit`, promises a player nothing his party cannot
deliver, and needs no exception.** DK §1 still demands a measurement rather than an argument, so
the gate seats both Hunter specs through the fixture — an illegal party, and it says so — summons a
real wolf and reads the Focus arriving off its blow.

**The magnitude is proposed rather than ruled, and the useful part is what it is proposed against.**
A consecutive attack on his own mark pays him 20. The allies who can reach that mark in a legal run
are the three other heroes, so at a half a full round of party fire would pay 30 — more than his own
shot — and the rune would stop supplementing his patience and start replacing it, which BI §1 says a
single meter cannot afford. A quarter pays 15 against his own 20 and keeps his own shot the largest
single source under every composition. **That is a derivation, not a preference**, and it is what a
re-tune should argue with.

---

## FQ — WHY THE PROFILE'S REFUSAL DOES NOT DELETE, AND WHY IT REFUSES UPWARD

**`run_state.load_run()` refuses a save it cannot read and then CLEARS it, and copying that shape
into the profile would have been the obvious thing to do.** The difference is what the file is. A
refused run save is one run in flight, and the player's alternative is starting a new one — which
is the thing they were going to do anyway. A refused profile is *every run they have ever
finished*: twelve purses, a tier, a bought-cell ledger and a loadout. **Deleting it to resolve the
refusal would BE the destruction the guard exists to prevent**, so the profile refuses, writes
nothing, and leaves the file byte-for-byte alone. The file on disk is the only backup that exists,
which is also why the on-screen message names its path.

**The refusal is deliberately not a quiet zero, and that is a design position rather than a
nicety.** A profile that fails to load and reads as a fresh start invites exactly one action: play
on. The next zone boss then writes the fresh start over the real one. **The banner and the disabled
Talents button are both there to make the safe action — copy that file somewhere — the obvious
one**, and to stop the screen whose whole content is the refused ledger from offering to spend
points that are not actually gone.

**IT REFUSES UPWARD AS WELL AS DOWNWARD, AND THE UPWARD HALF IS THE ONE THAT WAS ALREADY LIVE.**
A version-99 profile loaded clean under the old code, was stamped back down and re-saved. That was
harmless while there was one branch. **FQ §2 creates a second one that the designer will be
switching between for twelve to fourteen batches**, and the moment the merge bumps the version, a
single afternoon spent on `main` would silently downgrade and overwrite the branch's profile. The
ceiling is not defensive programming against a hypothetical; it is the direct consequence of the
other half of this same batch.

**And the floor refuses nothing today on purpose.** `MIN_VERSION` is 1 and there is nothing below
it, so no existing profile changes behaviour. **It is a line the merge moves, not a line this batch
uses**: the batch that renames a talent id raises it, and every older profile is refused rather
than half-read — which is the honest answer, because FP measured what the tolerant read returns and
it is a silent lie in three fields at once.

---

## Batch FR — why a stale number in the current-truth document is a different kind of defect

**The rule that `master.html` is corrected toward the code has existed for many batches, and this
batch is the first time anything swept the whole document against it.** Fourteen defects came back,
and what is worth recording is not the count but the SHAPE: **five of the fourteen are the document
contradicting itself, in one case eighty lines apart and in another eight.** A reader who checks a
figure against the code will catch a stale one; a reader who checks it against the paragraph above
it would have caught five of these for free, and nobody was doing the cheaper thing.

**The run-save entry is the case that argues for reading the reason and not only the number.** The
open queue had priced it as *a two-number edit* and it was not: the clause explaining WHY a save is
refused described the v8 boundary, and the live boundary is v10 with a different reason underneath
it. **Correcting only the digits would have produced a sentence that was newly false rather than
merely stale** — a v9 save does have the lattice — and it would have read as freshly checked.

**The eight mis-paired talent headings are the other shape, and they are the more interesting
one.** No number is wrong anywhere in §7: all 324 cells match the trees name for name and figure
for figure. What was wrong was which heading sat above which table, so a reader looking up the
Holy's tree read the Pyromancer's and every individual fact on the page was true. **A document can
be entirely correct line by line and still tell a reader something false**, and no sweep that
checks values against the code can see it.

**On why so much of it was stale in the same places.** Three of the strata — the enemy tier range,
the budget ramp, the run-save reason — are all pre-lattice, all from the era when a zone held
twelve slots, and all survived Batch BK's own sweep. Two more are FF-era rune figures superseded by
FK. **The document does not rot evenly; it rots where a batch changed a mechanism and swept the
section it was writing in.** That is CLAUDE.md's own EH observation, and it holds here at a larger
scale than it was found at.

## Batch FT — three spines, built on nobody

**Why the three cores were built before anything merged.** FP measured that building them touches
none of the 400 authored things, and that is the whole argument: every other step of the merge
breaks the game for a stretch, and this one does not. It also means the hardest question in the
merge — *what does a Warrior's engine reward?* — gets answered and driven while the game still
works, instead of being answered inside a tree that has fifty red targets.

**Why they are attached to nobody.** A core that exists and is reachable is a design decision made
by accident. Three switches, all false, and a gate that says so, means the designer rules on the
rates and the partition with the machinery in front of him rather than in the abstract — and the
day a spine goes on a hero, the gate goes red and somebody has to look.

**Why Momentum reads the exchange rather than damage.** Both halves in one span is what makes a
Berserker and a Warden build it identically. A meter that paid for dealing alone would be a
Berserker's, and one that paid for taking alone would invert against every batch that helps the
party — which is CZ §1's standing rule, one engine along.

**Why Sanctity's potency half was not built.** `STATUS_INFO` holds 156 ids and not one magnitude.
A multiplier at the funnel would reach about a third of them and read as working, which is worse
than not having one: it would be quietly wrong for two thirds of the game and nothing would say so.
Duration is reachable in one line and potency is not, so duration is what shipped and the census is
in the report.

**And why a natural expiry does not feed the meter.** A clock running out is time passing, not a
hero acting. A meter that built from it would build for a hero doing nothing, which is the
perpetual-motion shape FC §2 already ruled against on a different meter.

## Batch FU — the ceiling moves, and Channel gets its number

**Why 340 is not a retreat.** EE's 290 was never chosen; it was arithmetic — a measured floor plus
ten of the worst batch on record — and both of its inputs were forty batches old. Re-running the
same arithmetic on today's inputs gives 342. What made the re-run necessary is that the file had
become a wall: ED and FF had measured that there is nothing dead to cut, FF had measured that there
is no seam of the kind the procedure takes, and FT arrived with less headroom than a single standing
rule costs. A ceiling that can only be met by refusing to write rules is not measuring the file any
more.

**Why the subject seam is named and not taken.** It is real — combat law and card law are each big
enough to be a reference file — but it is not the seam EF's tiebreak allows, because the tiebreak's
whole point is that a rule about what the game may contain is in the one file a batch must read.
Overturning that is a decision about how the project reads its own rules, and it is the designer's.
Writing it down now is what stops the next batch at the ceiling from discovering the dead end
mid-write, which is exactly how FT met this one.

**Why the watcher's copy matters more than its size.** `check_fg` was built on the rule that a
second copy of a number is this project's oldest defect, and it parses its bars out of prose for
exactly that reason. It still held a copy — in the check that asserted the prose's FORM — and
nothing could see it until a bar actually moved. A gate is only as copy-free as its least-examined
line.

**Why a floor and not a cast counter.** The engine is "builds per Mana spent". A counter of casts
would be a second engine answering the same question beside it; a floor keeps one ledger and lets a
free cast carry a nominal value inside it.

**Why 10.** Not because 10 feels right, but because it is Blink's price — the cheapest thing a Mage
can pay for. A floor at that price can never make a paid card worth more than it cost, so in play it
touches the free casts and nothing else. That relation is what the gate asserts, so the number
cannot outlive its reason.

**Why 42, and why the three specs do not land together.** The target was half the cap by the end of
a normal fight. At 42 every Mage spec's median end-of-fight meter is exactly three steps. The
Cryomancer still sits higher and the Arcanist lower, because the Cryomancer simply takes more turns
in a fight than the Arcanist — and a per-cast floor cannot fix a difference in how many casts there
are. Closing it with a rate per spec would turn a class core into a spec engine, which is the one
thing a class core is not allowed to be.

**And why the floor turned out small.** FT's picture was a Mage who runs dry and falls back to his
free basic. The measurement says he mostly does not: every Mage regenerates 22 a turn, not 12, so
free casts are roughly one cast in eight. The ruling is still right — a free cast now builds — but
most of the meter's speed was always going to come from the step.

## Batch FV — Momentum's rate and Sanctity's

**Why a blow met counts, and why that is not a softening of "both halves".** Momentum was always
meant to read the EXCHANGE — he swings, and the fight swings back at him. FT wired the second half to
health lost because that was the one door that already existed, and it books what the player felt.
But a Warrior's defence exists precisely so that the fight's swing costs him nothing: a Block,
Untouchable, a Feint charge, a Devout's shield. Reading health lost made the meter blind to every one
of those, and blindest on the Warden, whose whole kit is not losing health. A blow that reached him and
was turned is still the enemy's half of the exchange; counting it is the spine meaning what it says.

**Why a miss does not count.** A miss never reached him. There is no exchange in it — the enemy's
swing failed on its own — and letting it book would make a Warrior build off the enemy's bad luck.

**Why a second field and not Channel's floor.** Channel's floor could be one term because a free
cast and a costed cast are the same event differing only in size. A turned blow and a Burn tick are
not the same event at all, and pouring a count into the health ledger would make a number that says
"health" stop meaning health the first time anything reads its size.

**And why a hero no blow reaches builds nothing.** That is the design, not a gap: the spine rewards
standing in the exchange, and a Warrior the enemy ignores is not in one. It is written down so that
nobody later adds a step for dealing alone — which would make Momentum a damage meter, and invert it
against every batch that keeps the party from being hit.

**Why Momentum's rate did not move.** The brief asked for a rate that holds a Warrior to a third of
the cap, expecting the meter to run away. It does not run: the enemy reaches a given Warrior in under
half of his spans, the first span of a fight holds nothing of his, and his last action falls in a span
the fight never closes — so at one step an exchange a normal fight already ends around a third of the
cap. A slower rate would only have moved every Warrior further from the target, so FT's rate stays,
named now so that a later ruling is one line.

**Why Sanctity's rate is 16, and why it is owed a re-reading.** The target was Channel's — half the
cap by the end of a normal fight — because duration is a flat benefit. FT's 6 turned out to be a full
meter, not a slow one: every Cleric party reached the cap in most fights, because the ledger counts
every status anyone applies to anyone. At 16 the three Cleric parties end a normal fight around two
to three steps. But the payout is only half built — duration, not potency — and the half that is
missing is worth wildly different amounts to the three: nearly everything the Holy's payout reaches
carries a magnitude, while nothing the Devout's reaches does and the Occultist's engine is a
battle-long stack the duration half never touches. A rate set against half a payout is a statement
about that half; the day the other half lands it has to be read again, not trusted.

**Why the spread is left open, for both.** The Devout's party makes far more status traffic than the
Holy's, and the Warden is struck far more often than the Berserker; no single rate makes either
difference go away. Closing them with a rate per spec would turn a class core into a spec engine,
which is the one thing a core is not allowed to be — the answer Channel got at FU.

**Why no cap, when the brief expected one.** The worry was that initiative compounds: more turns,
more exchanges, a meter feeding itself hardest late in a fight. Driven both ways, the payout bought
the turns and not the exchanges, because an exchange is booked per span and a hastened turn closes a
shorter span that the enemy reaches less often. Late in a fight — exactly where the feedback was
feared — the meter books less, not more. A cap is the honest brake on a self-feeding meter, and this
one is not feeding itself; the table of what a lower cap would do is kept so the question can be
answered quickly if a later rule makes exchanges easier to book.

## Batch GK — engines become runes

**Why the spec's passive became a rune a hero holds, rather than a choice he makes at a menu.** The
designer's charter: a hero is a class, and an engine is a rule that changes how he fights. Held as a
rune, the identity is a decision the run keeps asking — it can be dropped, swapped or doubled — where
the awakening screen asked it once and never again.

**Why the spec id survives as a lineage.** Four layers are not merged yet — the opening kit, the stat
block, the draft and boss pools, and the spec-scoped runes — and each needs a key. The engine taken
at class selection is the natural one, because it is exactly the choice the spec screen used to make:
a hero who takes the Rune of the Berserker fights, looks and drafts as a Berserker did. Keying those
layers to whatever engines are held instead would have been the pool merge done early and badly.

**Why the enabler travels, and why it takes no slot.** An engine without its enabler is a brick — the
Beastmaster's summons are what Pack Bond reads. Charging slots for them would make a second engine a
tax on the draft rather than a choice beside it.

**Why dropping an engine keeps the rune.** The pouch already works that way for ordinary runes, and a
drop that destroyed the rune would make "swap" mean "hope another is offered". Kept, the choice is
reversible between fights, and the two slots are a loadout rather than a ledger.

**Why `passive_id` was deleted rather than kept for the first engine.** A hero can hold two. A field
that answers for one of them would be right for most heroes and silently wrong for the rest, which is
the worst shape a read can have.

**Why no save version moved.** The engine slots ride the party dict, as the loadout does, and a member
written before GK has an honest default: the engine his spec carried, slotted — what he was fighting
with when the file was written.

**Why a hero who takes a class engine opens so thin.** The spec abilities are the lineage's opening
kit until the pool merge moves them, and a class engine carries no lineage. He opens with his class's
basic attack and drafts from his class's pool. It is the honest state of the game between this batch
and the pool merge, and the report says so rather than papering it over.

**Why the census came before a single repair.** The brief asked for the damage first, and the reason is the
same one a differ exists for: a battery repaired as it is read loses the only reading of what the move itself
broke. The unmodified gates were run once against the new tree, frozen before and after, and every red is on
record before any gate changed.

**Why the fixtures were repaired rather than every suite.** A suite that seats a Berserker meant a hero who
fights with Blood Frenzy; before GK the spec brought it. Seating the lineage's engine rune in the two fixtures
is the faithful translation of every one of those seats at once, and it is what class selection hands a
player — so the suites go on measuring what they were written to measure, and a suite that wants a hero
without his engine says so by emptying the list.

**Why the engine runes are counted beside the pool and exempt only as a set.** An engine rune is live and
drawable, so a count that folded it in would move with every engine the designer adds and stop meaning what
it counted. Counted beside, the ordinary-rune invariants stay pinned and the engine runes get their own arm.
And an exemption written as a list of ids is the shape that silently keeps exempting an id that has stopped
being an engine; written as `is_engine_rune` with an arm that the set is not empty, it cannot.

**Why `awakened` and not a spec.** A spine-taker has chosen and has no spec, so "spec is empty" stopped
meaning "has not chosen" the moment spines became runes. Two payments read the old meaning and paid a member
who had not chosen; they now read the flag the awakening writes.

## Batch GM — Hold Breath, and cards that outlive their engine

**Why the spend moved and the payout did not.** Two repairs would have stopped Hold Breath running
forever: gate its payout on Lethal Aim as well, or take its spend out of Lethal Aim. The first makes the
card do nothing for a Sharpshooter without the rune, which is the dead-button problem wearing another
name. The second makes it do what its text says for everyone who holds it. A status is paid and spent by
one rule, and the payout's rule was already the right one.

**Why a Lethal Aim holder's area casts now spend the breath too.** They were always paid it — every target
of an area cast took the guaranteed critical — and never spent it, because the engine block left them out.
Moving the spend under the payout's gate closes that without a second decision: the cast that is paid is
the cast that pays.

**Why only three cards leave with an engine.** The ruling is about cards that outlive their engine, and the
three that cannot be cast without it are the clear case: taking them away removes a button and nothing
else. A card that half-works still does something, so taking it away takes something the hero could use;
and an earned card is never lost, which the loadout rules promise. Those two are different questions, and
the batch reports them rather than folding them into the first.

**Why a bound card is not an enabler.** The relation runs the other way — the engine needs an enabler, a
bound card needs the engine — and the enabler's two other behaviours, travelling to another hero and
sitting outside the slot count, both move something a player can count. The ruling named only the leaving.

**Why Shieldwall reads the recast table instead of the table reading Shieldwall.** The table already held
the rune, the numbers and the ally, and it is what the refusal asks. Making the cast read it leaves one
place a Shieldwall write is decided, so the next rune that moves it cannot be built into one and missed in
the other.

**Why the Split Shield asks for a hero.** Its text says the half goes to the ally he sets it in front of,
which is a choice. A companion never rolls Block, so a hero is the only body the half can reach.

**Why Dispel was repaired rather than reported.** Its card text strips beneficial effects from an enemy,
and a mark the heroes laid is not a benefit to the enemy wearing it. The project's own rule for marks
already said Dispel must not take them; three had simply never been listed. Rime went on the Dispel list
rather than the debuff list because the debuff list also feeds a Survivalist's count and a mender's rite,
and moving those is a different decision.

## Batch GN — the four class kits

**Why a class kit at all.** A hero who takes a class engine at class selection carries no lineage, so he opened
with his basic attack and nothing else, and the pool merge will leave every hero in that position. Three
guaranteed abilities give every hero a real opening whatever engine he takes or drops, and they sit inside the slot
count because a protected core always has: a guarantee that took no slot would be free power stacked on top of a
full draft.

**Why the kit is its own table rather than more cards in the class basic.** The basic attack is one object with
rules of its own — it resolves at a fixed grade and an engine can replace it — and a good deal reads the class kit as
exactly that one card. A separate list, walked by the one opening-kit builder, adds the three without changing what
the basic is.

**Why a card keeps its one definition where it was.** Six of the twelve are lineage cores and five were class-wide
draft cards; each already had a single definition that the battle, the hero sheet and the resolver read. Copying
them into the kit would have made two copies of every number, which is how a card comes to say one thing and do
another. Magic Burst is the one card that exists only in a kit, so it has a home of its own.

**Why a card that moved into a kit leaves its pool.** A guaranteed card offered again in a draft is an offer the hero
can never take. The cost is real — the Cleric's class pool is three cards, and it is the whole supply of a Cleric who
takes a class engine — and it is the cost the ruling named.

**Why a shared core is held once and counted once.** Four lineages already open with a kit card. Holding it twice
would put two buttons for one card on the bar and charge two slots for one card, so the builder skips the second
copy and the slot count skips the card the lineage already counts.

**Why Elemental Weakness lowers a resistance rather than multiplying damage.** The status already existed, with its
chip, its glossary entry and one read site that lowers the victim's resistance to every school but physical; it had
only lost its applier. Filling it kept that mechanism at the ruled fifteen and three turns. The two readings agree on
a school the enemy neither resists nor is weak to, and the resistance reading adds the same fifteen percent of the
blow before resistance on every other enemy — so a resisted school gains a little more, relative to what it was
landing, and a weakness a little less.

**Why it is element-blind.** The read site asks only whether the blow is physical. A Mage kit that favoured one
school before he had drafted anything would steer his engine choice from the first fight, which is why Flamewave
was refused; this one makes a Cleric's holy and a Survivalist's nature land harder as surely as his own arcane.

**Why the Cleric's kit has no damage card.** He is a support class. Smite is his attack, and a Cleric who wants more
damage drafts it; a kit card spent on damage would be a kit card not spent on the party.

**Why the bot has a class branch.** Every simulated figure is a measurement of a hero playing his kit. Before this
batch the bot cast some kit cards only inside one engine's rotation and never cast others, so a hero with a
different engine, or none, was measured without them. The branch sits where the drafted-card hook sits — used only
when the rotation had nothing better — so no engine rotation changed its priorities to make room.

**Why the gate drives every card on a hero with no engine.** A kit card that needs an engine is the failure a kit
exists to prevent, and it is invisible to a reading: the text looks right and the card is on the bar. Cast on a hero
who holds nothing, a card either does what it says or it does not.
**Why four kit cards were reworded and no others.** A kit card is on every hero of its class now, so a word on
it that the text standard rules out is read by every player of that class. The brief said to fix a kit card's
queued wording defect and leave the rest queued; a pronoun on a card is one of the queued kinds, and so is a third
word for the heroes. The rewording changed words and no number.

**Why Tripwire says "another ally" and not "another hero".** The retaliation reads any blow an enemy lands on the
heroes' side, and since the kits a Beastmaster holds Tripwire beside his companions. Measured, a blow on his bear is
answered. A card narrower than its code would be the one telling a lie.

**Why the victory card's gold was reported and not fixed.** It was found by a gate this batch did not touch, in a
screen this batch did not edit, and the fix is a change to what every victory card says. A batch that implements a
ruling does not also change unrelated player-facing copy on its own judgement; the gate stays red so the defect is
seen until it is ruled on.

## Batch GO — the nine missing engines

**Why the nine are rules and not meters.** The charter says an engine is a rule that changes how a hero fights, and
a meter is only one way to build one. None of the nine needed a new resource bar: each reads something every hero
already does — a kill, a blow kept off, a cast, a status laid — so none of them competes with the three currencies
`second_resource` already carries.

**Why each hangs off a door the game already has.** A rule that works for any hero of its class, beside any other
engine or none, cannot live inside another engine's code. The death, damage, status and strike doors are passed by
every hero whatever he holds, so an engine that reads one of them works the same on a Berserker, a Warden and a hero
with no lineage at all.

**Why the Reaver counts a kill by the frame that dealt it.** "Every enemy he himself fells" needs one answer to who
felled it. The recap already answers that for every point of damage, through the attribution frame, so the kill is
read from the same place: his strike, his handler, his repeat or a tick he laid. A kill made inside an enemy's own
swing — a reflect, a retaliation, a trap springing — is filed to that enemy's frame, and that edge is reported
rather than patched.

**Why the Bastion banks what the body was spared, whoever spared it.** The brief lists blocked, parried, shielded and
mitigated, and a Warrior standing behind another hero's barrier is being shielded all the same. The prevented-damage
ledger already records every such cut at its own site, so the bank rides that ledger plus the block, the barrier and
the two stat cuts the ledger leaves out on purpose. A miss is left out because nothing was kept off: no blow arrived.

**Why the bank lands whole and only on the basic attack.** The brief names the basic attack. Adding the bank after
armor, as Aegis Reversal's unspent shield already lands, means what was kept off returns as it was kept off rather
than being cut a second time. A counter-attack is a swing the player did not choose, so it spends nothing.

**Why the Weaver repeats the damage and not the card.** Replaying a card would re-lay its statuses, re-heal, re-summon
and consume a second time, and a Detonation would eat a Burn that no longer exists. Repeating half of what each enemy
took is the one reading that means the same thing on every Mage card, needs no list of exceptions, and cannot pay a
consumption twice.

**Why the Leech pays before health and never refuses.** The brief says damage costs Mana before health. A blow that
the Mana cannot cover falls through to health, because a rule that refused damage at zero Mana would be a shield
with a meter, not a cost. The Mana it pays is not counted as Mana spent, so the rune cannot build Channel out of
being hit.

**Why the Oathkeeper's first bond is chosen by the game.** The brief rules out re-targeting at will, and a pick when
the fight opens would be a prompt that nobody can answer in a simulated fight. The hero with the lowest maximum health
is the one most likely to need a partner and is the same answer every time, so the player can plan around it.

**Why the bond reaches heroes and the judgment reaches allies.** The designer ruled "the whole party" for the Arbiter;
healing a companion is something the game already does, so the heal widens to every ally. The bond names one other
hero, and a companion is summoned mid-fight and can vanish, so the bond is kept on heroes by choice — widening it is
a ruling, not a repair.

**Why the Tracker's mark moves to the enemy with the most health, and the Arbiter's too.** The brief says the Tracker's
mark moves on its death. The body that will stand longest is where a mark keeps paying, and it needs no choice. The
Arbiter's judgment was given the same move so that neither engine goes dead after its first target; that half is a
ruling owed.

**Why the Skirmisher's bonus returns only after it is spent.** "Returns whenever no enemy has struck him for two
turns" describes a bonus coming back, so the count starts once it is gone. A blocked or parried blow reached him, so it
resets the count; a miss did not reach him, so it does not.

**Why the Medic heals the most wounded hero by share of health.** A share is how the game already picks the most
wounded, and it treats a Warrior and a Mage alike. The heal is five percent of the healed hero's own maximum, so the
number means the same thing on any body.

**Why the engine names never reach the player.** The designer ruled that only the rune names are player-facing. The
chip, the rule text, every float and every log line say the rune's noun, and the gate sweeps all four for the engine
names in any inflection, so "every third cast echoes" is caught as surely as "Echo".

**Why the proposed numbers are proposed.** The brief ruled half strength, every third cast, 25%, 5% and halved.
"Stronger for the rest of the fight", "returns as Mana", "heals the whole party for a share" and "enormous" came
without a figure, so each has one line in `Classes` and is the designer's to set.
