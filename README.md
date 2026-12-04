# PoliceSimFramework

A Roblox police simulator prototype built around an endless patrol loop. Players gear up at the station, go on duty, respond to calls, and become available for another call after each resolution.

## Gameplay loop

1. **Go on duty.** Ask Jonas where to start your shift and follow the on-screen arrow and beam to Sergeant Reed. Reed moves the player to Police, issues the standard Glock 22, and directs the officer to Dispatcher Hayes. The player HUD shows whether the officer is on duty.
2. **Gear up.** Talk to Carter to equip the patrol uniform, duty belt, and patches. Morgan runs the weapon shop. Officers can buy unlocks or equip a weapon they already own. Both stations require an active shift.
3. **Respond to the call.** Follow an on-screen arrow to the assigned NPC at the call location. Talk to the NPC to learn what happened and accept the mission.
4. **Resolve the incident.** Complete the objective at the location. Once the incident is resolved, the player becomes available for the next call.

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

Start a shift with Reed and speak with Dispatcher Hayes. The **Clear the hideout** call points officers to three armed suspects. When the assigned officer approaches within sight, the suspects give a brief warning and fire an opening volley. The call is resolved after all three are defeated. The station entrance check remains available as a separate call with Bennett.

`src/server/Missions/MissionService.luau` owns mission assignments and progress. The hideout reserves its single set of suspects to one officer at a time. If any suspect is defeated, that encounter is spent until the server restarts. The place owns the suspects (`MissionTarget`) and destination (`MissionWaypoint`). The targets share a `MissionId` and have unique `MissionTargetId` attributes. Ending the shift or respawning returns the officer to Civilian and removes the issued weapon. The place owns the Police and Civilian teams and their matching spawn locations.

The station place owns the R6 NPCs and their dialogue prompts. Morgan uses the same uniform and rig as Bennett with a different skin tone and face. The prompts are tagged `DialoguePrompt` and use a `DialogueId` attribute. On keyboard, press **K** to interact. ACS keeps **Q/E** for leaning.

The place also owns `Workspace.ACS_WorkSpace` with its `Server`, `Client`, `Breach`, `Doors`, `AI`, `DroppedGuns`, and `Ragdolls` folders.

Rojo maps the selected runtime files from `vendor/acs`. They come from the sales release `ACSWumpus1.4.5.rbxl`. The release's Config carried the previous version string, so the import corrects it to 1.4.5. The weapon shop offers the standard Glock 22 and four unlocks (P226, CBC Pump, MP5, and M4 [EOTech]). Prices are defined in `src/shared/ArmoryCatalog.luau`. Purchases use in-game cash, save in the player profile, and allow re-equipping a purchased weapon without another charge. Officers carry one issued weapon at a time.

The shop shows weapon thumbnails in a vertical catalog. Select an entry, drag over the model to rotate it, and use the mouse wheel or zoom buttons to inspect it. A fast drag carries momentum into the spring-driven orbit, and grabbing the model again interrupts it. The shop respects the Roblox Reduce Motion setting. The original PNGs are in `assets/armory/`, and their Roblox image IDs are in `src/client/Armory/Thumbnails.luau`.

The ACS demo arsenal, dropping, and visible chest holsters are disabled. The ACS client pauses weapon input, camera updates, and the first-person model during station interactions. Optional ACS settings, coordinates, interaction, and status overlays are disabled for the station flow, as are NVG, the medical inventory, and the demo account-age restriction. The archived bandage sound has an empty asset reference.

## Asset uploads

Put logos, textures, and other files intended for Roblox uploads in `uploads/`. The contents of this folder stay local and are ignored by Git.

In the published development game, open **Assistant Settings → MCP Permissions → Open Cloud upload directories**, add the absolute path to `uploads/`, and save. Asset uploads also require the asset creation scope for the intended game and account.

## Repository language

Use English for documentation, code identifiers, comments, and commit messages.
