# /break Gambling

A World of Warcraft addon for running gold gambling games during raid breaks. Supports multiple game modes, syncs state across all players who have the addon installed, and provides a lightweight UI for the session leader to manage games.

---

## Getting Started

Open the addon window with:

```
/sbg
```

Left-click the minimap button to toggle the window. Right-click it to switch between **Modern** (the default) and **Flat**, or use `/sbg skin modern` or `/sbg skin flat`. The choice is saved with your profile and applies to all SBG windows, including open payment reminders.

Your window position and whether it was open are saved between sessions. Use `/sbg help` or `/sbg h` to print all available commands.

---

## The UI

The window grows and shrinks below its title bar to fit the current game phase. Tab and Shift+Tab move between visible, enabled inputs and buttons, including the report buttons when stats are open.

**Game Mode selector** — A dropdown listing all available game modes. Hover any mode to see a tooltip describing how it works. Only changeable while no game is in progress.

**Gold Amount** — Type any whole amount from 1 to 9,999,999 gold. The slider below the input moves in 1,000-gold steps up to 1,000,000. Larger values stay in the input with the slider at its right edge. **Use Token Price** sets the exact WoW Token price in whole gold.

**Guild Cut** — Type a whole percentage from 0 to 100. Left-click the button to cycle through presets (0%, 5%, 10%, 25%, 50%, 75%) or right-click to reset to 0%. When guild cut is active, results announce how much the winner keeps and how much goes to the guild. Stats are not affected by guild cut.

Focus either numeric field to adjust it with the mouse wheel or Up/Down arrows. One step is 1,000 gold or one percentage point. Hold Shift while scrolling for 10 steps or Ctrl for 50.

**Game button** — Drives the session through its states:
- **Start Game** — Opens entries and announces the game in party/raid chat
- **Last Call** — Warns players this is their last chance to join
- **Close Entries** — Locks the player list and prompts rolling
- **End Game** — Cancels an unfinished session without scoring it

Only the session leader can click the game button. All game modes require at least two participants before rolling can start. With fewer participants, the button remains **End Game**. Cancelling a game with participants requires confirmation and does not create scores or payment reminders.

**Join Game / Leave Game button** — Visible to all players (including non-leaders) while entries are open. Sends `1` or `-1` to chat on your behalf.

**Request Rolls button** — Visible to the leader during the rolling phase. Announces in chat who still needs to roll (or whose turn it is for turn-based modes).

**Roll for Me button** — Visible when it's your turn to roll. Fires `/roll` automatically with the correct number.

**Toggle Player List button** — Shows or hides the player list panel, which displays each player, their class color, and their roll result. When a game ends, both the leader and followers see who owes whom and how much.

**Payment reminder** — If you lose, a separate movable window shows "You owe [winner] [amount] gold", with "You owe the guild [amount] gold" on the next line when applicable. It appears even if the main window is hidden. Additional losses append to the list, which scrolls when needed and stays open through subsequent games. Clicking **X** closes the window and clears all listed reminders. Undismissed reminders are saved per character across reloads and logins, and the window position is saved. The addon does not track gold trades or confirm payment.

**Stats button** — Shows or hides the statistics panel, which displays up to 15 winners and 15 losers ranked from highest to lowest net gold. The top 3 winners are highlighted in gold, silver, and bronze. Includes buttons to report stats to party/raid chat.

---

## How a Game Works

1. The leader configures the **gold amount** and **game mode**, then clicks **Start Game**.
2. An announcement is sent to party/raid chat. Players type `1` to join or `-1` to leave.
3. Once at least two players have joined, the leader clicks **Last Call**, then **Close Entries** when ready.
4. Players roll using `/roll` (or click **Roll for Me**).
5. Results are calculated and announced automatically when all rolls are in.
6. To stop an unfinished game, the leader can click **End Game** and confirm cancellation without scoring.

**The addon is not required to participate.** Any player can join or leave a game by simply typing `1` or `-1` in party/raid chat, and roll normally with `/roll` when prompted. The addon just provides a UI on top of that chat interface.

