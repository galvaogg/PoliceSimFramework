# UI design system (Siren)

Figma source: `PoliceSimFramework UI` (pages Design System and Screens). Code lives in `src/client/UI`.

## Tokens

`src/client/UI/Theme.luau` mirrors the Figma variables: `Theme.color`, `Theme.space`, `Theme.stroke`, `Theme.text` (Oswald) and `Theme.textures`. Change a value there, not in a component.

Font: `rbxasset://fonts/families/Oswald.json` (Regular, Medium, Bold). Same family as Figma, so no substitute is needed.

## Language, text size and motion

All interface copy is English. Text sizes are defined for 1080p (body 24, button 24, heading 30, title 38); `Responsive.container` scales the whole interface from that reference (clamped to 0.85x-2x) so text stays proportional on every screen.

`Motion.spring(goal, period?, from?)` wraps Vide's critically damped spring (no overshoot). Periods live in `Theme.motion` (fast 0.12, base 0.22, slow 0.38). Buttons and cards ease color on hover and press, progress bars ease to new values, and the dialogue bar slides up and fades in, follows its content height, and fades out on close. Vide steps springs on Heartbeat by itself.

## Components (`src/client/UI/Components`)

| Module | Use |
|---|---|
| `Text(style, props)` | TextLabel with a Theme text style |
| `Button(props)` | `primary`, `secondary` or `ghost`; `variant` and `disabled` may be functions |
| `Chip(props)` | `alert`, `neutral`, `success` tag |
| `Progress(props)` | 0..1 bar |
| `Panel(props, body)` | Titled container with textured backdrop |
| `ItemCard(props)` | Shop item, `default` / `selected` / `owned` |
| `ObjectiveCard(props)` | Mission objective for the HUD |
| `ProfileCard(props)` | Always-on HUD card: avatar, name, rank chip, rank progress |
| `CashPlate(props)` | Always-on HUD balance with eased amount and +/- delta (create inside a Vide root) |
| `Textures.backdrop(opts)` | Halftone (red left, blue right), speed lines, edge glow |

`AutoScale(refW, refH)` fits a fixed-size layout (1920 x 1080 from Figma) to the viewport.

Keep scale-sized decoration in the outer shell. `Panel`, `ObjectiveCard` and the dialogue bar size that shell from an inner content frame. `Responsive.measure` reads its unscaled layout height after parenting.

## Dialogue

`src/client/Dialogue/DialogueView.luau` now renders the Siren wide bar. Its signature, typewriter, sounds and the `choose` / `cancel` contract are unchanged. Replies wrap onto extra rows, so any number of choices works; one reply becomes the primary button. The previous view (blue panel) was replaced; it was never committed, so a backup copy was kept outside the repository.

The dialogue uses larger Oswald styles for the speaker (38), line (34), replies (30), and exit action (28). Reply and exit buttons are limited to the width of the choice area. The dialogue camera hides the local avatar while framing the NPC and restores its previous visibility when the shot ends.

## Textures

`Theme.textures` holds the Image asset IDs of the white originals, tinted at runtime with `ImageColor3`. Empty IDs skip a layer, so the UI also works without them.

| Key | Source file | Decal ID (upload) | Image ID (used in code) |
|---|---|---|---|
| `halftone` | `assets/kek_square_halftone_1.png` | 139428048790998 | 72473914833198 |
| `speedlines` | `assets/kek_speedlines_1.png` | 86120089863307 | 83860541193756 |
| `light` | `assets/kek_light_1.png` | 75595887832338 | 76809292300186 |
| `slash` | `assets/kek_slash_1.png` | 83257219335775 | 120970796168889 |

Uploads were created as Decals, which also creates an Image asset. `ImageLabel` needs the Image ID (read it with `InsertService:LoadAsset(decalId)` and `Decal.Texture`). Uploading through the Studio MCP needs the `assets` directory approved under Assistant Settings -> MCP Permissions -> Open Cloud upload directories.

## Player HUD (always on screen)

`Screens/PlayerHud` is mounted at join by `src/client/PlayerHud/PlayerHudController.client.luau`: profile and rank at the top left, cash at the top right (48 px margins, `DisplayOrder` 4, `ResetOnSpawn` false). It reads the Player attributes `Cash` and `Xp` (numbers, server-owned) through `PlayerHudData`, after the server sets `StatsLoaded`; the rank comes from `src/shared/RankCatalog.luau` (`standing(xp)`). `MissionHud` no longer draws cash and sits below the profile card.

## Player stats (server)

`src/server/PlayerStats`: `PlayerStatsStore` (DataStore `PlayerStats_v1`, key `Player_<userId>`, retries), `PlayerStats` (in-memory profile and API) and `PlayerStatsService.server.luau` (load on join, autosave every 60 s, save on leave and shutdown). Other server systems call `PlayerStats.addCash`, `trySpend` (charges only when the balance covers it) and `addXp` (returns whether the player ranked up). Clients never send amounts. A failed load kicks the player in a live server so a zeroed profile never overwrites saved data; Studio falls back to an unsaved session. Limit: no session lock yet, so two servers holding the same player could overwrite each other.

In Studio, chat `/cash 500`, `/spend 200` or `/xp 800` to test the HUD.

## Previewing screens

Screens in `src/client/UI/Screens` (`Shop`, `MissionHud`, `IncidentResult`) use placeholder data. In Play mode, set `ReplicatedStorage:SetAttribute("UIPreview", "shop")` (or `"hud"`, `"playerhud"`, `"result"`) from the client command bar; set it to `nil` to remove the screen. Nothing sets this attribute in gameplay.

## Armory (weapon shop)

`src/client/Armory/ArmoryView.luau` is a full-screen layout without a window frame. The selected weapon is inspected in 3D at the centre over a red/blue Siren band (`WeaponInspect`: drag, inertia, zoom, reset, springs, Reduce Motion). Below it sit the name, ownership or price status and a large Buy / Equip button, then a horizontal carousel centred at the bottom: the selected card is larger, neighbours shrink, and the arrow buttons or Left/Right keys step through it. The top inset is read from `GuiService:GetGuiInset()` (minimum 58 px) so the Roblox topbar never covers the title. Purchases stay server-validated; the view only requests them.
