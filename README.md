<img src="icon.png" width="128" align="right" alt="Logo: a grass block split by lava">

# Panic's Challenges

A Fabric modpack for beating Minecraft with friends while something goes wrong. It has 16 challenges, plus mods for speed, looks and comfort.

| Challenge | Id | What goes wrong |
|---|---|---|
| [Random Drops](https://github.com/navaneethkrishna30/random-drops) | `random-drops` | Every block drops one fixed random item, new in every run |
| [Damage Swap](https://github.com/navaneethkrishna30/damage-swap) | `damage-swap` | Take damage and you swap places with someone |
| [Shared Health](https://github.com/navaneethkrishna30/shared-health) | `shared-health` | One health bar for everyone. If one dies, all die |
| [Health Swap](https://github.com/navaneethkrishna30/shared-health) | `health-swap` | Health bars change owners every minute |
| [No Natural Regen](https://github.com/navaneethkrishna30/shared-health) | `no-natural-regen` | Food no longer heals you |
| [Shared Inventory](https://github.com/navaneethkrishna30/inventory-swap) | `shared-inventory` | Everyone uses the same inventory and armor |
| [Inventory Swap](https://github.com/navaneethkrishna30/inventory-swap) | `inventory-swap` | Inventories change owners every 3 minutes |
| [Random Explosions](https://github.com/navaneethkrishna30/random-explosions) | `tnt-timer`, `tnt-random`, `creeper-timer`, `creeper-random`, `charged-creeper-timer`, `charged-creeper-random` | Lit TNT or creepers appear on you, on a timer or at random |
| [Random Chunks](https://github.com/navaneethkrishna30/random-chunks) | `random-chunks` | Every chunk you enter turns into one random block |
| [Voice Block Deleter](https://github.com/navaneethkrishna30/voice-block-deleter) | `voice-block-deleter` | Say a block's name and it's gone |
| [Voice Mob Spawner](https://github.com/navaneethkrishna30/voice-block-deleter) | `voice-mob-spawner` | Say a mob's name and it spawns on everyone |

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

## License

[MIT](LICENSE.txt). You can freely use, copy, change and share this modpack, also in your own mods, modpacks and videos. In return, credit it with a link to this repository: <https://github.com/navaneethkrishna30/panics-challenges>. The license text has that link, so keep the text with every copy.

Every other mod in the pack keeps its own license and is downloaded from Modrinth.
