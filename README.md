# PoliceSimFramework

A Roblox police simulator prototype built around an endless patrol loop. Players gear up at the station, go on duty, respond to calls, and become available for another call after each resolution.

## Gameplay loop

1. **Go on duty.** Ask Jonas where to start your shift and follow the arrow and beam to Dispatcher Hayes. Hayes puts the player on the Police team and directs them to Carter.
2. **Gear up.** Equip the patrol uniform at Carter's locker. Then collect the free P320 or another unlocked weapon from Morgan at the armory.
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

## Patrol duty

The **Clear the hideout** call sends the assigned officer to three armed suspects. They give a brief warning and fire an opening volley when the officer approaches within sight. Defeat all three to earn $600 and 250 XP. When the hideout is unavailable, the radio offers the station entrance check. Report the entrance clear to Bennett to earn $150 and 50 XP.

`src/server/Missions/MissionService.luau` owns mission assignments and progress. The hideout reserves its single set of suspects to one officer at a time. If any suspect is defeated, that encounter is spent until the server restarts. The place owns the suspects (`MissionTarget`) and destination (`MissionWaypoint`). The targets share a `MissionId` and have unique `MissionTargetId` attributes. Ending the shift or respawning returns the officer to Civilian and removes the issued weapon. The place owns the Police and Civilian teams and their matching spawn locations.

The station place owns the R6 NPCs and their dialogue prompts. Prompts use the `DialoguePrompt` tag and a `DialogueId` attribute. On keyboard, press **K** to interact and **Q/E** to lean.

Morgan issues the stock SPEARHEAD P320, Taurus 82, Mossberg 590, AKS-74U, and M4A1 MODDED. The armory previews the same models used by SPEARHEAD. `src/shared/ArmoryCatalog.luau` defines prices and XP requirements. Existing purchases unlock the corresponding replacement through the original saved IDs. Officers carry one issued weapon at a time.

## SPEARHEAD R6 setup

The runtime comes from Nyemse's [SPEARHEAD v1.3.0](https://github.com/Nyemse/SPEARHEAD). See [the license](vendor/spearhead/LICENSE) and [upstream setup](https://github.com/Nyemse/SPEARHEAD/wiki/Setup).

- **Rojo** owns the server, player and character scripts, shared modules, configuration, remotes, and the stock armory templates. Animations, sounds, HUD, and effects that depend on Roblox instances stay in binary models. Edit the Luau sources in `vendor/spearhead`.
- **Studio** owns `ReplicatedStorage.SPH_Assets.Ammo`, `Arms`, `Projectiles`, and `WeaponModels`. Import [SPH_PlaceAssets.rbxm](vendor/spearhead/SPH_PlaceAssets.rbxm) under ReplicatedStorage if `SPH_Assets` does not exist yet. If it does, move the four folders into the existing `SPH_Assets` and remove the empty imported wrapper. This keeps protected MeshPart data out of live sync.
- In Studio Edit, create `Workspace.SPH_Workspace` with five Folder children named `Projectiles`, `Cache`, `Bodies`, `Shells`, and `Drops`. Set the experience avatar type to **R6 Only**. The demo map, ammo/gun boxes, and animation editing rigs are available in the original upstream package.
- When migrating an existing place, check the Rojo reconciliation and remove remaining legacy ACS roots from that place before Play. The legacy roots are `Workspace.ACS_WorkSpace`, `ReplicatedStorage.ACS_Engine`, `ServerStorage.ACS_Tools`, `ServerScriptService.ACS_Server`, both starter containers' `ACS_Client`, and `StarterCharacterScripts.OmniDirectionalTurning` and `ScopeParallax`. Preserve the station models, teams, equipment, and mission tags.

Play as a new officer and start duty with Hayes. Equip the uniform at Carter, inspect and collect the P320 from Morgan, then equip, aim, fire, and reload. Open and close dialogue with the weapon equipped, then verify camera and controls recover. Verify dispatch starts after collection and that ending duty removes the issued tool. Check Output for animation load errors. The animation IDs come directly from the provided package. If the experience lacks permission, the asset owner can grant the experience access to the existing IDs.

## Asset uploads

Put logos, textures, and other files intended for Roblox uploads in `uploads/`. The contents of this folder stay local and are ignored by Git.

In the published development game, open **Assistant Settings → MCP Permissions → Open Cloud upload directories**, add the absolute path to `uploads/`, and save. Asset uploads also require the asset creation scope for the intended game and account.

## Repository language

Use English for documentation, code identifiers, comments, and commit messages.
