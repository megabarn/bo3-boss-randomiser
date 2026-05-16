// ============================================================================
// Boss Randomiser Mod for Black Ops 3 Zombies
// ============================================================================
// When a boss zombie spawns, it gets replaced with a random boss from the pool.
// Works on stock maps + custom maps with standard boss archetypes.
//
// Author: Nawaz / Megabarn
// Version: 1.0.0
// ============================================================================

#using scripts\codescripts\struct;
#using scripts\shared\callbacks_shared;
#using scripts\shared\system_shared;
#using scripts\shared\util_shared;
#using scripts\shared\hud_util_shared;
#using scripts\shared\hud_message_shared;
#using scripts\shared\array_shared;
#using scripts\zm\_zm_utility;
#using scripts\zm\_zm_spawner;

#insert scripts\shared\shared.gsh;
#insert scripts\zm\_zm_utility.gsh;

#namespace zm_boss_randomiser;

// ============================================================================
// CONFIGURATION — Tweak these to your liking
// ============================================================================

// Set to true to enable debug messages on screen
#define DEBUG_MODE              true

// Minimum round before randomiser kicks in (let players settle in first)
#define MIN_RANDOMISER_ROUND    1

// Set to false to disable specific bosses from the pool
// Native bosses (included with base game + Chronicles)
#define ENABLE_MARGWA           true
#define ENABLE_PANZER           true

// Community-ported bosses (require downloaded asset packs)
// Set these to true ONLY after you've installed the corresponding asset pack
#define ENABLE_BRUTUS           false
#define ENABLE_AVOGADRO         false
#define ENABLE_NAPALM           false
#define ENABLE_ELEMENTAL        false

// ============================================================================
// SYSTEM REGISTRATION
// ============================================================================

function autoexec __init__system__()
{
    system::register("zm_boss_randomiser", &__init__, undefined, undefined);
}

function __init__()
{
    // Initialise the boss pool
    init_boss_pool();

    // Register the spawn callback — this fires every time a zombie spawns
    callback::on_spawned(&on_zombie_spawned);

    // Track stats
    level.boss_randomiser_swaps = 0;
    level.boss_randomiser_enabled = true;

    if (DEBUG_MODE)
        iprintlnbold("^2[BOSS RANDOMISER] ^7Loaded! " + level.boss_pool.size + " bosses in pool.");
}

// ============================================================================
// BOSS POOL SETUP
// ============================================================================

function init_boss_pool()
{
    level.boss_pool = [];

    // Known boss archetypes — these are what we detect and replace
    level.boss_archetypes = [];
    level.boss_archetypes[level.boss_archetypes.size] = "margwa";
    level.boss_archetypes[level.boss_archetypes.size] = "panzersoldier";
    level.boss_archetypes[level.boss_archetypes.size] = "mechz";
    level.boss_archetypes[level.boss_archetypes.size] = "thrasher";
    level.boss_archetypes[level.boss_archetypes.size] = "mangler";
    level.boss_archetypes[level.boss_archetypes.size] = "keeper";
    level.boss_archetypes[level.boss_archetypes.size] = "brutus";
    level.boss_archetypes[level.boss_archetypes.size] = "avogadro";

    // Build the pool of available replacement bosses
    // Each entry has: name, display_name, spawn_function, difficulty

    // --- NATIVE BOSSES (base game + Chronicles) ---

    if (ENABLE_MARGWA)
    {
        add_boss_to_pool(
            "margwa",               // internal name
            "^1MARGWA",             // display name (red)
            &spawn_margwa,          // spawn function reference
            3                       // difficulty (1-5)
        );
    }

    if (ENABLE_PANZER)
    {
        add_boss_to_pool(
            "panzer",
            "^3PANZERSOLDAT",       // yellow
            &spawn_panzer,
            4
        );
    }

    // --- COMMUNITY-PORTED BOSSES (require downloaded asset packs) ---

    if (ENABLE_BRUTUS)
    {
        add_boss_to_pool(
            "brutus",
            "^5BRUTUS",             // cyan
            &spawn_brutus,
            3
        );
    }

    if (ENABLE_AVOGADRO)
    {
        add_boss_to_pool(
            "avogadro",
            "^4AVOGADRO",           // blue
            &spawn_avogadro,
            2
        );
    }

    if (ENABLE_NAPALM)
    {
        add_boss_to_pool(
            "napalm",
            "^6NAPALM ZOMBIE",      // pink/magenta
            &spawn_napalm,
            3
        );
    }

    if (ENABLE_ELEMENTAL)
    {
        add_boss_to_pool(
            "elemental",
            "^1ELEMENTAL ^7ZOMBIE",
            &spawn_elemental,
            2
        );
    }
}

