# Defilade - Mod Loader & UI Overhaul v13

Five mods for Defilade and a **MODS** screen to switch them on and off, in one folder.

Windows only. Nothing else needs installing first.
What's new in each update: [CHANGELOG.md](CHANGELOG.md).

**To install it, go to [Install](#install).**

![Five screenshots of Defilade with the mods on: a desert battle with the squad panel, orders and build cards; the main menu; the lessons page with medals; the multiplayer lobby; and a battle seen from high up with the towns named](images/collage.jpg)

*A battle, the main menu, the lessons, the multiplayer lobby and a battle seen from high up, all with the mods on.*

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

## What it changes

### In a battle

- Every order is on the panels, with its key shown if it has one. Point at anything for an explanation.
- Pick men, then click a vehicle: they can follow it or get in. They can also get out by themselves where it stops.
- In an outpost's unit list, every unit has an **ORDERS** button that opens what it can do.
- Forward bases have a **REMOVE THIS BASE** button. It asks you to click again before it takes the base down.

![The rifle squad panel, with its eight men, health, ammo and teamwork, and buttons for stance, fire, formation and other orders. A second panel has smoke, grenade, rocket and the attack plans](images/squad_panel.jpg)

*A rifle squad's panel. The small letters are the keys.*

![An outpost in the snow with its list of units: two gunners, an observer, a mortar crew and a drone pilot, each with an ORDERS button. The mortar crew's orders are open beside the list: fire mission, smoke screen, smoke, grenade, stance, fire and stop](images/outpost_orders.jpg)

*The units in an outpost. ORDERS opens what each one can do.*

| | |
|---|---|
| ![The ARMOUR build cards, with a box beside them explaining the M2A3: what it does, its price, the men it takes and how many it carries](images/card_help.jpg) | ![A squad beside an armoured truck in the snow, with the buttons FOLLOW IT, GET IN and a switch for UNLOAD AT DESTINATION](images/ride_buttons.jpg) |
| *Pointing at a build card shows what it is and what it costs.* | *The buttons for men and a vehicle.* |

### Menus and multiplayer

- In somebody else's lobby you see the match settings and the map, and pick your own colour.
- While the host starts the match, a page shows how long it has taken and about how long is left.
- Map generator settings have arrows to go forward and back.
- **LEARN TO PLAY** has short lessons, with a medal for each one you finish.
- The **MODS** page switches each mod on or off.

| | |
|---|---|
| ![The lobby as a guest sees it: both sides and their players, a row of colours, a large map with its settings, the match rules and the chat](images/lobby_guest.jpg) | ![A page saying THE MATCH IS STARTING, with 0:21 on the clock, about 30 seconds to go, the three steps, the map and the chat](images/match_starting.jpg) |
| *The lobby when somebody else hosts.* | *Waiting for the host to start the match.* |
| ![The map generator, with a picture of a desert map, settings for land, towns, nature and starts with arrows on them, and a box explaining the biome setting](images/map_generator.jpg) | ![The MODS page listing Doug's Battle UI, Bug Fixes, Menu UI and Tutorials, each with its version and a switch set to ON](images/mods_page.jpg) |
| *The map generator.* | *The MODS page.* |

## The mods

Each one works on its own, apart from Doug's Tutorials, which needs Doug's Menu UI.

- **Doug's Menu UI**: Redesigns the main menu, every setup page, multiplayer, the loading screens and the pause menu, with every mode and setting explained.
- **Doug's Battle UI**: Redesigns the panels in a match: squads, vehicles, buildings, orders, the army list, and the build and train cards. Every order stays available, with its key shown and an explanation when you point at it.
- **Doug's Tutorials**: Eight short lessons and four mode lessons, played on a real map, with a gold medal for each one you finish. Needs Doug's Menu UI, which is switched on with it.
- **Doug's Bug Fixes**: Fixes bugs in the game. So far: Defend no longer overwrites your Frontlines war, supply lorry timers stop when you pause, an outpost's drone pilot gets more drones, and enemy groups in Defend no longer stop on the way and stand there.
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
The screenshots on this page show the game, which belongs to RBGames.

The code and text of the mod loader and mods in this repository are © 2026 Oliver Douglas
(ProjectDouglo). All rights reserved.
