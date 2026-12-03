# PoliceSimFramework repository rules

## Studio and Rojo ownership

- Create and edit all Workspace instances through Roblox Studio MCP in Edit mode. NPC rigs, parts, attachments, spawn points, and proximity prompts belong to the place. Gameplay scripts must never create or reconstruct them.
- Keep game code and static infrastructure outside Workspace in Rojo. Define shared remotes in `default.project.json`. Client presentation may create GUI and audio instances outside Workspace.
- Use tags for discoverable scene roles and attributes for stable IDs. Keep scripts independent of Workspace folder names and NPC display names. Check the linked place in Studio after scene edits.

## Script organization

- Group files by feature under each execution context. Dialogue lives in `src/server/Dialogue` and `src/client/Dialogue`. Use the same layout for new features.
- `src/server` owns gameplay state, validation, and private content. Use a `*.server.luau` entry point and sibling modules for data or logic with an independent responsibility.
- `src/client` owns camera, input, local sound, and Vide UI. Use a `*.client.luau` entry point to connect those modules to shared remotes and player lifecycle events.
- Use `src/client/UI/UISounds.luau` for UI audio. Components play cues by name. Keep asset IDs, gain, and playback settings in the cue catalog. Verify replacement assets load in the intended experience.
- `src/shared` holds only contracts and utilities used by both contexts. Place code there when both sides need it. Everything in `ReplicatedStorage` is visible to clients.
- Use English for identifiers and documentation. Player-facing copy is English too: the project's primary language is always English. For UI work read `docs/ui-workflow.md` and `docs/ui-design-system.md` first.

## State and networking

- The server validates the player, current state, range, and request payload before a gameplay transition. The client sends the requested action. Rewards, purchases, and mission progress are decided by server-side code.
- Keep temporary state scoped to its owner, such as a conversation, player, or incident. Release connections, presentation state, and scheduled work when that scope ends. Reuse Trove where it simplifies cleanup.
- Test new features through the normal Studio interaction. For dialogue changes, check open, choose, close, and camera restoration in Play mode.

## Git workflow

- For small, focused changes, validate the work, commit directly on `main`, push, and verify the push.
- For substantial changes, use a task branch. After validation, commit, push, verify the push, and open a pull request targeting `main`. Wait for the user's approval before merging.
- Remove merged task branches locally and remotely. Remove abandoned task branches once the user confirms their unmerged work can be discarded.
