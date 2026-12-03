# PoliceSimFramework

A Roblox Studio starter project for a police simulator with recurring calls. The prototype will include a gear shop, an on-duty flow, and two repeatable calls.

## Development setup

- `rokit install` installs the pinned versions of Rojo and Wally.
- `wally install` installs the dependencies declared in `wally.toml`.
- `default.project.json` maps `src/client`, `src/server`, and `src/shared` to Roblox Studio.

## Asset uploads

Put logos, textures, and other files intended for Roblox uploads in `uploads/`. The contents of this folder stay local and are ignored by Git.

In the published development game, open **Assistant Settings → MCP Permissions → Open Cloud upload directories**, add the absolute path to `uploads/`, and save. Asset uploads also require the asset creation scope for the intended game and account.

## Repository language

Use English for documentation, code identifiers, comments, and commit messages.
