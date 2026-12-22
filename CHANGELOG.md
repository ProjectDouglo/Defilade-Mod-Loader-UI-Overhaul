# Changelog

## 22 December 2026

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

## 21 December 2026: first release

- Mod loader 0.4.0 and Doug's Menu UI 2.8.7.
