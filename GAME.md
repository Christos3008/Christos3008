# Starfall Isles

A Roblox pet simulator and tycoon. Open `StarfallIsles.rbxlx` in Roblox Studio and press **Play**.

## Before you publish

1. **File > Publish to Roblox**.
2. Set the server size to **12** or fewer (there are 12 foundry plots).
3. To test saving inside Studio, turn on **Game Settings > Security > Enable Studio Access to API Services**. Published servers save without it. Until it is on, Studio prints a warning and progress is not kept.
4. Set up the store (below). Items without an id are hidden in live servers; in Studio they show as TEST and are free to try.
5. Optional: add your UserId to `Config.DEV_USER_IDS` to get the test buttons in live servers. In Studio they always show at the bottom right.

## Making money

Everything for sale is listed in `src/shared/Catalog.luau` (in Studio: ReplicatedStorage > Shared > Catalog). On the [Creator Dashboard](https://create.roblox.com/dashboard/creations), open your game, go to **Monetization**, create the items, and paste each id over the `id = 0` next to it. Then publish again. The `price` in the file is only a suggestion; players see the price you set on the dashboard.

You don't need everything on day one. Good first ones: Starter Pack, VIP, Lucky Clover, the gem packs and Star Pass Volume 1. Anything without an id stays hidden.

| What | Create it as | Where the id goes |
| --- | --- | --- |
| 17 passes | Pass | `Catalog.Passes`, `id` |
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

- Roblox wants the odds of paid randomness shown as percentages. The egg window does that with the player's own luck included. Keep it.
- Some countries restrict paid random items. The game asks Roblox about each player and hides everything that sells luck, random pets or Luck Potions where it isn't allowed.
- Roblox also says who may trade bought things. Players without that permission can't trade, because gems and luck can be bought. Store, pack and Star Pass pets can never be traded.
- Eggs and coins can't be bought with Robux.

## How long it lasts

A simulated player who plays sensibly and pays nothing reaches Celestial Reach, the last island, after about **117 hours** of play. With every pass it takes about 72 hours.

| Island | Reached after | | Island | Reached after |
| --- | --- | --- | --- | --- |
| Coral Cove | 3 min | | Sugar Summit | 11 h |
| Amber Dunes | 6 min | | Storm Spire | 20 h |
| Frostpeak | 15 min | | Haunted Hollow | 35 h |
| Ember Caldera | 55 min | | Neon City | 69 h |
| Glowcap Mire | 2 h 20 min | | Celestial Reach | 117 h |
| Prism Hollow | 5 h 40 min | | | |

To change it, edit the island prices in `Config.Zones` and run `lune run tools/simulate`.

## Egg odds

At normal luck. Change them in `Config.Rarities`.

| Tier | Chance | Power |
| --- | --- | --- |
| Common | 60% | x1 |
| Uncommon | 28% | x2 |
| Rare | 10% | x4 |
| Epic | 1.8% | x9 |
| Legendary | 0.19% | x25 |
| Mythic | 0.01% | x90 |
| Secret | 0.0005% | x400 |
| Divine | 0.00004% | x2,000 |

A Legendary is guaranteed after 400 hatches without one. Luck raises Rare and above, the rarest tiers most.

## How it plays

| System | What it does |
| --- | --- |
| Crystals | Pets attack by themselves; tapping adds damage and picks the target |
| Pets | 118 pets, each with its own shape: 12 eggs with 8 pets each, one per tier, and 22 exclusives. Levels, Golden and Rainbow fusing, 3 weather mutations |
| Islands | 12 islands, each with one egg themed to it |
| Foundry | A personal plot with 10 machines that earn while you play and while you're offline |
| Rebirth | Resets coins, islands and foundry for a permanent multiplier and Star Tokens |
| Skill tree | 78 skills on 6 branches, bought with Star Tokens from rebirths, meteors and the Pet Index |
| Events | Five kinds of weather, and a co-op Titan Meteor every 8 minutes |
| Rewards | 45-step quest line, Star Pass, daily quests, login streak, playtime gifts, pet index, codes |
| Social | Trading, gifting, friend bonus, trails and auras, global leaderboards |

Codes: `STARFALL`, `RELEASE`, `METEOR` (edit in `Config.Codes`).

## Changing things

- `src/shared/Config.luau`: every price, chance, reward and timer
- `src/shared/Pets.luau`: the pets, their tiers and colours; `PetLooks.luau` draws each one
- `src/shared/EggModel.luau`: the eggs
- `src/shared/Skills.luau`: the skill tree
- `src/shared/Catalog.luau`: the Robux store
- `src/shared/StarPass.luau`: Star Pass levels and rewards
- `src/shared/Styles.luau`: trails and auras
- `src/shared/Landscape.luau`: the shape of the islands (terrain is made when the game starts; the flat discs in Studio are only a preview)
- `src/server/Systems`: game rules (the server decides everything)
- `src/client/Controllers`: interface and effects
- `tools/bake-map.luau`: generates the map

You can edit directly in Studio. To rebuild from source instead (this overwrites the place file, including edits made in Studio):

```
lune run tools/bake-map                 # only if the map or zone colours changed
rojo build -o StarfallIsles.rbxlx
lune run tests/run                      # plays the built file with simulated players
lune run tools/simulate 125 7           # estimates progression (hours to play, random seed)
```
