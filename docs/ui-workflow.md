# UI workflow and handoff (for the next agent)

How the Siren UI was designed and built, what is verified, and how to add more screens. Read `docs/ui-design-system.md` first for the component reference; this file is the process and the gotchas.

## State of the work

- Design: Figma file `PoliceSimFramework UI` (https://www.figma.com/design/wt4it34hy7tHzb5eU7Nyj7). Pages: Archive (rejected explorations), Design System, Screens (01 Dialogue, 02 Gear shop, 03 Mission HUD, 04 Incident resolved). Direction approved by the user: **Siren**.
- Code: `src/client/UI` (Theme, Motion, Responsive, AutoScale, Components, Screens, Preview) and the restyled `src/client/Dialogue/DialogueView.luau`.
- Verified in Play: dialogue open, choose, cancel, fade and camera restoration. Shop, HUD and IncidentResult mount and unmount cleanly, and their decorated panels follow content height. Remounting a Studio preview loads edited client UI modules within the same Play session.
- Pending: small viewports, gamepad focus, and wiring Shop, HUD and IncidentResult to real data.

## Design rules (Siren)

- Black surfaces, pure red `#FF1E2D` and blue `#0A47FF`, white text, **sharp corners**, 2 px white strokes, Oswald. No sparkle star anywhere (the user removed it).
- Textures from the `kek` pack, white PNGs tinted at runtime: halftone red on the left and blue on the right, weak speed lines, red/blue edge glow.
- All player-facing copy is **English** (the user was explicit: the primary language is always English).
- Warm or muddy colors were rejected. Colors are either strong or absent.
- The user approves designs in Figma first. Mock a new screen in Figma, get approval, then port it.

## Process that worked

1. Build or extend the screen in Figma using the existing variables (Color collection, Spacing) and text styles. Keep one frame per screen at 1920 x 1080.
2. Get the user's approval from a screenshot.
3. Port to Roblox with Vide using only `Theme` tokens and the components. Add any missing token to `Theme.luau` and to Figma together.
4. Verify in Play (below). Screenshots of the Studio viewport are small (about 790 px high), so text looks smaller than on a 1080p screen.
5. Commit the completed UI changes on the task branch, push it, verify the push, and open a pull request targeting `main`. Wait for approval before merging, then delete the task branch locally and remotely.

## Adding a screen

- Create `src/client/UI/Screens/<Name>.luau` returning `function(parent: Instance)` that calls `MountScreen` with a renderer returning one ScreenGui.
- Wrap content in `Responsive.container({ ... })` so text and layout scale from 1080p. Old screens use `AutoScale(w, h)` on a fixed-size Stage; either is fine, do not mix them in one screen.
- Add the screen name to `Preview.client.luau` so `ReplicatedStorage:SetAttribute("UIPreview", "<name>")` shows it in Play.
- Use `Button`, `Panel`, `ItemCard`, `Chip`, `Progress`, `Text`, `Textures.backdrop`. Prefer a new component over copying layout code into a screen.
- UI sounds only through `src/client/UI/UISounds.luau`. `Button` plays "focus" on hover; the caller plays "activate" (the dialogue controller already does).

## Vide 0.4.1 gotchas found the hard way

- Reactive props are functions: `Size = function() return ... end`. Children go in the array part of the prop table. Pass a source to a prop directly (`MaxVisibleGraphemes = visibleGraphemes`).
- `MountScreen` returns an idempotent teardown that ends the Vide scope and destroys its ScreenGui. Give dynamic components their own cleanup when they leave the tree before the screen unmounts.
- Springs: `Vide.spring(source, period, dampingRatio)` steps itself on Heartbeat. Use `Motion.spring(goal, period?, from?)`; `from` animates in from that value (used by Progress).
- Keep scale-sized stripes and textures outside the auto-sized content frame. Attach `Responsive.measure(function(size) height(size.Y) end)` to that inner frame and size the decorated shell from its measured height. The measurement waits for parenting and reports unscaled layout pixels.
- All `Button` variants can be reactive. Changing to or from `"ghost"` updates the existing button's background, padding, stroke, and text color.
- Keep rendering the last dialogue node while the bar fades out (`lastNode` in DialogueView) so it does not flash empty.
- Each Studio preview mount loads a fresh copy of the client UI modules. Clear and set `UIPreview` again to read changes present in the current Play client. Restart Play after editing gameplay modules or applying edits to the Edit DataModel.

## Textures and assets

- IDs live in `Theme.textures` (table of Decal and Image IDs in `docs/ui-design-system.md`). `ImageLabel` needs the **Image** ID, not the Decal ID. Read it with `InsertService:LoadAsset(decalId)` then `Decal.Texture`.
- Uploads use `open_cloud_invoke` (POST `/assets/v1/assets`, scopes `asset:read asset:write`, creator is the user's userId) and need the `assets` folder approved in Assistant Settings -> MCP Permissions. `.webp` is not accepted (`kek_rays` was skipped).
- Console noise about sounds `16537494029` and `16537489719` ("not authorized") comes from the place, not from this code.

## Verifying in Studio (MCP)

1. `start_stop_play` true.
2. Teleport the character next to the tagged `DialoguePrompt` and fire it with `prompt:InputHoldBegin()` / `InputHoldEnd()` from a Client `execute_luau`. Wait about 3 s.
3. `screen_capture` to look at it. Check panel size and text size from the instances in the same call.
4. Click with `user_mouse_input` using `instance_path` (script-level `VirtualInputManager` is blocked). Example path: `LocalPlayer.PlayerGui.DialogueGui.Scaled.DialoguePanel.Content.Choices.DialogueButton`.
5. For screens: set the `UIPreview` attribute from a Client `execute_luau`.
6. Confirm for dialogue changes (AGENTS.md): choose, cancel, close, camera restored, prompt re-enabled.
7. Stop Play when done.

## Ownership notes

- The Dialogue system (controller, camera, server, catalog) belongs to another agent. Only `DialogueView.luau` was replaced (same signature `function(playerGui, state, choose, cancel)`) and `DialogueCatalog.luau` had its text translated. The pre-change view was backed up outside the repo and was never committed.
- Workspace instances are only changed through the Studio MCP, never through files (AGENTS.md).

## Suggested next steps

1. Re-verify Shop, HUD and IncidentResult after the Motion/Responsive changes; move them to `Responsive.container`.
2. Check small viewports and touch targets (buttons are about 56 px tall at 1080p).
3. Gamepad/keyboard focus states (`SelectionGained` already mirrors hover on `Button`).
4. Wire screens to real data and server-validated actions.
5. Add screens in Figma first, then port.
