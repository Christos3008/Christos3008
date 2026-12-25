# Starfall Isles

A Roblox RNG game with pets, islands and a tycoon. Press the big **ROLL** button for a random pet, let your team fight monsters, and work through 36 islands in 3 worlds. Open `StarfallIsles.rbxl` in Roblox Studio and press **Play**.

## Before you publish

1. **File > Publish to Roblox**.
2. Set the server size to **12** or fewer (there are 12 foundry plots).
3. **Switch on Experience Settings > Security > Allow Mesh / Image APIs.** The sculpted pets, monsters, buildings and the painted interface are built by scripts while the game loads, and Roblox only allows that in published games with this switch. Without it players get the simpler look; everything still works.
4. To test saving inside Studio, turn on **Game Settings > Security > Enable Studio Access to API Services**. Published servers save without it. Until it is on, Studio prints a warning and progress is not kept.
5. Set up the store (below). Items without an id are hidden in live servers; in Studio they show as TEST and are free to try.
6. Optional: add your UserId to `Config.DEV_USER_IDS` to get the test buttons in live servers. In Studio they always show at the bottom right.

### Looking around quickly in Studio

The small **DEV** button at the bottom right opens test buttons. **Reveal** plays the animations of the rare pets one after the other (Legendary, Mythic, Secret, Divine, Exclusive, Inverted, Huge); **Machines** builds the whole foundry; **Dice** gives dice for the skill tree; **Island** unlocks the next island; **Coins**, **Gems**, **Tokens** and **Shards** fill your pockets; **Giant**, **Weather** and **Meteor** start an event; **Trips** brings your boats back; **Reset** starts over.

## Making money

