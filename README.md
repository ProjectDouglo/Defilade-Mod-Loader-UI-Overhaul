# Defilade - Mod Loader & UI Overhaul

Adds a **MODS** screen to Defilade, so you can add mods and switch them on and off.
Also here: **Doug's Menu UI**, a mod that makes the game's menus clearer.

Windows only. Made for Defilade Early Access v0.1.261. What's new in each update: [CHANGELOG.md](CHANGELOG.md).

## Install the mod loader (2 steps)

1. Download this repository (green **Code** button > **Download ZIP**) and unzip it.
2. Open Defilade's game folder: in Steam, right-click Defilade > **Manage** > **Browse local files**.
   Drag everything from the **Defilade Mod Loader** folder into it, then double-click
   **INSTALL MOD LOADER.bat**.

That's it. Start Defilade as usual: MODS is now on the main menu and in the in-game Esc menu.
A `mods` folder is in the game folder: that's where mods go.

After a game update, Steam may undo the install. If MODS has gone, double-click
**INSTALL MOD LOADER.bat** again. Your mods and settings are kept.

## Add a mod

1. Put the mod's `.zip` file in the `mods` folder (don't unzip it).
2. Start Defilade, open **MODS** and switch the mod on.

You can also use **INSTALL FROM ZIP** on the MODS screen. A newer `.zip` of a mod you already
have updates it the next time you start the game.

## What the mod loader does

- MODS screen on the main menu and the in-game Esc menu.
- Every mod has an on/off switch. New mods start switched off; whatever you choose is
  remembered every time you play, also after a mod updates.
- Search: type to find a mod by name or description.
- **LOGS** tab: shows any errors or warnings from mods, to copy into a bug report.
- **INSTALL FROM ZIP**, **OPEN MODS FOLDER** and **RELOAD** buttons.
- **INSPECTOR** tab (for people making mods): records how any game screen is built.
  Switch it on in that tab; press F8 in game to record a screen.

## Uninstall

Double-click **UNINSTALL MOD LOADER.bat** in the game folder. The game is back to normal;
delete the `mods` folder too if you like. Steam's **Verify integrity of game files** also
puts the game back to normal.

## Doug's Menu UI (`dougs_menu_ui.zip`)

A cleaner, clearer menu from the title screen to the match, with every mode and setting
explained. Install it like any mod: put `dougs_menu_ui.zip` in the `mods` folder, start the
game and switch it on in MODS.

What it changes:

- **Main menu:** one question, "What would you like to do?", with big picture cards
  (PLAY, LEARN TO PLAY, PLAY ONLINE, CONTINUE) and a panel saying what each choice does.
- **Mode list:** every mode with a picture and a plain summary of how it plays and how you
  win. Modes that aren't out yet are in their place, dimmed and locked with a padlock and chains.
- **Map list and map generator:** what each setting changes, explained as you point at it.
  Settings step forward with a click and back with a right-click (or the arrows).
- **Side and rules, Defend and Frontlines setup:** grouped into simple steps, each explained.
  Each side shows who is on it (YOU, 1 BOT, YOU + 2 BOTS).
- **Seats:** opens over the page instead of a separate one, with every seat and bot general explained.
- **Patch notes:** sit beside the menu instead of over it.
- **Options:** an animated switch between OPTIONS and HOTKEYS.
- **Esc menu in a match:** RESUME first, then sections (your match, help, reports), with
  forfeit and quit set apart, and a line saying what each one does.
- **Loading screen:** the map and matchup in big letters, one progress bar, and the game's tips.
- A squared, easier-to-read font across the menus.

Switching it off puts every menu back exactly as the game has it.

## Legal

This is an unofficial, fan-made mod. It is not affiliated with, endorsed by or supported by
RBGames. Defilade, its name, logo, artwork, game files and all related material belong to
RBGames and their respective owners.

This repository contains none of the game's files. The mods run alongside a copy of the
game you own and use only what the game already provides.

The mod loader and Doug's Menu UI code and text in this repository are © 2026 Oliver Douglas
(ProjectDouglo). All rights reserved.
