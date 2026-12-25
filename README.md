<img src="icon.png" width="128" align="right" alt="Logo: a grass block split by lava">

# Panic's Challenges

A Fabric modpack for beating Minecraft with friends while something goes wrong. It has 16 challenges, plus mods for speed, looks and comfort.

| Challenge | Id | What goes wrong |
|---|---|---|
| Random Drops | `random-drops` | Every block drops one fixed random item, new in every run |
| Damage Swap | `damage-swap` | Take damage and you swap places with someone |
| Shared Health | `shared-health` | One health bar for everyone. If one dies, all die |
| Health Swap | `health-swap` | Health bars change owners every minute |
| No Natural Regen | `no-natural-regen` | Food no longer heals you |
| Shared Inventory | `shared-inventory` | Everyone uses the same inventory and armor |
| Inventory Shuffle | `inventory-shuffle` | Inventories change owners every 3 minutes |
| Random Explosions | `tnt-timer`, `tnt-random`, `creeper-timer`, `creeper-random`, `charged-creeper-timer`, `charged-creeper-random` | Lit TNT or creepers appear on you, on a timer or at random |
| Random Chunks | `random-chunks` | Every chunk you enter turns into one random block |
| Voice Block Deleter | `voice-block-deleter` | Say a block's name and it's gone |
| Mob Names | `mob-names` | Say a mob's name and it spawns on everyone |

## Play

1. Import the `.mrpack` file in the [Modrinth App](https://modrinth.com/app). The first start downloads the speech model for the two voice challenges once (about 660 MB).
2. For a server, use the same `.mrpack` if your host can read it. Or run `build.ps1`, which also makes a ready server zip with its own `README.txt`. Players need the pack too, for the voice challenges and for the list at the top right.
3. Use a new world and pick a challenge. All are off at first.

| Command | What it does |
|---|---|
| `/challenge` | Lists all challenges. Hover over a name to see what it does, click to start or stop it |
| `/challenge start <id>` | On for everyone |
| `/challenge start <id> <players>` | For these players only, so everyone can have a different one |
| `/challenge set <id> <number>` | Changes its seconds, chance or limit |
| `/challenge pause <id>`, `/challenge resume <id>` | Takes a break |
| `/challenge stop all` | Everything off |

Challenges can run together.

## Build

`build.ps1` reads `pack.json`, gets the other mods from Modrinth and makes both files. Put the jars of the challenge mods into `mods` first.

The challenge mods are MIT licensed. Every other mod keeps its own license and is downloaded from Modrinth.
