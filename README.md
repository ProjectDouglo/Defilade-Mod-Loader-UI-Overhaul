# Defilade - Mod Loader & UI Overhaul v11

Five mods for Defilade and a **MODS** screen to switch them on and off, in one folder.

Windows only. Nothing else needs installing first.
What's new in each update: [CHANGELOG.md](CHANGELOG.md).

## Game versions

Originally made for **Defilade Early Access v0.1.261**.

Works with:

- v0.1.261

Defilade is still being updated, and a new version of the game can break a mod until the mod is
updated to match. New versions are added to this list once the mods have been tested on them.
The game shows its version at the bottom left of the main menu.

## Install

1. Download this repository (green **Code** button > **Download ZIP**) and unzip it.
2. Open Defilade's game folder: in Steam, right-click Defilade > **Manage** > **Browse local files**.
3. Copy the whole **Defilade Mod Loader** folder into it.
4. Open that folder and double-click **INSTALL MOD LOADER.bat**.
5. Start Defilade, open **MODS** on the main menu and switch on the mods you want.

Windows may warn about a .bat file from the internet: choose **More info** > **Run anyway**.

After a game update, Steam may undo the install. If MODS has gone, run
**INSTALL MOD LOADER.bat** again. Your mods and settings are kept.

If you had an earlier version, install over it in the same way.

## The mods

Each one works on its own, apart from Doug's Tutorials, which needs Doug's Menu UI.

- **Doug's Menu UI**: Redesigns the main menu, every setup page, multiplayer, the loading screens and the pause menu, with every mode and setting explained.
- **Doug's Battle UI**: Redesigns the panels in a match: squads, vehicles, buildings, orders, the army list, and the build and train cards. Every order stays available, with its key shown and an explanation when you point at it.
- **Doug's Tutorials**: Eight short lessons and four mode lessons, played on a real map, with a gold medal for each one you finish. Needs Doug's Menu UI, which is switched on with it.
- **Doug's Bug Fixes**: Fixes bugs in the game. So far: Defend no longer overwrites your Frontlines war, supply lorry timers stop when you pause, and an outpost's drone pilot gets more drones.
- **UI Inspector**: For people making mods: records how the game's screens are built. It has its own tab, INSPECTOR.

Switching a mod off puts the game's own screens back.

## The mod loader

- A **MODS** screen on the main menu and in the pause menu, with an on/off switch for every mod. After installing they start switched off. Your choice is remembered, also after an update.
- Click a mod to see **what it does and its own changelog**.
- If a mod needs another one, both are switched on. If the other is missing or too old, MODS and the main menu say so.
- **UPDATES**: CHECK FOR UPDATES looks on GitHub for newer versions and puts them in when you click UPDATE. New mods come too, already switched on. On a fresh install this happens by itself: the game asks GitHub for updates each time it starts, and sends nothing about you. Switch off "Update automatically" to do it yourself.
- **LOGS**: errors and warnings from mods, to copy into a bug report.
- Search, INSTALL FROM ZIP, OPEN MODS FOLDER and RELOAD.

To add someone else's mod, put its `.zip` in the game's `mods` folder (don't unzip it) and
start the game, or use INSTALL FROM ZIP.

## Uninstall

Double-click **UNINSTALL MOD LOADER.bat** in the Defilade Mod Loader folder. The game is back
to normal; delete the `mods` folder too if you like. Steam's **Verify integrity of game
files** also puts the game back to normal.

## Legal

This is an unofficial, fan-made mod. It is not affiliated with, endorsed by or supported by
RBGames. Defilade, its name, logo, artwork, game files and all related material belong to
RBGames and their respective owners.

This repository contains none of the game's files. The mods run alongside a copy of the
game you own. The loading-screen pictures were made from scenes set up in the game.

The code and text of the mod loader and mods in this repository are © 2026 Oliver Douglas
(ProjectDouglo). All rights reserved.
