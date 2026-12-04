# PoliceSimFramework

A Roblox police simulator prototype built around an endless patrol loop. Players gear up at the station, go on duty, respond to calls, and become available for another call after each resolution.

## Gameplay loop

1. **Go on duty.** Ask Jonas where to start your shift and follow the arrow and beam to Dispatcher Hayes. Hayes puts the player on the Police team and directs them to Carter.
2. **Gear up.** Equip the patrol uniform at Carter's locker. Then collect the free Glock 22 or another unlocked weapon from Morgan at the armory.
3. **Respond to the call.** The first radio offer arrives 12 seconds after collecting a weapon. Accept it in the HUD and follow the waypoint.
4. **Resolve the incident.** Complete the objective to earn cash and XP. The HUD shows the payout, and the radio offers another call after 45 seconds.

## Prototype scope

Build one police station flow, one gear shop, and two distinct, repeatable incidents. Each incident needs a location, a brief dialogue that explains the situation, and a clear objective. The prototype is ready to demonstrate once a player can complete both incidents and receive another call without restarting the game.

## Art and interface direction

- Build the shop, dialogue, and mission UI with Vide.
- Use a blue simulator-style UI with clear buttons, legible text, and a consistent look across the shop, dialogue, and mission prompts.
- Use recognizable U.S. police department references for uniforms, equipment, and station props. Source assets that fit the setting and can be used in the prototype.
- Plan the UI in Figma with Claude before implementing it in Roblox Studio.

## Development setup

Run these commands from the repository root:

```powershell
rokit install
wally install
rojo serve
```

Connect the Roblox Studio Rojo plugin to `localhost` on port `7777`. Install the plugin with `rojo plugin install` if it is missing.

The project maps `src/client`, `src/server`, and `src/shared` to Roblox Studio. Wally installs Vide for the UI and Trove for cleaning up incidents. Both modules appear under `ReplicatedStorage.Packages` after `wally install`. If you reinstall dependencies during development, stop Rojo first and start it again after Wally finishes.

See [repository rules](AGENTS.md) for script placement, networking, and Studio-owned objects.

## Dialogue

Jonas starts a conversation through `Head.DialogueAnchor.DialoguePrompt`. In Play mode, activate the prompt and choose a reply, or press X to leave. Click the line to reveal the rest of the text immediately.

To add a conversation, define its speaker, starting node, and choices in `src/server/Dialogue/DialogueCatalog.luau`. In Studio, add a `ProximityPrompt` to the NPC's part or attachment, tag it `DialoguePrompt`, and set its `DialogueId` string attribute to the catalog key. The NPC model needs a `Head` part for camera framing.

## Gear locker

The locker uses the Siren shop design system and assets from `ReplicatedStorage.Equipment`. Categories on the left filter the catalog and frame the avatar by outfit, waist, or shoulder. The preview keeps equipped and tried-on pieces together as the player browses. `src/shared/LockerCatalog.luau` maps the standard uniform and belt and the four variants for each patch slot. **Equip outfit** applies the displayed combination to the current character through Carter's dialogue session. Gear is cosmetic and resets when the character respawns.

The locker waypoint drives the HUD arrow and the place's `LockerGuideRig` model. The model owns two disabled curve beams in `Lanes` and red/blue beam pairs with shared tips in `Chevrons`. The client animates the authored beams locally until arrival. The HUD arrow also works in places without the rig.

## Patrol duty and ACS

The **Clear the hideout** call sends the assigned officer to three armed suspects. They give a brief warning and fire an opening volley when the officer approaches within sight. Defeat all three to earn $600 and 250 XP. When the hideout is unavailable, the radio offers the station entrance check. Report the entrance clear to Bennett to earn $150 and 50 XP.

`src/server/Missions/MissionService.luau` owns mission assignments and progress. The hideout reserves its single set of suspects to one officer at a time. If any suspect is defeated, that encounter is spent until the server restarts. The place owns the suspects (`MissionTarget`) and destination (`MissionWaypoint`). The targets share a `MissionId` and have unique `MissionTargetId` attributes. Ending the shift or respawning returns the officer to Civilian and removes the issued weapon. The place owns the Police and Civilian teams and their matching spawn locations.

The station place owns the R6 NPCs and their dialogue prompts. Morgan uses the same uniform and rig as Bennett with a different skin tone and face. The prompts are tagged `DialoguePrompt` and use a `DialogueId` attribute. On keyboard, press **K** to interact. ACS keeps **Q/E** for leaning.

The place also owns `Workspace.ACS_WorkSpace` with its `Server`, `Client`, `Breach`, `Doors`, `AI`, `DroppedGuns`, and `Ragdolls` folders.

Rojo maps the selected runtime files from `vendor/acs`. They come from the sales release `ACSWumpus1.4.5.rbxl`. The release's Config carried the previous version string, so the import corrects it to 1.4.5. The Glock 22 is free. The P226 costs $500. The CBC Pump, MP5, and M4 require 250, 500, and 1,000 XP respectively, plus the price shown in the armory. Requirements and prices are defined in `src/shared/ArmoryCatalog.luau`. The active profile saves cash, XP, and unlocked purchases. Officers carry one issued weapon at a time.

The shop shows weapon thumbnails in a vertical catalog. Select an entry, drag over the model to rotate it, and use the mouse wheel or zoom buttons to inspect it. A fast drag carries momentum into the spring-driven orbit, and grabbing the model again interrupts it. The shop respects the Roblox Reduce Motion setting. The original PNGs are in `assets/armory/`, and their Roblox image IDs are in `src/client/Armory/Thumbnails.luau`.

The ACS demo arsenal, dropping, and visible chest holsters are disabled. The ACS client pauses weapon input, camera updates, and the first-person model during station interactions. Optional ACS settings, coordinates, interaction, and status overlays are disabled for the station flow, as are NVG, the medical inventory, and the demo account-age restriction. The archived bandage sound has an empty asset reference.

## Asset uploads

Put logos, textures, and other files intended for Roblox uploads in `uploads/`. The contents of this folder stay local and are ignored by Git.

In the published development game, open **Assistant Settings → MCP Permissions → Open Cloud upload directories**, add the absolute path to `uploads/`, and save. Asset uploads also require the asset creation scope for the intended game and account.

## Repository language

Use English for documentation, code identifiers, comments, and commit messages.
