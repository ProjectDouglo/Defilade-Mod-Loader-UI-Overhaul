# Changelog

## v13, 24 December 2026: a better lobby for guests, bases that stay removed, and enemies that keep attacking

### Doug's Battle UI 0.13.0

- **Pick men, then click a vehicle, and choose: FOLLOW IT or GET IN.** The buttons open under the vehicle. A right-click no longer sends them straight in. Engineers get REPAIR there too, and right-dragging for cover still works.
- **UNLOAD AT DESTINATION.** The men get out by themselves where the vehicle stops, at the last stop if you gave it several with SHIFT. It counts for one trip, and is on the vehicle's panel as well.
- **ORDERS buttons in an outpost's unit list.** Each unit has one. It opens what that unit can do right beside the list: fire mission, smoke, drone, grenades, stance and holding fire. The list stays open for the next unit.
- **REMOVE THIS BASE.** A button on a base's panel, which asks you to click again to be sure. With a build card in hand you can also right-click a base or outpost twice.
- **Fixed: a removed base came back.** In Defend and Frontlines it returned after two seconds, and online the host never heard that you removed it. Online, the host needs this mod too.
- **A missile team says why it isn't firing:** packed up, setting up, holding fire, no enemy in sight, something in the way, too close, out of range or no missiles left.
- **Clicking a helipad opens the AIR tab,** not ARMOUR.
- **Town names have their letter:** TOWN A, TOWN B and so on, the same as on the flags at the top.
- **Fixed: SHOW VISION seemed not to work.** The switch changed half a second late, so a second click turned it off again. All switches now change at once. Vehicles that have no vision to show no longer offer it.

### Doug's Menu UI 2.15.0

- **A new lobby for when somebody else hosts.** The map is large, the host's rules are a plain list, and only what you can change is a button: your seat, your colour and READY.
- **YOUR COLOUR is a row of squares.** Click the one you want. Colours other players have are crossed out.
- **Fixed: › on the map settings did nothing** when a friend was in your lobby or you clicked fast. It now works like ‹, in single player too.
- **Accepting a Steam invite opens the lobby,** whichever menu page you are on.
- **A big message while the host starts the match:** how long it has taken, about how long is left, which step it is on, and whether the host is still connected.
- **Loading screens show the time** and about how long is left. The estimate comes from your own earlier matches, so the first of each kind has none.

### Doug's Bug Fixes 0.5.0

- **Fixed: enemy groups in Defend stopped on the way and just stood there.** Some waited two to three and a half minutes with nobody shooting at them, until you went to them. Now they get their attack order again after a minute, or after four if their bridge is still being laid. Online, the host needs this mod for it to work.

### Doug's Tutorials 0.4.4

- The lesson on repairs describes the new REPAIR button.

## v12, 24 December 2026: an easier multiplayer lobby, bot difficulty, and help for bases that are cut off

### Doug's Battle UI 0.12.0

- **A base that is cut off says why, and how to fix it.** Point at it or click it: a bridge is down, the base behind it isn't finished (and how far away that is), its own building isn't finished, or the base behind it is gone.

### Doug's Menu UI 2.14.1

- **Fixed: picking a game mode in the lobby flicked through all the others** on the way. It now goes straight to the one you picked.
- **Fixed: the map page closed itself** when you changed a setting on it. It says DRAWING THE MAP while the new one is made, and a click in that moment still counts.
- **Fixed: words cut off in the lobby.** The Infantry map's description ran under the buttons, and long help could run out of its box.
- **‹ and › on every setting in the multiplayer lobby.** Step forward or back. Right-click and the left arrow key also go back.
- **Bots are handled on their own seat.** Click an open seat or + ADD BOT to add one, ‹ and › to change its general, and × to take it out. SIT HERE is its own button, so you no longer change side by accident. FILL WITH BOTS and CLEAR BOTS do a whole side at once.
- **One-click difficulty for all bots:** EASY, MEDIUM, HARD or INSANE. In Skirmish and Infantry the bots get 50%, 100%, 150% or 200% supply. In Defend the first wave has 1, 2, 3 or 4 IFVs, and waves grow by 50%, 70%, 70% or 100%. MEDIUM is what the game starts on, and says DEFAULT. Frontlines has no difficulty row, because the game has no such setting there.
- **Pick a colour.** Click the colour square on your seat, or on a bot's, and choose from the ones that are free. Players already in the lobby see a bot's colour once the match starts.
- **Each side says YOUR SIDE or ENEMY,** and you choose its army on the side itself.
- **Clearer names for settings:** Rules, Army size limit, Runs on whose PC, Bot general and Bot supply.
- **The map generator has its own page,** with a large picture of the map and the settings in groups. New maps fade in.

