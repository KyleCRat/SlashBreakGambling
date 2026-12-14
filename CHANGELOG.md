# Changelog

## [Unreleased]

- The game window grows and shrinks below its title bar as actions change. Guild Cut stays visible but disabled during games so the game button stays in place. Tab and Shift+Tab move between available inputs, game actions, and stats report buttons.
- Enter up to 9,999,999 gold, or use the full-width slider below the field for amounts up to 1,000,000. Gold Amount and Guild Cut support mouse-wheel and arrow-key adjustments while focused.
- The game window, player list, stats, and payment reminders now share the Modern and Flat styles used by AirBags, including its even outer padding in Flat. Right-click the minimap button or use `/sbg skin modern` or `/sbg skin flat` to switch.

## [12.1.7-13] - 2026-12-03

- Updated group announcements, join and leave buttons, stat reports, and the gold slider for Retail 12.1.7.
- Updated settings storage to LibSimpleDB. Existing profiles, window positions, player balances, and pending payment reminders carry over automatically.

## [12.1.5-12] - 2026-10-14

### Added

- Losing players get a separate, movable payment reminder, even when the main window is hidden. Losses append to a scrollable list that persists across games and reloads until dismissed with X.

### Fixed

- Ending an unfinished game now cancels it without scoring or creating payment reminders.
- Active sessions clear when their leader leaves the group, but not merely when the leader goes offline.
- All game modes require at least two participants before rolling can start.
- Player matching retains realm names and no longer assigns ambiguous short-name rolls to the first matching participant.
- Existing stats automatically migrate to normalized player names on each character's first login after updating, preserving balances and keeping different realms separate.
- Last Man Standing followers can roll again in the next round instead of retaining the previous round's last roll.
- Automatic hiding on encounter start continues working after games end.
- Reopening the game-mode menu reuses its rows instead of accumulating hidden frames.
- Fixed startup and `/sbg` failing when no other addon supplied a required library.
- Followers now see who owes whom at game end. When the leader is also updated, any guild payment appears on a separate line in the results and payment reminder.
- Long loser lists are split into smaller messages so payment results and announcements fit the chat limits.
