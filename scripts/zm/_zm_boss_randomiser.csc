// ============================================================================
// Boss Randomiser Mod — Client-Side Script
// ============================================================================
// Handles client-side visual effects and HUD registration.
// This file runs on each player's client (not the server).
//
// Author: Nawaz / Megabarn
// Version: 1.0.0
// ============================================================================

#using scripts\codescripts\struct;
#using scripts\shared\callbacks_shared;
#using scripts\shared\system_shared;

#namespace zm_boss_randomiser;

function autoexec __init__system__()
{
    system::register("zm_boss_randomiser", &__init__, undefined, undefined);
}

function __init__()
{
    // Client-side initialisation
    // Register any client-side FX or precache here

    // Precache FX for boss swap visual (optional — enhance later)
    // level._effect["boss_swap_flash"] = "fx/misc/fx_ui_yourfx";

    // Register client field for boss swap notification
    // This allows server to trigger client-side events
    // RegisterClientField("toplayer", "boss_swap_notify", 1, 2, "int", &on_boss_swap_notify);
}

// Called when the server triggers a boss swap notification
function on_boss_swap_notify(localClientNum, oldVal, newVal, bNewEnt, bInitialSnap, fieldName, bWasTimeJump)
{
    if (newVal == 1)
    {
        // Play a screen flash or sound effect on the client
        // This is where you'd add client-side juice

        // Example: screen flash
        // thread boss_swap_screen_flash(localClientNum);
    }
}

// Optional: dramatic screen flash when a boss is swapped
function boss_swap_screen_flash(localClientNum)
{
    // Flash the screen red briefly
    // SetVisionSetLerp("zm_dvision_flash", 0, 0.1);
    // wait 0.2;
    // SetVisionSetLerp("zm_dvision_flash", 0, 0);
}