### Doug's Bug Fixes 0.4.1

- **Fixed: a lorry's arrival timer was drawn again and again on top of itself,** most visibly in Defend. This was our own bug. Now each lorry has one timer.
- **The timer stays still while paused** in Defend and Frontlines too.

### Mod loader 0.5.4

- **Fixed: version numbers in the updates log** ran on from the line above. Each now has its own line with a gap, in bigger numbers.

## v11, 23 December 2026: drone pilots restock, steadier outposts, and simpler camera keys

### Doug's Battle UI 0.11.0

- **Q and E snap, SHIFT+Q and SHIFT+E turn slowly.** They have swapped places, because grass on hills creeps while the view turns slowly.
- **Fixed: SHIFT+S moves the camera fast,** like SHIFT with W, A and D.
- **Saving up shows.** Build cards, and the BUY rows of a base or outpost, fill up as supply comes in, so you can see how close you are.
- **A base always says what you are short of,** such as HAVE 72 OF 308, even if you could never afford it yet in this match.
- **Fixed: the outpost panel jittered** when you moved the view, worst when zoomed in. It now stands still beside the build menu.
- **Fixed: town letters ran off the top right corner** in matches with many sides. Your lorries show there, as in every other Skirmish.
- **Fixed: GARRISON and FORTIFY could open under the squad panel.**

### Doug's Menu UI 2.13.1

- **Fixed: DONE on WHO PLAYS IN THIS MATCH.** A quick second click opened the page again, so it looked as if DONE did nothing.
- **Fixed: the medal on A REAL BATTLE** showed for people who never played it. It is earned by reaching the battle's last step.

### Doug's Bug Fixes 0.4.0

- **A drone pilot bought at an outpost gets more drones.** After the first four they stood too far from the crates and never went back for more. Now a pilot who runs out takes a new set from the outpost's own crates: it takes 8 seconds and costs one crate. Online, the host needs this mod for it to work.

### Doug's Tutorials 0.4.3

- **The game's own guided battle earns its medal at its last step.** Before, it could show without being played.
- **The camera lesson knows the swapped Q and E.**

## v10, 23 December 2026: an AIR tab, outpost rings, new Frontlines and Defend bars, and camera keys

### Doug's Battle UI 0.10.0

- **AIR tab.** Helicopters and air strikes have their own tab in the build menu. ARMOUR keeps trucks, vehicles that carry men, tanks and big guns. Helicopters are listed again, and each says when it still needs a helipad and how far that is built.
- **Outpost rings.** Click an outpost with an observer: blue shows how far he sees, red how far its mortar can hit, and dashed red what is too near for it. The eye beside OBSERVER hides the panel so only the rings show.
- **New top bar in Frontlines.** Morale has the same bar as tickets in a Skirmish: who holds each town, how fast you are losing and why, the time, and the pay.
- **New top bar in Defend.** The same style again: how whole your HQ is, how much of the wave is left and where the next one comes, the wave number, the countdown, START NOW, and how strong the enemy has grown.
- **Your men's seats on Frontlines cards.** The number by the chair is how many of your men a vehicle carries.
- **Camera keys.** Q and E turn the camera slowly, SHIFT+Q and SHIFT+E snap it to the nearest normal angle. SHIFT with WASD moves it fast. Hold SHIFT and the mouse wheel and drag to tilt it, and click the wheel to go back. MAKE A SQUAD moved to CTRL+S to make room.
- **Buildings follow your men.** The floor you see is the one your chosen men are on, and the floor list marks where they were sent.
- **Houses with one floor** have the same panel as tall buildings.
- **Bases say what you are short of.** A forward base shows how much supply it needs and how much you have, live. NEXT LOAD says when supply next arrives.
- **The man you click is lit up** in his squad's card.
- **Point at the sign over a soldier** to see what it means.
- **Clearer words for unfinished buildings.** A card says how far the building is built and that it needs men, not just BUILDING 0%.
- **Fixed: the build menu's panel was too tall** and blocked clicks under its last card.
- **Fixed: a floor order's arrow was drawn over ROOF.**
- **Fixed: the arrow that hides the build menu** sits level and has a small gap.

