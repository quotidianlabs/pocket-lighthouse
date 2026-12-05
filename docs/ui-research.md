# Pocket Lighthouse UI research

Give the board more room on screen, make the effect of each turn easier to read, and make the existing Next button prominent when the puzzle is solved. Try this on First Light, Breakwater, Crossing Lights, and Last Light. The proposed changes come from inspecting the Flutter UI and studying references. Their effect on players still needs a playtest.

## What the current UI asks players to do

- **Find the first action.** The app title, level name, navigation, and buoy count sit above the board. The instructions to tap a lighthouse and read each fraction sit below the board and Undo and Reset. In a 320×640 logical-pixel Flutter widget render with Roboto and no system insets, the end of the paragraph required scrolling. The paragraph covers every rule on every level, including two-beam buoys, which first appear in level 6. [Game screen](../lib/ui/game/game_screen.dart#L58), [level definitions](../lib/data/levels.dart#L4)
- **Follow a turn.** The board uses low-opacity amber beams, a fixed upright lighthouse with a separate direction wedge, and buoy markers with `received/needed` counts. Calculating contrast from the painter colors gives about 2.2:1 to 2.7:1 for a single beam against the water gradient end colors. The buoy digits contrast at about 8.0:1 to 11.3:1 against their fills. Prioritize a stronger beam core and check how quickly people can scan the small digits and tell which buoys are matched. The W3C's 3:1 threshold for meaningful non-text graphics is a useful design benchmark for beam contrast. [Board rendering](../lib/ui/game/puzzle_board.dart#L104), [W3C non-text contrast guidance](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)
- **Tap on a dense board.** A Flutter widget render measured the 7×7 lighthouse hit regions at 39.4, 45.1, and 49.4 logical pixels square on 320, 360, and 390 logical-pixel viewports respectively. Each hit region fills its tile. At these widths the grid has 44 logical pixels of combined horizontal insets. At 360, reducing those insets to 24 could achieve a 336-pixel grid and 48-pixel tiles. At 320, even a full-width grid yields under 46 pixels per tile, so an enlargement or alternate input would need testing if players miss taps. Target expansion needs to preserve distinct adjacent tap areas. [Board layout and hit areas](../lib/ui/game/puzzle_board.dart#L29), [Android touch target guidance](https://support.google.com/accessibility/android/answer/7101858?hl=en)
- **Recognize completion.** Solving changes the status to “Puzzle solved!” and records the level as completed. Next is already available in its usual place, and the level picker already shows completed levels. [Game screen](../lib/ui/game/game_screen.dart#L84), [level picker](../lib/ui/game/level_picker.dart), [progress updates](../lib/ui/game/game_view_model.dart#L71)

## Reference games and research

| Reference | What its developer documents | Idea to test here |
| --- | --- | --- |
| Energy: Anti-Stress Loops | Tapping lines rotates them. Connected wires shine when they link a bolt to a lamp. [Infinity Games listing](https://play.google.com/store/apps/details?id=com.infinitygames.loopenergy&hl=en-US) | Put the feedback where the player is looking. On a turn, emphasize the beam from that lighthouse and the buoys whose counts changed. |
| Starbend | Short tips appear on the first encounter with each piece. Its color-blind mode adds shapes and line patterns. [Developer’s App Store listing](https://apps.apple.com/us/app/starbend-mirror-puzzle-game/id6832267596) | Introduce one relevant rule at a time and use an extra visual cue alongside buoy color. |
| Gleamworks | The grid starts with all pieces placed, and later levels introduce more piece types. It offers shape-based cues for its color-blind mode. [Developer’s App Store listing](https://apps.apple.com/us/app/gleamworks/id6761354304) | Keep the board visible while teaching and distinguish buoy states in grayscale. |

In a CHI study of over 45,000 players across three games, tutorials improved engagement in the most complex game and had little effect in two simpler games, including the beam puzzle Refraction. The experiments found no evidence that forcing tutorial actions improved learning. Try a short, optional cue on the board and observe how new players respond. [Andersen et al., *The Impact of Tutorials on Games of Varying Complexity*](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/chi2012.pdf)

## Proposed design order

1. **Make the board read clearly at a glance.** Use a compact header with the level number, name, and Levels access. Keep the matched-buoy count next to the board. Make the direction pointer larger and visually attached to the lighthouse lantern. Give the beam a crisp center line and a clear cliff endpoint. Keep exact counts and test three redundant state cues, such as a dashed outline for underlit, a check for matched, and a double outline for overlit. Reserve the strongest accents for beams and buoy feedback. [W3C guidance on using color with text or shape](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html)
2. **Teach on the board.** On First Light, show “Tap a lighthouse to turn it” next to the board. Explain the count with a buoy the player can see, such as “0/1 means this buoy needs one beam and has none.” Give the zero-buoy its short cue in First Light, the cliff in Breakwater, and the two-beam buoy in Crossing Lights. Put the full legend behind a labeled Rules control for reference. [Level definitions](../lib/data/levels.dart#L4)
3. **Give completion a clear next action.** Leave the solved board visible, mark completion inline, and give Next the strongest emphasis. Keep the control in the same position before and after the solve. Return it to its ordinary treatment if Undo makes the board unsolved. For the last level, give the player a clear way back to Levels and use saved completion flags for any pack-wide completion message. [Game screen](../lib/ui/game/game_screen.dart#L84), [game view model](../lib/ui/game/game_view_model.dart#L56)
4. **Develop the nautical style after the board reads clearly.** Keep the deep blue water and amber beams. Try an original harbor-chart style with a modest level title, distinct cliff silhouettes, and subtle wave detail confined to quiet areas outside the grid. Check the dense board before adding animation or stronger glow.

```text
Level 1 of 12 · First Light     Levels
2 of 4 buoys matched             Rules
Tap a lighthouse to turn it

              [ board ]

Undo                             Reset
Previous                          Next
```

## What to verify

- Run the same tasks on the current and revised builds with players who are new to each version, fresh saves, and no coaching. Start with five playtests on the build being evaluated. Record time to the first intentional turn, where players learn to read the counts, whether they can explain the zero and two-beam buoys, and what they tap after solving. Use the small sample to spot repeated confusion.
- Check First Light and Last Light at 320, 360, and 390 logical pixels and at large system text size. Verify adjacent lighthouse taps and navigation, counts in grayscale, readable contrast, and TalkBack labels for lighthouse direction, buoy counts, and solved status. Aim for 48 dp Android targets wherever the layout permits and at least 4.5:1 for normal text. [Android touch targets](https://support.google.com/accessibility/android/answer/7101858?hl=en), [Flutter accessibility checklist](https://docs.flutter.dev/ui/accessibility#accessibility-release-checklist)
- Run `just test` after UI changes. The baseline suite passed all 32 tests during this review. A hands-on player session is still needed to evaluate discoverability.