Players who also have the addon installed will additionally see live updates in the player list and have access to the **Join/Leave** and **Roll for Me** buttons.

### Auto-open on break timer

If Deadly Boss Mods (DBM) or BigWigs is installed and the raid leader starts a break timer, the addon window will open automatically. It will close automatically when an encounter starts.

---

## Game Modes

### Low Pays High (Diff)
Everyone rolls once. The lowest roller pays the highest roller the **difference** between their two rolls in gold.

*Example: High rolls 847,000 and Low rolls 124,000 → Low pays 723,000g*

### Low Pays High (Total)
Everyone rolls once. The lowest roller pays the highest roller the full **gold amount** set on the slider.

*Example: Gold set to 500,000g → Low roller pays 500,000g*

### Death Roll (1v1)
Two players only. Players take turns rolling. Each roll sets the new maximum for the next roll. The first player to roll **1** loses and pays the other player the full gold amount.

*Example: Start at 500,000 → Player A rolls 312,847 → Player B rolls 64,203 → Player A rolls 1 → Player A pays 500,000g*

### Death Roll (Round Robin)
Any number of players. Same death roll mechanic, but players take turns in the order they joined. Rolling **1** eliminates you from the round. The last player standing wins — all eliminated players each pay the winner the full gold amount.

*Example: 4 players at 100,000g → last player standing collects 300,000g total (100,000g × 3 losers)*

### Last Man Standing
Any number of players. Everyone rolls the same amount simultaneously each round. The player(s) with the lowest roll are eliminated. Rounds continue until one player remains. All eliminated players each pay the winner the full gold amount.

Ties on the lowest roll eliminate all tied players in the same round.

*Example: 5 players at 50,000g → last player standing collects 200,000g total (50,000g × 4 losers)*

---

## Multi-Client Sync

The addon uses addon messages to keep all installed clients in sync. Non-leaders automatically:
- See the player list update as players join and leave
- Receive turn announcements and elimination messages
- Have access to **Join/Leave** and **Roll for Me** at the appropriate times
- See the leader's final payment result and a personal reminder if they lose

Only the session leader drives game logic and makes announcements to chat.

If the session leader leaves the party or raid, updated clients clear the unfinished session. Going offline alone does not release followers, and followers do not have a button to cancel the game.

Player identities include the realm. Realm-qualified roll names and player GUIDs distinguish characters with the same name on different realms. If a roll contains only a short name, it is accepted only when that name identifies one group member; ambiguous rolls are ignored with a warning to the session leader.

Followers need the updated addon for the final result and payment reminder. Showing the guild split requires an updated leader; older leaders send only the total payment.

---

## Stats Tracking

The addon automatically tracks each player's net gold won or lost across all games. Stats are stored per-character and updated for all addon users when a game ends.

Existing stats are automatically migrated to normalized `Name-Realm` keys on each character's first login after updating, without changing balances. Stats remain editable through the commands below.

- Click **Show Stats** to view the top 15 winners and bottom 15 losers by net gold (gold/silver/bronze for top 3)
- Use **Report Top 3** to announce the top 3 winners and losers to chat (one line each)
- Use **Report All** to send all stats to chat in batched messages

Stats can also be managed via slash commands (see below).

---

## Commands

| Command | Description |
|---|---|
| `/sbg` | Toggle the window |
| `/sbg help` / `/sbg h` | Print command help |
| `/sbg show` | Toggle the window |
| `/sbg s` | Toggle the window |
| `/sbg open` / `/sbg o` | Toggle the window |
| `/sbg hide` | Toggle the window |
| `/sbg skin` | Show the selected appearance |
| `/sbg skin modern` / `/sbg skin flat` | Select a window appearance |
| `/sbg stats` | Print all stats to local chat |
| `/sbg stats <name>` | Look up a specific player's stats |
| `/sbg stats add <name> <amount>` | Adjust a player's net gold |
| `/sbg stats rm <name>` | Remove a player from stats |
| `/sbg stats reset` | Reset all stats (with confirmation) |

Player names can be entered as `Name-Realm` or just `Name` (defaults to your realm). Lookups are case-insensitive.
