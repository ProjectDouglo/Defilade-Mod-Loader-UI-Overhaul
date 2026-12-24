# Defilade - Mod Loader & UI Overhaul v13

Five mods for Defilade and a **MODS** screen to switch them on and off, in one folder.
They redo the game's screens from the main menu to the battle, add lessons and fix some bugs.

Windows only. Nothing else needs installing first.

**[Install](#install)** · **[A look through it](#a-look-through-it)** · **[Milestones](#milestones)** · **[The mods](#the-mods)** · **[Full changelog](CHANGELOG.md)**

![A match with the mods on: the army list at the top left, the squad's panel at the bottom left, its orders at the bottom, and the map and build cards on the right](images/battle.jpg)

*A match with the mods on.*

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

## A look through it

Screen by screen, in the order you meet them.

### 1. Switch the mods on

**MODS** on the main menu lists them, each with a switch and a page of details.

![The MODS page listing four mods, each with its version and a switch set to ON](images/mods_page.jpg)

### 2. The main menu

Everything is on one page. The box on the right explains whatever you point at.

![The main menu, with PLAY, LEARN TO PLAY, PLAY ONLINE and CONTINUE, and a box on the right that explains PLAY](images/main_menu.jpg)

### 3. Learn the game

Eight short lessons and four about the game modes, played on a real map. Each one you finish earns a medal.

![The LEARN TO PLAY page: eight lessons, a full battle and four mode lessons, with gold medals on three of them](images/lessons.jpg)

### 4. Set up a match

Make a map: ‹ and › step through each setting, and the picture shows the map you will get.

![The map generator, with a picture of the map on the left, settings for land, towns, nature and starts, and a box explaining the biome setting](images/map_generator.jpg)

Then pick your side and the rules, or just press start.

![The match setup page: three sides to choose from, the enemy and the rules with arrows, a summary of the match and a START MATCH button](images/match_setup.jpg)

### 5. Play with friends

The host sees every setting. One button sets how hard all the bots are.

![The host's lobby: game modes along the top, bot difficulty, seats for both sides, the match settings with arrows, and the map](images/lobby_host.jpg)

Guests see the map, the rules and only the buttons they can use.

![The lobby as a guest sees it: both sides and their players, a row of colours, a large map and the match rules](images/lobby_guest.jpg)

Once the host starts, everybody can see how long is left.

![A page saying THE MATCH IS STARTING, with 0:21 on the clock, about 30 seconds to go, the three steps and the map](images/match_starting.jpg)

### 6. Loading

The time so far and about how long is left, worked out from your own earlier matches.

![A loading screen for the map Tall Asfara, with 0:11 on the clock and about 25 seconds to go](images/loading.jpg)

### 7. Command your men

Health, ammo and every order in one panel, with the keys shown. The attack plans are beside it.

![A rifle squad's panel with its eight men, health, ammo and teamwork, and buttons for stance, fire, formation and other orders. Beside it are smoke, grenade, rocket and the attack plans](images/squad_panel.jpg)

### 8. Command your vehicles

The same for a tank or carrier: hull, gun, ammo and crew.

![A tank's panel with its hull, main gun, rounds, machine gun and crew, and buttons for its orders. Beside it are POP SMOKE, SHELL A SPOT and AIM IT YOURSELF](images/vehicle_panel.jpg)

Pick men and click a vehicle to follow it or get in. They can get out by themselves where it stops.

![A squad beside an armoured truck in the snow, with the buttons FOLLOW IT, GET IN and a switch for UNLOAD AT DESTINATION](images/ride_buttons.jpg)

### 9. Build and supply

Point at a card for what it does, its price, what is missing and how many men it carries.

![The ARMOUR build cards, with a box beside them explaining the M2A3: what it does, its price, the men it takes, how many it carries and that it needs a factory](images/card_help.jpg)

Click a base for its supply line, lorries and what you can buy there. Forward bases can be removed for good.

![A headquarters in the snow with its panel open: supply line, ammunition, lorries, and a lorry, ammo truck and digger to buy](images/base_panel.jpg)

### 10. Run an outpost

**ORDERS** opens what each unit in it can do.

![An outpost's list of units: two gunners, an observer, a mortar crew and a drone pilot, each with an ORDERS button. The mortar crew's orders are open beside the list](images/outpost_orders.jpg)

### 11. See the whole front

Zoom out for the towns, lettered as at the top of the screen, and who holds what.

![The battlefield from high up: five towns named TOWN A to TOWN E, your ground in blue, the enemy's in red and a river between them](images/towns.jpg)

## Milestones

| Release | What it brought |
|---|---|
| **v1** | The MODS screen, and the new main menu and setup pages |
| **v3** | The battle panels, the lessons, new multiplayer and Frontlines pages, and updates from inside the game |
| **v4** | Loading pictures made for each map, and how many men each vehicle carries |
| **v6** | New ticket and town bars, and one list for a building's floors |
| **v8** | Better error logs, sent with one press |
| **v10** | The AIR tab, outpost rings, new Frontlines and Defend bars, and camera keys |
| **v12** | The new multiplayer lobby, one-click bot difficulty, and why a base is cut off |
| **v13** | The guest lobby, buttons for riding in vehicles, outpost orders, bases that stay removed, and Defend enemies that keep attacking |

Everything in between is in the [changelog](CHANGELOG.md).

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
