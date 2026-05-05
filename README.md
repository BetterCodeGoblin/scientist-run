# Scientist Run - Roblox Code Scaffold

Full architecture for a parkour-action game with guards, hazards, multiplayer sync, and boss fight.

## Overview

**Scientist Run** is a multiplayer platformer where players navigate obstacle courses while evading guards, collecting powerups, and defeating a final boss. This scaffold provides the core systems:

1. **PlayerMovement.lua** — Parkour mechanics (walk, jump, wall-jump, slide, air control)
2. **GuardAI.lua** — Patrol guards with detection and chase behavior
3. **MultiplayerSync.lua** — Network synchronization and interpolation
4. **HazardSystem.lua** — Spike traps, moving platforms, fire, electricity, pits
5. **LevelManager.lua** — Stage loading, checkpoints, progression, scoring
6. **BossFightController.lua** — Tim Drive 3-phase boss fight

## Folder Structure

```
Scientist-Run/
├── PlayerMovement.lua          # Player controller
├── GuardAI.lua                 # NPC enemy behavior
├── MultiplayerSync.lua         # Network and interpolation
├── HazardSystem.lua            # Level obstacles
├── LevelManager.lua            # Progression and scoring
├── BossFightController.lua     # Boss arena fight
├── README.md                   # This file
├── INTEGRATION_GUIDE.md        # Setup and integration steps
└── Examples/
    ├── MainGameController.lua  # Top-level orchestrator
    ├── GameUI.lua              # HUD and menus
    └── AssetConfig.lua         # Asset paths and configuration

Workspace/
├── Levels/
│   ├── Level1/
│   │   ├── Spawn1 (Part)
│   │   ├── Checkpoint1 (Part)
│   │   ├── Checkpoint2 (Part)
│   │   ├── Hazards/
│   │   │   ├── SpikeBlock1
│   │   │   ├── FireZone1
│   │   │   └── MovingPlatform1
│   │   └── Enemies/
│   │       └── Guard1 (Model)
│   └── Level2/
│       └── ...
├── Boss/
│   └── TimDrive (Model with Humanoid)
└── Arena/
    └── BossArena (Part or Folder)

ReplicatedStorage/
├── Events/
│   ├── SyncPosition (RemoteEvent)
│   ├── SyncAnimation (RemoteEvent)
│   ├── LevelLoaded (RemoteEvent)
│   ├── CheckpointReached (RemoteEvent)
│   ├── LevelComplete (RemoteEvent)
│   ├── BossAttack (RemoteEvent)
│   └── BossPhaseChange (RemoteEvent)
└── Models/
    └── (Character templates, animations, etc.)
```

## Quick Start

### 1. Place Scripts in ServerScriptService

```lua
-- ServerScriptService/MainGameController.lua
local PlayerMovement = require(game.ServerScriptService.PlayerMovement)
local GuardAI = require(game.ServerScriptService.GuardAI)
local LevelManager = require(game.ServerScriptService.LevelManager)
local BossFightController = require(game.ServerScriptService.BossFightController)

local levelManager = LevelManager.new()
levelManager:LoadLevel(1)

game.Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        local movement = PlayerMovement.new(player, character)
    end)
end)
```

### 2. Create Remote Events in ReplicatedStorage

Create folder `ReplicatedStorage/Events` with these RemoteEvents:
- `SyncPosition`
- `SyncAnimation`
- `LevelLoaded`
- `CheckpointReached`
- `LevelComplete`
- `BossAttack`
- `BossPhaseChange`

### 3. Set Up Levels in Workspace