Everything for sale is listed in `src/shared/Catalog.luau` (in Studio: ReplicatedStorage > Shared > Catalog). On the [Creator Dashboard](https://create.roblox.com/dashboard/creations), open your game, go to **Monetization**, create the items, and paste each id over the `id = 0` next to it. Then publish again. The `price` in the file is only a suggestion; players see the price you set on the dashboard.

You don't need everything on day one. Good first ones: Starter Pack, VIP, Lucky Clover, the gem packs and Star Pass Volume 1. Anything without an id stays hidden.

| What | Create it as | Where the id goes |
| --- | --- | --- |
| 18 passes | Pass; a finished picture for each one is in `assets/passes` (numbered like the list in the file) | `Catalog.Passes`, `id` |
| Packs, bundles, Star Pass, gems, potions, tokens, server boosts, store pets, 3 styles | Developer Product | `Catalog.Products`, `id` |
| Gifting a pass, pack, bundle, Star Pass volume or store pet | A second Developer Product with the same price | `giftId` of that item |
| Starfall Club (monthly) | Subscription | `Catalog.Club.id` (starts with `EXP-`) |
| Rewarded video ad (gives one Coin Potion) | Developer Product | the entry with `key = "ad"` |
| Private servers | Turn them on in the game's settings | set `Catalog.PRIVATE_SERVERS = true` |

Rewarded ads only work once Roblox accepts the game for them (public, 2,000+ visitors a month, and an ID-verified owner aged 13+).

**Packs** appear one at a time: Starter first, Explorer from island 4, Legend from island 8. Each holds a pet that comes from nowhere else.

**Star Pass.** 90 levels in 3 volumes. Everything a player does earns stars. The free row is for everyone; gold is bought per volume and also pays out levels already reached. It never expires and nothing in it is random. Edit `src/shared/StarPass.luau`.

**Server boosts** help everyone in the server: 2x luck, 2x coins, a gem party, a Starfall, a Titan Meteor.

**Styles** are 20 trails and auras, just for looks: some for gems, some for Robux, some from the Star Pass. Edit `src/shared/Styles.luau`.

**Friends** in the same server add +10% coins each, up to 3. Roblox subscribers earn +10% coins.

### Rules the game follows

- Roblox wants the odds of paid randomness shown as percentages. The Odds window (next to the ROLL button) does that, as "1 in X" and as a percentage, with the player's own luck included. Keep it.
- Some countries restrict paid random items. The game asks Roblox about each player and hides everything that sells luck, random pets or Luck Potions where it isn't allowed.
- Roblox also says who may trade bought things. Players without that permission can't trade, because gems and luck can be bought. Store, pack and Star Pass pets can never be traded.
- Rolling is always free. Rolls, coins and Boss Shards can't be bought with Robux.

## How long it lasts

A simulated player who plays sensibly and pays nothing reaches Genesis Core, the last island, after about **120 hours** of play (115 and 121 in two runs). That is 5 days without a break. With every pass it takes about 71 hours. It is an estimate: real players will differ. The simulated player rolls, fights, builds, does quests, buys upgrades, and spends part of its time fishing, looking for stars and forging charms.

| Island | Reached after | | Island | Reached after |
| --- | --- | --- | --- | --- |
| 2 Coral Cove | 4 min | | 13 Blossom Court (world 2) | 23 h |
| 3 Amber Dunes | 15 min | | 16 Toybox Town | 38 h |
| 4 Frostpeak | 39 min | | 20 Jade Temple | 52 h |
| 5 Ember Caldera | 2 h | | 25 Lunar Base (world 3) | 72 h |
| 7 Prism Hollow | 4 h 30 min | | 30 Viking Fjord | 92 h |
| 10 Haunted Hollow | 12 h | | 36 Genesis Core | 118 h |

To make it shorter or longer, run `lune run tools/tune <hours>` and paste the two lines it prints into `src/shared/Config.luau`.

## Roll odds

At normal luck. Every island's pets are rarer than the last one's, and every new island makes the player luckier for good.

| Tier | Island 1 | Island 36 | Power |
| --- | --- | --- | --- |
| Common | 1 in 1.7 | 1 in 1.5 | x1 |
| Uncommon | 1 in 3.6 | 1 in 3.1 | x2 |
| Rare | 1 in 10 | 1 in 1.1 million | x4 |
| Epic | 1 in 56 | 1 in 21 million | x9 |
| Legendary | 1 in 526 | 1 in 636 million | x25 |
| Mythic | 1 in 10,000 | 1 in 39 billion | x90 |
| Secret | 1 in 200,000 | 1 in 2.5 trillion | x400 |
| Divine | 1 in 2.5 million | 1 in 103 trillion | x2,000 |

On top of that every pull can be special, and the odds multiply: Shiny 1 in 25, Golden 1 in 200, Rainbow 1 in 2,500, Inverted 1 in 100,000, Big 1 in 50, Huge 1 in 5,000.

Every 10th roll has 2x luck and every 100th has 5x; the skill tree makes both come sooner and adds Comet Rolls with 25x luck. A Legendary or better is guaranteed after 400 pets without one. Change all of this in `Config.Rarities`, `Config.Variants`, `Config.Sizes` and `Config.Roll`.

## How it plays

| System | What it does |
| --- | --- |
| Rolling | Free, every 3 seconds at first and faster with upgrades. Auto Roll is the first big upgrade of the skill tree. A new player's third roll is always Rare or better |
| Reveals | A star climbs from tier to tier and nobody knows where it stops. Legendary, Mythic, Secret, Divine, Exclusive, Inverted and Huge pets each have their own ending; the rarer, the longer. A tap skips it, and players choose in the settings from which tier they want to see it. The rarest pulls also put a pillar of light around the player and a banner on everyone's screen |
| Pets | 327 pets, each with its own shape: 36 islands with 8 each, one per tier, and 39 exclusives. Levels, fusing (Shiny, Golden, Rainbow), 8 enchants, 9 weather mutations. Their wings, legs, ears and tails move |
| Monsters | Pets fight by themselves; tapping adds damage and picks the target. Each island has its own monster in 4 kinds, plus a giant that visits every 5 minutes and drops Boss Shards for enchanting |
| Islands | 36 islands in 3 worlds joined by portals. Each has mastery stars and a hidden chest that opens once a day |
| Foundry | A personal plot with 30 machines on 3 decks, each with its own look, that earn while you play and while you're offline |
| Fishing | A pond on every island and the harbour: 104 fish, 8 rods, a reeling game, records by weight, and pearls to spend at the harbour shop |
| Expeditions | Spare pets sail out on trips of half an hour to 8 hours, also while the player is offline, and bring back materials, gems and postcards. Captains level up and more boats unlock |
| Rift Raids | Up to a full server fights waves of monsters and a boss in its own arena. Raids give Rift Dust and gems |
| Charms | 12 charms, forged and improved from the materials of fishing, raids, races and monsters. Up to 3 are worn at once |
| Races | Hoverboards race nine courses over the sea, three in every world, through rings and boost orbs for medals. Boards come from gems, pearls and the store |
| Lost Stars | 108 hidden stars, three on every island |
| Awards | 27 awards with titles to wear over your head |
| Rebirth | Costs the coins, the foundry and the newest 6 islands, and gives a permanent multiplier and Star Tokens |
| Skill tree | The button next to ROLL opens a web of 249 upgrades that starts small and grows with everything you buy: coins, luck, power, faster rolls, more pets, Auto Roll, automatic punches, jackpots, bonus rolls and more. They cost coins, gems or dice (one die per rolled pet) and stay through every rebirth. Three more pages hold 234 star skills, one page per world, for Star Tokens |
| First minutes | A glove points at the next button during the first quests, and keeps quiet when the player is doing fine |
| Events | 15 kinds of weather, and a co-op Titan Meteor every 8 minutes |
| Rewards | 167-step quest line, Star Pass, daily quests, login streak, playtime gifts, 60 index milestones, codes |
| Social | Trading, gifting, friend bonus, trails and auras, global leaderboards |

Codes: `STARFALL`, `RELEASE`, `METEOR`, `ROLL`, `DREAMTIDE`, `BEYOND` (edit in `Config.Codes`).

Each world has five songs from Roblox's own free music library, listed in `Config.Music`. Players can switch music and sounds off separately.

## Changing things

- `src/shared/Config.luau`: every price, chance, reward and timer
- `src/shared/Pets.luau`: the pets, their tiers and colours; the `PetLooks` files draw each one, and `tools/sculpt/coats.luau` says which get tufts of fur
- `src/shared/MonsterModel.luau` and `MachineModel.luau`: the monsters and the foundry machines
- `src/shared/Tree.luau`: the lines and prices of the upgrade web. `TreeNodes.luau` (where each node stands) is written by `tools/tree/grow.py`; change the lines there and run it again
- `src/shared/Skills.luau`: the star skills
- `src/shared/Fish.luau`, `Trips.luau`, `Raid.luau`, `Charms.luau`, `Race.luau`, `LostStars.luau`, `Awards.luau`: one file per activity
- `src/shared/Catalog.luau`: the Robux store
- `src/shared/StarPass.luau`: Star Pass levels and rewards
- `src/shared/Styles.luau`: trails and auras
- `src/shared/Landscape.luau`: the shape of the islands (terrain is made when the game starts; the flat discs in Studio are only a preview)
- `src/server/Systems`: game rules (the server decides everything)
- `src/client/Controllers`: interface and effects
- `tools/bake-map.luau`: generates the map

You can edit directly in Studio. To rebuild from source instead (this overwrites the place file, including edits made in Studio):

```
rojo build -o StarfallIsles.rbxl
for t in tests/*.luau; do [ $t = tests/harness.luau ] || lune run ${t%.luau}; done   # plays the built file with simulated players
lune run tools/simulate 125 7           # estimates progression (hours to play, random seed)
```

The artwork is made by programs too. Run these before `rojo build`, and only after changing what they draw:

```
tools/map/build.sh                      # the map: a simple version, and the sculpted models shown close by
tools/sculpt/build.sh                   # pets and monsters
tools/art/build.sh all                  # icons, buttons and frames of the interface
```

They need g++, lune, node with Playwright and three.js, and Python with Pillow, numpy and imagequant.