### Doug's Tutorials 0.4.2

- **Lessons know the AIR tab** and the new camera keys.

## v9, 23 December 2026: keys for the battle panels, and your version on the main menu

### Doug's Battle UI 0.9.0

- **Keys for the panels.** B opens and closes the build menu, M the supply strip and map, J the army list, and SHIFT+J switches the army list between cards, small cards and banners.
- **I hides the whole battle screen,** for a clear look or a picture, and brings it back. Menus still open while it is hidden.
- **Change any of them** on the game's own HOTKEYS page. The tooltips always show the key you chose.
- **MARK A MOMENT moved from M to SHIFT+M,** to make room for the map.
- **Fixed: a tooltip kept showing the old key** after you changed it on the HOTKEYS page.
- **Fixed: a panel could be slow to redraw** after a click when many were open.

### Doug's Menu UI 2.13.0

- **Your version on the main menu.** A clear label shows which release of the whole mod set you have, such as DOUG'S MODS v9. Click it to open the GitHub page.

### Mod loader 0.5.3

- **Knows which release of the whole set you have.** It moves on only when every part is up to date, and COPY LOGS includes it.

### README

- **Which game versions the mods work with.** It says what they were originally made for, and lists every version they have been tested on.

## v8, 23 December 2026: better logs, and one press to send them

### Mod loader 0.5.2

- **Errors say much more in LOGS.** Under each one: where in the game it happened, how it got there, and for updates what was downloaded and why it was refused.
- **One press to send your logs.** COPY LOGS in the LOGS tab is now gold and easy to spot. It copies everything with your game, mod and PC details, ready to paste in a message. Your Windows name is left out.
- **An error that keeps coming back takes one line,** with how many times it happened.

## v7, 23 December 2026: the mod loader can update itself

- **Fixed "Mod loader wasn't updated: the download isn't the mod loader."** The mods updated by themselves, but the loader refused its own update. Nothing to install by hand: it works at the next start.

## v6, 23 December 2026: new battle panels, one floor list and a steel padlock

### Doug's Battle UI 0.8.0

- **New ticket panel.** Longer bars that run down smoothly, with a pale piece that shows what you just lost. Arrows drift along the side that is bleeding: more of them and faster when it is worse. Flags fill up as they are taken.
- **The town strip says what it means.** Take the town square for more supply, who holds it, and how long is left while someone takes it. Click it to look there. The match clock has its own little box.
- **Right countdown for the town square.** It takes 40 seconds in Conquest. The game's own strip said 60.
- **One floor list instead of two.** Click a floor's number to look at it, and the blue SEND button to move men there. Click an empty building and the same list lets you look inside.
- **Buildings open at the busiest floor** when you choose men inside. If two floors have the same number, you see the higher one. Pick a floor yourself and it stays on that.
- **The top right arrow hides only the supply strip and the map.** The build menu has its own arrow and stays.
- **Lorries and new men on the supply strip.** See how many lorries you have, how many you have room for, and how fast men arrive. Click LORRIES to look at a base that can take another.
- **CHAT moved to the bottom right** in online games, level with the smoke and grenade bar. The box slides out beside it, and new messages are counted on the button.
- **The connection line no longer covers the tickets** in online games.

### Doug's Menu UI 2.12.2

- **A new padlock on the locked modes.** Heavy worn steel, with chains to match.

## v5, 23 December 2026: menu arrows, floors and hiding the build menu

### Doug's Menu UI 2.12.1

- **The ‹ arrows work everywhere.** In the map generator most of them picked the wrong value, and with 2v2 or more they did the same on the seats.
- **No arrows where there's nothing to change**, such as your own seat, or the ground on an autumn map.
- **Defend's Tactics and Mixes open properly.** Before, the page went blank.
- **Text no longer runs off the edge** of the info panel after a long name.
- **Even gaps between letters** in small words.

### Doug's Battle UI 0.7.0

- **Hide the build menu.** The arrow beside it puts it away and brings it back. The map and your supply stay, and the game remembers your choice.
- **Move men between floors.** Choose men inside a building and a list of its floors stands beside it. It shows how many men are on each one, and a click moves them. Choose half a squad to split it over two floors.
- **STOP stays put.** It is always at the far right of the squad panel. MAKE SQUAD, BREAK UP and WHOLE SQUAD sit to its left.
- **Even gaps between letters** in small words, like SUPPLY.