function add_boss_to_pool(name, display_name, spawn_func, difficulty)
{
    boss = SpawnStruct();
    boss.name = name;
    boss.display_name = display_name;
    boss.spawn_func = spawn_func;
    boss.difficulty = difficulty;

    level.boss_pool[level.boss_pool.size] = boss;
}

// ============================================================================
// BOSS DETECTION — Runs on every zombie spawn
// ============================================================================

function on_zombie_spawned()
{
    self endon("death");

    // Wait a frame to let the zombie fully initialise
    wait 0.1;

    // Only run if randomiser is enabled
    if (!IsDefined(level.boss_randomiser_enabled) || !level.boss_randomiser_enabled)
        return;

    // Don't randomise before minimum round
    if (IsDefined(level.round_number) && level.round_number < MIN_RANDOMISER_ROUND)
        return;

    // Check if this zombie is a boss type
    if (!is_boss_zombie(self))
        return;

    // We've got a boss! Time to randomise.
    original_archetype = "";
    if (IsDefined(self.archetype))
        original_archetype = self.archetype;
    else if (IsDefined(self.animname))
        original_archetype = self.animname;

    original_pos = self.origin;
    original_angles = self.angles;

    if (DEBUG_MODE)
        iprintlnbold("^2[BOSS RANDOMISER] ^7Detected boss: ^1" + original_archetype);

    // Need at least 2 bosses in pool to do a swap (original + at least 1 replacement)
    if (level.boss_pool.size < 2)
    {
        if (DEBUG_MODE)
            iprintlnbold("^2[BOSS RANDOMISER] ^7Not enough bosses in pool to randomise.");
        return;
    }

    // Pick a random replacement (excluding the original type)
    replacement = get_random_boss(original_archetype);

    if (!IsDefined(replacement))
    {
        if (DEBUG_MODE)
            iprintlnbold("^2[BOSS RANDOMISER] ^7No valid replacement found.");
        return;
    }

    // Kill the original boss
    if (IsAlive(self))
    {
        self DoDamage(self.health + 10000, self.origin, undefined, undefined, "none");
    }

    // Small delay to let the death process
    wait 0.5;

    // Spawn the replacement
    if (DEBUG_MODE)
        iprintlnbold("^2[BOSS RANDOMISER] ^7Spawning: " + replacement.display_name);

    // Call the boss-specific spawn function
    replacement [[replacement.spawn_func]](original_pos, original_angles);

    // Announce to all players
    announce_boss_swap(original_archetype, replacement);

    // Track stats
    level.boss_randomiser_swaps++;
}

// ============================================================================
// BOSS IDENTIFICATION
// ============================================================================

function is_boss_zombie(zombie)
{
    if (!IsDefined(zombie))
        return false;

    // Method 1: Check archetype against known boss list
    if (IsDefined(zombie.archetype))
    {
        archetype = ToLower(zombie.archetype);
        for (i = 0; i < level.boss_archetypes.size; i++)
        {
            if (archetype == level.boss_archetypes[i])
                return true;
        }
    }

    // Method 2: Check animname for boss indicators
    if (IsDefined(zombie.animname))
    {
        animname = ToLower(zombie.animname);
        if (animname != "zombie" && animname != "zombie_dog" && animname != "parasite")
        {
            // If it's not a standard zombie type, it might be a boss
            // Check health as a secondary signal — bosses have way more HP
            if (IsDefined(zombie.health) && zombie.health > 5000)
                return true;
        }
    }

    // Method 3: Heuristic — very high health is almost always a boss
    if (IsDefined(zombie.health) && zombie.health > 10000)
        return true;

    return false;
}

// ============================================================================
// RANDOM SELECTION
// ============================================================================

function get_random_boss(exclude_archetype)
{
    // Build a filtered pool excluding the original boss type
    filtered_pool = [];

    for (i = 0; i < level.boss_pool.size; i++)
    {
        boss = level.boss_pool[i];

        // Skip the boss type we're replacing (don't swap Margwa for Margwa)
        if (IsDefined(exclude_archetype) && boss.name == exclude_archetype)
            continue;

        filtered_pool[filtered_pool.size] = boss;
    }

    if (filtered_pool.size == 0)
        return undefined;

    // Pick a random one
    random_index = RandomInt(filtered_pool.size);
    return filtered_pool[random_index];
}

