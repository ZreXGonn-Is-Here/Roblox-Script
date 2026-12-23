# Roblox Scripts

A collection of original Luau experiments for Roblox Studio.

## Project: Click-to-Teleport

Click or tap a point on walkable ground to teleport your character there. This implementation is designed for an experience you own or are authorized to edit in **Roblox Studio**. It is not a Delta/executor script and is not intended to affect other people's experiences.

### Files

- `ServerScriptService/ClickToTeleport.server.lua` — creates the RemoteEvent and validates teleport requests on the server.
- `StarterPlayer/StarterPlayerScripts/ClickToTeleport.client.lua` — detects mouse clicks and mobile taps, then requests a teleport.

### Install in Roblox Studio

1. Open your own experience in Roblox Studio.
2. In **Explorer**, open **ServerScriptService**.
3. Create a **Script** named `ClickToTeleport.server.lua`, then paste the matching file from this repository.
4. Open **StarterPlayer → StarterPlayerScripts**.
5. Create a **LocalScript** named `ClickToTeleport.client.lua`, then paste the matching file from this repository.
6. Press **Play** to test. Click or tap a walkable surface.
7. To change the maximum teleport distance or cooldown, edit the constants near the top of the server script.

The server creates `ClickToTeleportRequest` in ReplicatedStorage automatically. Do not create a second RemoteEvent with the same name.

### Behavior and safety

- Supports mouse clicks and touchscreen taps.
- Ignores input already processed by Roblox UI.
- The server checks the player's character, request type, cooldown, distance, and whether the destination has a walkable collidable surface.
- Teleport distance is limited to 150 studs by default.
- Cooldown is 0.75 seconds by default.
- This is a gameplay mechanic. Use it only in an experience you own or have permission to modify.

### Notes

The scripts are intended to be installed as Script and LocalScript objects in Roblox Studio. They are not a standalone `loadstring(game:HttpGet(...))()` executor payload.