### Doug's Tutorials 0.4.1

- **Lessons work with the build menu hidden.** They point at the arrow that brings it back.
- **Even gaps between letters** in small words.

### Mod loader 0.5.1

- **Says when a restart is needed.** Mods update without one. When the mod loader itself has an update, a box offers RESTART NOW or LATER.

## v4, 23 December 2026: new loading pictures, troop seats and fixes

### Doug's Menu UI 2.12.0

- **Loading pictures made for each map.** Soviet City, Eastern Front Village, Desert, Desert River and Realistic Autumn each have their own set, a different one each time. Generated maps show one that matches their season.
- **New scenes.** A helicopter landing troops, tank battles, night fighting, trenches, river crossings and more.
- **Sandbox has a proper loading screen,** with the two sides named and a picture that suits the map.
- **Long unit names in Sandbox setup are no longer cut off.**
- **Patch notes no longer slow the menu down.**

### Doug's Battle UI 0.6.0

- **Troops that fit in each vehicle.** A seat and a number on the build cards show how many passengers a vehicle carries, not counting its own crew. Point at the card to see how many go inside and how many on the roof.
- **Clearer locks.** A locked card names the one thing it needs next. The BUILD FIRST strip is gone.
- **Third army list size.** BANNERS shows only each unit's picture, health and ammo.
- **Pick a floor in a building** from a clear list.
- **Garrison and fortify menu** matches the other panels.
- **Outpost panel tidied.** Same information, in groups, with an explanation for every button.
- **BACK TO SQUAD is a proper button** when you pick one man.
- **Bigger vehicles on the cards,** and pictures that are no longer too bright.
- **More room round the words** in every panel.
- **Drivers are named for their own vehicle.** Every driver was called a tank driver.
- **ALL STATS fits on the screen** for helicopters and other units with a lot to show.
- **Rank shows on single soldiers.** Squads don't have one in the game.
- **Unit names match everywhere,** and doubled orders and lines are gone.
- **Long names in the Sandbox placing panel are no longer cut off.**
- **Runs faster.** The small stutters it caused in a match are gone.

### Doug's Bug Fixes 0.3.0

- **Supply lorry timers stop when you pause.** The lorry itself always waited, but the countdown over the base and in its panel kept running, so it showed the wrong time.

## v3, 22 December 2026: battle UI, tutorials, multiplayer and automatic updates

### Mod loader 0.5.0

- **UPDATES tab.** CHECK FOR UPDATES looks on GitHub for newer versions, and UPDATE puts them in for you. On a fresh install it does this by itself each time the game starts; "Update automatically" switches that off or on.
- **New mods come too.** Mods released later are downloaded with the updates and switched on, with anything they need. One you deleted stays gone unless you ask for it.
- **A page for each mod.** Click a mod in MODS to see what it does, point by point, and its own changelog.
- **What's changed.** The same tab lists the changes in every mod.
- **One folder to install.** All the mods come with the loader, each as its own zip.
- **Mods switch on what they need.** If a mod can't work without another one, both go on together. If the other one is missing or too old, MODS and the main menu say so.
- **MODS is in the pause menu however you open it.** Before, it only appeared when you pressed Esc, not when you clicked MENU at the top of the screen.

### Doug's Menu UI 2.11.0

- **New Frontlines page.** Carry on or start a war, choose the battle, and set up the map in one place, with a picture of the map and what each setting changes.
- **New multiplayer pages.** Quick match, hosting, the list of open games with search and filters, and the lobby, all in the same style and explained.
- **Loading screens with pictures.** A scene from the battlefield fills the screen while you wait, matched to the season, with the name of the match, war or lesson.
- **LEARN TO PLAY is a page of lessons** when Doug's Tutorials is on. Finished lessons get a gold medal, and NEXT marks the first one you haven't done.
- **Pause menu works in Frontlines and Defend.** QUIT TO MAIN MENU and the rest did nothing when clicked.
- **Fits every screen shape.** The pause menu and loading screen stay in place on 4:3 and ultrawide screens, and at smaller UI sizes.
- **Loading bar shows the real progress.** Our moving slice could stay stuck under the game's bar, making 9% look like 30%.
- **No more freeze when switching the mod off.** After opening many pages, the game could hang.
- **Easier to read.** Setting names line up with their values, no cut-off words on the Defend and Rebels cards, and longer patch notes fit.
- **Sandbox setup matches.** The page has the same lettering as the other menus.
- **Clearer pictures.** The shading over the side panel's picture now fits it.

