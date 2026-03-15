# Install Into Roblox Studio

## 1. Create these services and folders

In Explorer, create:

```text
ReplicatedStorage
  Shared
    Configs
    Util
  Remotes

ServerScriptService
  Services
  Main

StarterPlayer
  StarterPlayerScripts
    UIController

Workspace
  Ignore
```

## 2. Copy files from this package

### ReplicatedStorage
Put:
- `src/ReplicatedStorage/Shared/Configs/*`
- `src/ReplicatedStorage/Shared/Util/*`

### ServerScriptService
Put:
- `src/ServerScriptService/Services/*` inside `ServerScriptService > Services`
- `src/ServerScriptService/Main.server.lua` as `ServerScriptService > Main`

### StarterPlayerScripts
Put:
- `src/StarterPlayer/StarterPlayerScripts/UIController.client.lua` inside `StarterPlayer > StarterPlayerScripts`

## 3. Game settings

Open:
- Home
- Game Settings
- Security

Turn on:
- Enable Studio Access to API Services

## 4. Gamepass IDs

Open:
`ReplicatedStorage > Shared > Configs > GamepassConfig.lua`

Replace the placeholder `0` values with your real gamepass IDs later.

## 5. Testing loop

Press Play.

Expected result:
- a runtime UI appears
- two prototype worlds are generated
- enemies spawn
- you can train for power
- you can click enemies to attack
- coins drop on kill
- hatch characters from the world egg
- equipped followers appear and follow you
- teleport menu works
- save/load works in Studio if API Services is enabled

## 6. Known limits in this starter package

- placeholder follower visuals only
- no slash VFX yet
- no premium currency yet
- no marketplace icon art
- no custom map art yet
