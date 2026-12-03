# PoliceSimFramework

A Roblox police simulator prototype built around an endless patrol loop. Players gear up at the station, go on duty, respond to calls, and become available for another call after each resolution.

## Gameplay loop

1. **Visit the gear locker.** Talk to Carter at the police station to preview and equip the patrol uniform, duty belt, and either shoulder patch. Ask another officer for directions to get an on-screen arrow.
2. **Go on duty.** Talk to a second station NPC to start a shift, collect duty equipment, and receive the first call.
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

## Asset uploads

Put logos, textures, and other files intended for Roblox uploads in `uploads/`. The contents of this folder stay local and are ignored by Git.

In the published development game, open **Assistant Settings → MCP Permissions → Open Cloud upload directories**, add the absolute path to `uploads/`, and save. Asset uploads also require the asset creation scope for the intended game and account.

## Repository language

Use English for documentation, code identifiers, comments, and commit messages.
