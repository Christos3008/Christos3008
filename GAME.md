# Starfall Isles

A Roblox pet simulator and tycoon. Open `StarfallIsles.rbxlx` in Roblox Studio and press **Play**.

## Before you publish

1. **File > Publish to Roblox**.
2. Set the server size to **12** or fewer (there are 12 foundry plots).
3. To test saving inside Studio, turn on **Game Settings > Security > Enable Studio Access to API Services**. Published servers save without it. Until it is on, Studio prints a warning and progress is not kept.
4. Set up the store (below). Items without an id are hidden in live servers; in Studio they show as TEST and are free to try.
5. Optional: add your UserId to `Config.DEV_USER_IDS` to get the test buttons in live servers. In Studio they always show at the bottom right.

## Making money

Everything for sale is listed in `src/shared/Catalog.luau` (in Studio: ReplicatedStorage > Shared > Catalog).

1. On the [Creator Dashboard](https://create.roblox.com/dashboard/creations), open your game and go to **Monetization**.
2. Create a **Pass** for each entry in `Catalog.Passes` and a **Developer Product** for each entry in `Catalog.Products`. The `price` in the file is only a suggestion; players see the price you set on the dashboard.
3. Paste each id over the `id = 0` next to it, then publish again.

You can start with a few items: VIP, Starter Pack and the gem packs are good first ones. Premium members get +10% coins. Eggs can't be bought with Robux.

**Robux-only pets.** Eight store pets and Founder's Fox (Starter Pack) come from nowhere else. They can't be traded, and they get stronger each time their owner reaches a new island.

**Luck.** Three passes that add up (+50%, +100%, +200%), luck potions and server-wide luck. Some countries restrict paid random items, so the game asks Roblox about each player and hides everything that sells luck where it isn't allowed. The egg window always shows the real odds; keep it that way, Roblox requires it for paid randomness.

## Egg odds

At normal luck. Change them in `Config.Rarities`.

| Tier | Chance | Power |
| --- | --- | --- |
| Common | 60% | x1 |
| Uncommon | 28% | x2 |
| Rare | 10% | x4 |
| Epic | 1.8% | x9 |
| Legendary | 0.19% | x25 |
| Mythic | 1 in 10,000 | x90 |
| Secret | 1 in 200,000 | x400 |
| Divine | 1 in 2,500,000 | x2,000 |

A Legendary is guaranteed after 400 hatches without one. Luck raises Rare and above, the rarest tiers most.

## How it plays

| System | What it does |
| --- | --- |
| Crystals | Pets attack by themselves; tapping adds damage and picks the target |
| Pets | 113 pets, each with its own shape: 12 eggs with 8 pets each, one per tier, and 17 exclusives. Levels, Golden and Rainbow fusing, 3 weather mutations |
| Islands | 12 islands, each with one egg themed to it |
| Foundry | A personal plot with 10 machines that earn while you play and while you're offline |
| Rebirth | Resets coins, islands and foundry for a permanent multiplier and Star Tokens |
| Skill tree | 78 skills on 6 branches, bought with Star Tokens from rebirths, meteors and the Pet Index |
| Events | Five kinds of weather, and a co-op Titan Meteor every 8 minutes |
| Rewards | 30-step quest line, daily quests, login streak, playtime gifts, pet index, codes |
| Social | Trading, global leaderboards |

Codes: `STARFALL`, `RELEASE`, `METEOR` (edit in `Config.Codes`).

## Changing things

- `src/shared/Config.luau`: every price, chance, reward and timer
- `src/shared/Pets.luau`: the pets, their tiers and colours; `PetLooks.luau` draws each one
- `src/shared/EggModel.luau`: the eggs
- `src/shared/Skills.luau`: the skill tree
- `src/shared/Catalog.luau`: the Robux store
- `src/shared/Landscape.luau`: the shape of the islands (terrain is made when the game starts; the flat discs in Studio are only a preview)
- `src/server/Systems`: game rules (the server decides everything)
- `src/client/Controllers`: interface and effects
- `tools/bake-map.luau`: generates the map

You can edit directly in Studio. To rebuild from source instead (this overwrites the place file, including edits made in Studio):

```
lune run tools/bake-map                 # only if the map or zone colours changed
rojo build -o StarfallIsles.rbxlx
lune run tests/run                      # plays the built file with simulated players
lune run tools/simulate                 # estimates how long progression takes
```