// ============================================================================
// BOSS SPAWN FUNCTIONS
// Each function takes (position, angles) and spawns the boss there
// ============================================================================

// --- MARGWA (Native — Shadows of Evil) ---
function spawn_margwa(pos, angles)
{
    // The Margwa uses the archetype spawner system
    // We spawn it at the given position using the AI spawner
    if (IsDefined(level.margwa_spawners) && level.margwa_spawners.size > 0)
    {
        margwa = zm_utility::spawn_zombie(level.margwa_spawners[0]);
        if (IsDefined(margwa))
        {
            margwa ForceTeleport(pos, angles);
        }
    }
    else
    {
        // Fallback: try to spawn via the archetype system directly
        margwa = SpawnActor("spawner", pos, "archetype_margwa");
        if (IsDefined(margwa))
        {
            margwa.angles = angles;
        }

        if (DEBUG_MODE)
            iprintlnbold("^2[BOSS RANDOMISER] ^1Warning: ^7Margwa spawner not found on this map. Using fallback.");
    }
}

// --- PANZERSOLDAT (Native — Origins / Der Eisendrache) ---
function spawn_panzer(pos, angles)
{
    if (IsDefined(level.mechz_spawners) && level.mechz_spawners.size > 0)
    {
        panzer = zm_utility::spawn_zombie(level.mechz_spawners[0]);
        if (IsDefined(panzer))
        {
            panzer ForceTeleport(pos, angles);
        }
    }
    else if (IsDefined(level.panzer_spawners) && level.panzer_spawners.size > 0)
    {
        panzer = zm_utility::spawn_zombie(level.panzer_spawners[0]);
        if (IsDefined(panzer))
        {
            panzer ForceTeleport(pos, angles);
        }
    }
    else
    {
        if (DEBUG_MODE)
            iprintlnbold("^2[BOSS RANDOMISER] ^1Warning: ^7Panzer spawner not found on this map.");
    }
}

// --- BRUTUS (Community Port — NSZ) ---
// Requires: NSZ Brutus asset pack installed
function spawn_brutus(pos, angles)
{
    // NSZ Brutus uses its own spawn function
    // The function spawns Brutus at a defined spawn struct location
    // We'll call the spawn and then teleport to our desired position

    // Try NSZ spawn function
    if (IsDefined(level.nsz_brutus_loaded) && level.nsz_brutus_loaded)
    {
        // NSZ pattern: brutus::spawn_brutus() spawns at predefined locations
        // We override after spawn
        thread brutus_spawn_and_move(pos, angles);
    }
    else
    {
        if (DEBUG_MODE)
            iprintlnbold("^2[BOSS RANDOMISER] ^1Warning: ^7Brutus asset pack not installed!");
    }
}

function brutus_spawn_and_move(pos, angles)
{
    // Wait for the next brutus to spawn
    level waittill("brutus_spawned", brutus);

    if (IsDefined(brutus))
    {
        brutus ForceTeleport(pos, angles);
    }
}

// --- AVOGADRO (Community Port — Mike's Assets) ---
// Requires: Avogadro asset pack installed
function spawn_avogadro(pos, angles)
{
    if (IsDefined(level.avogadro_loaded) && level.avogadro_loaded)
    {
        // Mike's Avogadro: thread zm_ai_avogadro::avogadro_spawn();
        // The spawn function handles everything internally
        // We'll need to hook into it to teleport after spawn

        thread avogadro_spawn_and_move(pos, angles);
    }
    else
    {
        if (DEBUG_MODE)
            iprintlnbold("^2[BOSS RANDOMISER] ^1Warning: ^7Avogadro asset pack not installed!");
    }
}

function avogadro_spawn_and_move(pos, angles)
{
    // Wait for the avogadro to appear in the world
    wait 1;
    avo = GetClosestEntity(pos, "avogadro");
    if (IsDefined(avo))
    {
        avo ForceTeleport(pos, angles);
    }
}