Create `Workspace/Levels/Level1/` folder with:
- **Spawn1** (Part) — Player spawn location
- **Checkpoint1, Checkpoint2, ...** (Parts) — Checkpoint locations
- **Hazards/** folder — Spike traps, fire, platforms (named appropriately for auto-detection)
- **Enemies/** folder — Guard models

### 4. Configure Boss Arena

Create `Workspace/Boss/` with:
- **TimDrive** (Model) — Boss character with Humanoid and animations
- **BossArena** (Part) — Arena boundary for keeping boss in place

### 5. Connect Checkpoint Detection

```lua
-- In a server script
local levelManager = require(game.ServerScriptService.LevelManager)
local currentLevel = levelManager:GetCurrentLevelData()

for _, checkpoint in ipairs(currentLevel.checkpoints) do
    checkpoint.part.Touched:Connect(function(hit)
        local character = hit.Parent
        if character:FindFirstChild("Humanoid") then
            local player = game.Players:GetPlayerFromCharacter(character)
            levelManager:OnCheckpointReached(player, checkpoint.index)
        end
    end)
end
```

## Configuration

Each module has a `CONFIG` table at the top. Common settings:

- **PlayerMovement**: Walk speed, jump power, wall-jump strength, air control
- **GuardAI**: Detection range, chase speed, comedic behavior chance
- **HazardSystem**: Damage values, knockback amounts, burn duration
- **LevelManager**: Lives per level, checkpoint bonuses, time limits
- **BossFightController**: Boss health, attack intervals, damage per attack

Adjust these values during playtesting for desired difficulty.

## Integration Points

### Adding Custom Animations

In **MultiplayerSync.lua**, replace `GetCurrentAnimationState()` with your animation tracking:

```lua
function MultiplayerSync:GetCurrentAnimationState()
    return self.character.MovementState.Value or "idle"
end
```

### Adding Powerups

Create powerup parts with CollisionGroup. Detect in a separate system:

```lua
local powerupFolder = workspace.Powerups
powerupFolder.DescendantAdded:Connect(function(descendant)
    if descendant:IsA("BasePart") then
        descendant.Touched:Connect(function(hit)
            local player = game.Players:GetPlayerFromCharacter(hit.Parent)
            if player then
                ApplyPowerup(player, descendant.Name)
            end
        end)
    end
end)
```

### Custom Guard Behaviors

Extend **GuardAI.lua** with new states:

```lua
local STATES = {
    IDLE = "idle",
    PATROL = "patrol",
    -- Add custom:
    FLEEING = "fleeing",
    INVESTIGATING = "investigating",
}

function GuardAI:FleingBehavior()
    -- Custom behavior
end
```

### Adding Sound and Particles

Use RemoteEvents to trigger effects on clients:

```lua
local SoundEffectEvent = ReplicatedStorage.Events.PlaySoundEffect

BossFightController:AttackShockwave()
SoundEffectEvent:FireAllClients("shockwave", self.rootPart.Position)
```

## TODO List by Priority

### Phase 1 (Core Gameplay)
- [ ] Tune jump and movement physics
- [ ] Implement guard attack mechanics (touching player = caught)
- [ ] Add checkpoint save/respawn
- [ ] Create test level with 2-3 checkpoints
- [ ] Implement level complete condition

### Phase 2 (Polish)
- [ ] Add animations for movement states
- [ ] Sound effects for jump, land, guard alert
- [ ] Hazard visual effects (fire particles, electricity)
- [ ] Level loading transitions
- [ ] Basic UI (health bar, checkpoint marker)

### Phase 3 (Boss & Multiplayer)
- [ ] Boss attack hit detection
- [ ] Boss health bar
- [ ] Multiplayer position interpolation testing
- [ ] Animation sync validation
- [ ] Victory screen and level completion

### Phase 4 (Features)
- [ ] DataStore persistence
- [ ] Leaderboard
- [ ] Multiple levels
- [ ] Difficulty settings
- [ ] Cosmetics/customization

## Known Limitations

- **No climbing mechanic yet** — Wall-slide detects walls but doesn't implement upward movement
- **Pathfinding is basic** — Guards use simple MoveTo, not PathfindingService
- **No lag compensation** — Position updates sync but don't predict player movement
- **Hazard combos not implemented** — Fire + electricity doesn't create stronger effect
- **Boss minions not spawned** — Phase 3 summon exists as stub

## Testing Checklist

- [ ] Player can jump and wall-jump
- [ ] Guards detect and chase players
- [ ] Hazards deal damage and knockback
- [ ] Checkpoints save and respawn works
- [ ] Level loads and completes
- [ ] Boss attacks deal damage
- [ ] Multiplayer: Player A sees Player B move
- [ ] Multiplayer: Checkpoints sync across clients

## Support

Each script has `TODO` comments marking areas needing implementation or optimization. Read them carefully when integrating.

For questions on a specific system:
1. Read the module's comments and config
2. Check INTEGRATION_GUIDE.md
3. Refer to the Examples/ folder for patterns

---

**Last Updated:** May 5, 2026  
**Author:** Kato  
**Status:** Starter Scaffold — Ready for Development
