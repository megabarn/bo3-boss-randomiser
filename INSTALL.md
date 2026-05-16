# Boss Randomiser — Installation Guide

## Quick Start (For Testing with Native Bosses Only)

This gets you running with just the Margwa and Panzersoldat (no downloads needed).

### Step 1: Copy the mod folder
Copy the entire `zm_boss_randomiser` folder to:
```
C:\Program Files (x86)\Steam\steamapps\common\Call of Duty Black Ops III\mods\zm_boss_randomiser\
```

Your folder structure should look like:
```
Call of Duty Black Ops III/
└── mods/
    └── zm_boss_randomiser/
        ├── scripts/
        │   └── zm/
        │       ├── _zm_boss_randomiser.gsc
        │       └── _zm_boss_randomiser.csc
        ├── zone_source/
        │   ├── zm_boss_randomiser.zone
        │   └── zm_boss_randomiser.csv
        ├── workshop_description.md
        ├── INSTALL.md  (this file)
        └── README.md
```

### Step 2: Compile the mod
1. Open **BO3 Mod Tools Launcher** (Steam → Tools → Call of Duty: Black Ops III - Mod Tools)
2. In the Launcher, you should see `zm_boss_randomiser` listed under Mods
3. Tick the checkbox next to it
4. Click **Build** to compile
5. Click **Link** to link (or Build+Link if available)

### Step 3: Test
1. Launch **Black Ops III** (the game, not the tools)
2. Go to **Mods** menu
3. Select **zm_boss_randomiser**
4. Start a Zombies match on any map
5. Use console command `devmap zm_zod` for fastest testing on Shadows of Evil
6. Use `god` for god mode, and play until a boss round
7. Watch for the "[BOSS RANDOMISER] Detected boss:" message

### Step 4: Debug
If something doesn't work:
- Check the console for error messages (press `~` to open console)
- Look for lines starting with `[BOSS RANDOMISER]`
- Common issues:
  - "Unresolved external" = missing #using reference
  - "Bad token" = syntax error in the .gsc file
  - Game crash on boss spawn = client field mismatch (check .csc file)

---

## Adding Community-Ported Bosses

### Adding Brutus (NSZ)
1. Download from: https://mega.nz/#!k0VUhRTC!H7szCc9_GjYOFIVqI5Wp1J8wXwRAhcGsJzOuliYf1W4
2. Extract and copy the `_NSZ` folder into your mod's `scripts/` directory
3. Copy the sound files to `share/raw/sound/aliases/`
4. Open `_zm_boss_randomiser.gsc`:
   - Change `#define ENABLE_BRUTUS false` to `#define ENABLE_BRUTUS true`
   - Add `#using scripts\_NSZ\nsz_brutus;` near the top
5. Open `zm_boss_randomiser.zone`:
   - Uncomment all lines in the "NSZ Brutus" section
6. Add the sound aliases to `useraliases.csv` (included in NSZ download)
7. Recompile (Build + Link)

### Adding Avogadro (Mike's Assets)
1. Download from: https://www.mediafire.com/file/wmc327kz4u4o401/Avogadro.rar/file
2. Extract and copy script files to your mod's `scripts/zm/` directory
3. Open `_zm_boss_randomiser.gsc`:
   - Change `#define ENABLE_AVOGADRO false` to `#define ENABLE_AVOGADRO true`
   - Add `#using scripts\zm\zm_ai_avogadro;` near the top
4. Open `zm_boss_randomiser.zone`:
   - Uncomment the Avogadro section
5. Follow any additional instructions in the Avogadro pack's README
6. Recompile

### Adding Panzer Soldat V1.5 (shippuden1592)
1. Download from: https://www.mediafire.com/file/nrn3wl14c95yi5s/%5BBO1%5D_Panzer_Soldat_V1.5.rar/file
2. Also download shippuden_utility.gsc from: https://www.mediafire.com/folder/cioz0guch9xqw/Util
3. Follow shippuden1592's installation instructions included in the download
4. Open `zm_boss_randomiser.zone`:
   - Uncomment: `include,ai_zombie_mech`
5. Recompile

### Adding Napalm Zombie (shippuden1592)
1. Download from UGX-Mods: https://www.ugx-mods.com/forum/models/125/napalm-zombie-v1-1/21101/
2. Follow the included installation instructions
3. Open `_zm_boss_randomiser.gsc`:
   - Change `#define ENABLE_NAPALM false` to `#define ENABLE_NAPALM true`
4. Add zone entries per the pack's README
5. Recompile

---

## Console Commands for Testing

| Command | Effect |
|---------|--------|
| `devmap zm_zod` | Load Shadows of Evil in dev mode |
| `devmap zm_castle` | Load Der Eisendrache in dev mode |
| `devmap zm_genesis` | Load Revelations in dev mode |
| `god` | God mode (can't die) |
| `noclip` | Fly through walls |
| `timescale 3` | Speed up gameplay 3x |
| `developer 1` | Enable developer messages |

---

## Troubleshooting

### "Unresolved external" error
You're referencing a function that doesn't exist. This usually means:
- A community boss pack isn't installed but its `#define ENABLE_X` is set to true
- A `#using` statement points to a file that doesn't exist

### Game crashes on boss round
Most likely a client field mismatch. Check that:
- Both `.gsc` and `.csc` files are compiled
- You haven't added server-side-only functions to the `.csc` file

### Boss spawns but doesn't move
The boss's AI might not have a valid NavMesh path on this map. This is expected for some boss/map combinations — it's part of the chaos!

### "Margwa spawner not found on this map"
Normal — the Margwa spawner only exists on Shadows of Evil. The randomiser will skip Margwa as a replacement option on maps without its spawner.