// --- NAPALM ZOMBIE (Community Port — shippuden1592) ---
// Requires: Napalm Zombie V1.1 asset pack installed
function spawn_napalm(pos, angles)
{
    if (IsDefined(level.napalm_loaded) && level.napalm_loaded)
    {
        // shippuden's system uses can_spawn_mech() pattern
        // We trigger a spawn and teleport
        thread napalm_spawn_and_move(pos, angles);
    }
    else
    {
        if (DEBUG_MODE)
            iprintlnbold("^2[BOSS RANDOMISER] ^1Warning: ^7Napalm asset pack not installed!");
    }
}

function napalm_spawn_and_move(pos, angles)
{
    // Placeholder — exact implementation depends on the napalm port's spawn API
    wait 1;
    if (DEBUG_MODE)
        iprintlnbold("^2[BOSS RANDOMISER] ^7Napalm spawn triggered at " + pos);
}

// --- ELEMENTAL ZOMBIES (Community Port — Mike's Assets) ---
function spawn_elemental(pos, angles)
{
    if (IsDefined(level.elemental_loaded) && level.elemental_loaded)
    {
        thread elemental_spawn_and_move(pos, angles);
    }
    else
    {
        if (DEBUG_MODE)
            iprintlnbold("^2[BOSS RANDOMISER] ^1Warning: ^7Elemental Zombies asset pack not installed!");
    }
}

function elemental_spawn_and_move(pos, angles)
{
    wait 1;
    if (DEBUG_MODE)
        iprintlnbold("^2[BOSS RANDOMISER] ^7Elemental spawn triggered at " + pos);
}

// ============================================================================
// HUD / ANNOUNCEMENTS
// ============================================================================

function announce_boss_swap(original, replacement)
{
    // Show a dramatic announcement to all players
    players = GetPlayers();

    for (i = 0; i < players.size; i++)
    {
        player = players[i];
        player thread show_boss_announcement(original, replacement);
    }
}

function show_boss_announcement(original, replacement)
{
    self endon("disconnect");
    self endon("death");

    // Top line: "BOSS RANDOMISED!"
    title_hud = NewClientHudElem(self);
    title_hud.foreground = true;
    title_hud.fontscale = 2.0;
    title_hud.sort = 1;
    title_hud.hidewheninmenu = true;
    title_hud.alignx = "center";
    title_hud.aligny = "middle";
    title_hud.horzalign = "center";
    title_hud.vertalign = "middle";
    title_hud.x = 0;
    title_hud.y = -60;
    title_hud.alpha = 0;
    title_hud.color = (1, 0.2, 0.2); // Red
    title_hud SetText("BOSS RANDOMISED!");
    title_hud FadeOverTime(0.3);
    title_hud.alpha = 1;

    // Bottom line: replacement boss name
    name_hud = NewClientHudElem(self);
    name_hud.foreground = true;
    name_hud.fontscale = 1.5;
    name_hud.sort = 1;
    name_hud.hidewheninmenu = true;
    name_hud.alignx = "center";
    name_hud.aligny = "middle";
    name_hud.horzalign = "center";
    name_hud.vertalign = "middle";
    name_hud.x = 0;
    name_hud.y = -30;
    name_hud.alpha = 0;
    name_hud.color = (1, 1, 1); // White

    // Build the display text
    display_text = replacement.display_name + " ^7INCOMING!";
    name_hud SetText(display_text);

    wait 0.3;
    name_hud FadeOverTime(0.3);
    name_hud.alpha = 1;

    // Hold for 3 seconds
    wait 3;

    // Fade out
    title_hud FadeOverTime(1);
    title_hud.alpha = 0;
    name_hud FadeOverTime(1);
    name_hud.alpha = 0;

    wait 1.2;

    // Clean up
    title_hud Destroy();
    name_hud Destroy();
}

// ============================================================================
// DEBUG / ADMIN COMMANDS
// ============================================================================

function debug_print(msg)
{
    if (DEBUG_MODE)
        iprintlnbold("^2[BR] ^7" + msg);
}

function debug_force_swap()
{
    // Force a random boss spawn at the host player's position
    // Useful for testing without waiting for boss rounds
    players = GetPlayers();
    if (players.size > 0)
    {
        player = players[0];
        pos = player.origin + (0, 100, 0); // Spawn 100 units in front
        angles = player.angles;

        replacement = level.boss_pool[RandomInt(level.boss_pool.size)];
        iprintlnbold("^2[BOSS RANDOMISER] ^7Force spawning: " + replacement.display_name);
        replacement [[replacement.spawn_func]](pos, angles);
    }
}
