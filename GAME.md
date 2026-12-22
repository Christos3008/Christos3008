# Starfall Isles

A Roblox pet simulator and tycoon. Open `StarfallIsles.rbxlx` in Roblox Studio and press **Play**.

## Before you publish

1. **File > Publish to Roblox**.
2. Set the server size to **12** or fewer (there are 12 foundry plots).
3. To test saving inside Studio, turn on **Game Settings > Security > Enable Studio Access to API Services**. Published servers save without it. Until it is on, Studio prints a warning and progress is not kept.
4. Optional game passes: create them on the Creator Dashboard and paste their ids into `Config.Passes`. While an id is `0` the pass is hidden, and Auto Hatch is free for everyone.
5. Optional: add your UserId to `Config.DEV_USER_IDS` to get the test buttons in live servers. In Studio they always show at the bottom right.

## How it plays

| System | What it does |
| --- | --- |
| Crystals | Pets attack by themselves; tapping adds damage and picks the target |
| Pets | 51 pets, 6 egg rarities plus meteor exclusives, levels, Golden and Rainbow fusing, 3 weather mutations |
| Islands | 8 islands, each with its own egg |
| Foundry | A personal plot with 10 machines that earn while you play and while you're offline |
| Rebirth | Resets coins, islands and foundry for a permanent multiplier and Star Tokens (talents) |
| Events | Five kinds of weather, and a co-op Titan Meteor every 8 minutes |
| Rewards | 25-step quest line, daily quests, login streak, playtime gifts, pet index, codes |
| Social | Trading, global leaderboards |

Codes: `STARFALL`, `RELEASE`, `METEOR` (edit in `Config.Codes`).

## Changing things

- `src/shared/Config.luau`: every price, chance, reward and timer
- `src/shared/Pets.luau`: the pets and their looks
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