### Doug's Battle UI 0.5.1 (new mod)

- **Army list opens and closes.** Click ARMY at the top left. Closed, it still warns you when units are in trouble.
- **Small cards for a big army.** SMALLER fits more than three times as many units in the same space. Your choice is remembered.
- **New build and train cards.** Tabs with names, cards in groups with a picture and a few words on what each is for, and a lock that says what to build first. Works in Skirmish, Defend and Frontlines.
- **BUILD FIRST.** Shows the buildings that unlock the page you're on.
- **Placing help.** When a building can't go where you point, the cursor says why and what to do.
- **Rebels explained too.** Tunnels, traps, C4 and IEDs have their own group and words.
- **TIPS and PING no longer overlap.** The PING button covered the title of the card next to it.
- **Wave and front-line bars you can read.** The bar at the top of Defend and Frontlines has a solid background, so it no longer fades into snow.
- **Fits every screen shape.** Panels stay at the edges on 4:3 and ultrawide screens, and at smaller UI sizes.
- **One look everywhere.** The score, supply, map, radio, building menus, Sandbox panels and labels match the rest.
- **A full redesign of the match panels.** Every order stays available, with its key shown and an explanation when you point at it.
- **Health and ammo you can read** for every man, vehicle and mixed group.
- **Choose one man and still get back to his squad.**
- **Levels, teamwork, plays and buildings explained.**
- First release.

### Doug's Tutorials 0.4.0 (new mod)

- **Eight short lessons in order**, each played on a real map: a card says what to do, marks where to click, and moves on when you've done it.
- **Four mode lessons:** Skirmish, Defend, Frontlines and Sandbox.
- Lessons can be left, stepped back or skipped at any time, and finished ones get a gold medal.
- **Works with or without Doug's Battle UI.** The cards mark the right spot either way.
- **Needs Doug's Menu UI**, which has the page the lessons are on. It is switched on with this mod.
- First release.

### Doug's Bug Fixes 0.2.0 (new mod)

- **Defend no longer overwrites your Frontlines war.** The game saves both to the same file. Your war is now kept safe and put back after the match, even if the game closes partway through.
- First release.

### UI Inspector 1.4.0

- Tours can stay running and take more commands, use keys, the mouse wheel and dragging, and run a script of your own.
- The recordings list no longer runs out of the MODS panel, and the automatic switch is easy to see.
- Records the in-match panels, and up to 1,000 recordings a session.

## v2, 22 December 2026: first update

- Doug's Menu UI 2.9.5 and UI Inspector 1.3.4. The mod loader is still 0.4.0.
- The README now has a Legal section: this is an unofficial fan mod, not affiliated with
  RBGames, and the repository holds none of the game's files.

### Doug's Menu UI

- **Side cards show the right people.** Each side card on SET UP YOUR MATCH (and the match
  summary) now follows your current side and enemy straight away, in 1v1, 2v2, 3v3 and
  bigger matches, and empty seats aren't counted as bots. Before, a card could keep showing
  YOU on a side you'd left, and in 2v2 or bigger the cards showed nobody at all.
- **Seats rows say which side they're on.** In 2v2 and bigger, each row reads e.g.
  "BLUFOR · SEAT 1" instead of a bare "Seat 1", and its help names the right side.
- **Loading bar no longer looks stuck.** When a mode shows its own percentage while it
  loads ("laying out the map 8%"), the moving gold slice now gets out of the way, however
  long the load takes. Before, it stayed up next to the game's bar and froze mid-swipe,
  because the game pauses everything else while it builds the mission.

### UI Inspector

- **Records the in-match interface.** Recordings now include the panels the game hangs
  under the battlefield (unit panel, orders bar, build tray, tips and more), which were
  skipped before, and scripts.txt lists what each game function and signal takes.
- **Records more per session.** Up to 1,000 recordings before it stops (was 200).
- **Live tours.** A tour can end with `live` to keep the game running and take more
  commands from mods/_dev/live.txt, and tours can now hold keys (camera), use the mouse
  wheel (zoom), right-click, drag, shift a panel's layer (`offset:`), list a script's
  constants (`consts:`) and send a node's signal (`emit:`).

## v1, 21 December 2026: first release

- Mod loader 0.4.0 and Doug's Menu UI 2.8.7.
