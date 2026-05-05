# Scientist Run - Integration Guide

Step-by-step guide for integrating the code scaffold into your Roblox game.

## Prerequisites

- Roblox Studio installed
- Basic knowledge of Lua and Roblox scripting
- A blank or existing Roblox game
- Humanoid character model in ReplicatedStorage

## Step 1: Prepare Workspace Structure

### Create Folders

In **Workspace**, create:

```
Workspace/
├── Levels/
│   └── Level1/
│       ├── Spawn1
│       ├── Checkpoint1
│       ├── Hazards/
│       └── Enemies/
├── Boss/
└── Arena/
```

In **ReplicatedStorage**, create:

```
ReplicatedStorage/
├── Events/
└── Models/
    └── CharacterTemplate
```

## Step 2: Create Remote Events

In `ReplicatedStorage/Events`, create these **RemoteEvent** instances:

```
SyncPosition
SyncAnimation
LevelLoaded
CheckpointReached
LevelComplete
BossAttack
BossPhaseChange
```

These handle all client-server communication.

**Example setup script:**

```lua
local Events = Instance.new("Folder")
Events.Name = "Events"
Events.Parent = game:GetService("ReplicatedStorage")

local function CreateEvent(name)
    local event = Instance.new("RemoteEvent")
    event.Name = name
    event.Parent = Events
end

CreateEvent("SyncPosition")
CreateEvent("SyncAnimation")
CreateEvent("LevelLoaded")
CreateEvent("CheckpointReached")
CreateEvent("LevelComplete")
CreateEvent("BossAttack")
CreateEvent("BossPhaseChange")
```

## Step 3: Place Scripts

### Server Scripts

Copy these into **ServerScriptService**:

1. **PlayerMovement.lua**
2. **GuardAI.lua**
3. **MultiplayerSync.lua**
4. **HazardSystem.lua**
5. **LevelManager.lua**
6. **BossFightController.lua**

### Main Controller (New Script)

Create **MainGameController.lua** in ServerScriptService:

```lua
local Players = game:GetService("Players")
local LevelManager = require(game.ServerScriptService.LevelManager)
local PlayerMovement = require(game.ServerScriptService.PlayerMovement)
local MultiplayerSync = require(game.ServerScriptService.MultiplayerSync)
local HazardSystem = require(game.ServerScriptService.HazardSystem)
local BossFightController = require(game.ServerScriptService.BossFightController)

-- Initialize level manager
local levelManager = LevelManager.new()

-- Load first level
levelManager:LoadLevel(1)

-- Setup new players
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        -- Initialize movement system
        local movement = PlayerMovement.new(player, character)
        
        -- Initialize multiplayer sync
        local sync = MultiplayerSync.new(player, character)
        
        -- Spawn at level start
        local levelData = levelManager:GetCurrentLevelData()
        if levelData and levelData.spawnPoint then
            character:MoveTo(levelData.spawnPoint)
        end
        
        -- Track player progress
        levelManager:ResetLevelProgress(player)
    end)
end)

-- Setup level hazards
local function SetupLevelHazards(levelData)
    local hazardFolder = levelData.folder:FindFirstChild("Hazards")
    if hazardFolder then
        local hazardSystem = HazardSystem.new(hazardFolder)
    end
end

-- Setup guards for level
local function SetupLevelGuards(levelData)
    local enemiesFolder = levelData.folder:FindFirstChild("Enemies")
    if enemiesFolder then
        for _, guard in ipairs(enemiesFolder:GetChildren()) do
            if guard:IsA("Model") and guard:FindFirstChild("Humanoid") then
                local guardAI = require(game.ServerScriptService.GuardAI)
                local ai = guardAI.new(guard, levelData.checkpoints)
            end
        end
    end
end

-- Setup boss fight
local function SetupBossFight()
    local bossModel = workspace.Boss:FindFirstChild("TimDrive")
    local arena = workspace:FindFirstChild("Arena") or workspace:FindFirstChild("BossArena")
    
    if bossModel and arena then
        local boss = BossFightController.new(bossModel, arena)
        return boss
    end
end

print("[Game] Scientist Run initialized")
```

## Step 4: Create Test Level

### Build Level1

1. **Create Spawn Point:**
   - Part named `Spawn1`
   - Position above ground
   - CFrame or Position will be used to place players

2. **Create Checkpoints:**
   - 2-3 Parts named `Checkpoint1`, `Checkpoint2`, etc.
   - Space them 50 studs apart vertically/horizontally
   - Transparent with CanCollide = false

3. **Add Hazards:**
   - Create folder `Hazards/` inside Level1
   - Add spike blocks (name them `SpikeBlock1`, `SpikeBlock2`)
   - Add fire zones (name: `FireZone1`)
   - Add platforms (name: `MovingPlatform1`)

4. **Add Guards:**
   - Create folder `Enemies/` inside Level1
   - Insert humanoid character models named `Guard1`, `Guard2`
   - Position them at patrol points

5. **Create Boundaries:**
   - Add invisible walls/floor to keep players in level
   - Use invisible parts with CanCollide = true

### Example Level Layout (in Studio)

```
[Spawn]
    |
    v (jump here)
[Hazard: Spike]
    |
    v
[Checkpoint1]
    |
    v (wall jump)
[Wall with moving platform]
    |
    v
[Checkpoint2]
    |
    v
[Final platform -> Boss Gate]
```

## Step 5: Hook Up Checkpoint Detection

Create script in **ServerScriptService/CheckpointDetector.lua**:

```lua
local LevelManager = require(game.ServerScriptService.LevelManager)

game:GetService("RunService").Heartbeat:Connect(function()
    local levelData = LevelManager:GetCurrentLevelData()
    
    if not levelData then return end
    
    for _, checkpoint in ipairs(levelData.checkpoints) do
        local part = checkpoint.part
        
        -- One-time setup for this checkpoint
        if not checkpoint.touchConnection then
            checkpoint.touchConnection = part.Touched:Connect(function(hit)
                local character = hit.Parent
                if character:FindFirstChild("Humanoid") then
                    local player = game:GetService("Players"):GetPlayerFromCharacter(character)
                    if player then
                        LevelManager:OnCheckpointReached(player, checkpoint.index)
                    end
                end
            end)
        end
    end
end)
```

## Step 6: Connect Level Complete

Create script in **ServerScriptService/LevelCompleteDetector.lua**:

```lua
local LevelManager = require(game.ServerScriptService.LevelManager)

-- Create invisible part at end of level as goal
local levelData = LevelManager:GetCurrentLevelData()
local goalPart = workspace:FindFirstChild("LevelGoal")

if goalPart then
    goalPart.Touched:Connect(function(hit)
        local character = hit.Parent
        if character:FindFirstChild("Humanoid") then
            local player = game:GetService("Players"):GetPlayerFromCharacter(character)
            if player then
                LevelManager:OnLevelComplete(player)
            end
        end
    end)
end
```

## Step 7: Setup Boss Arena

### Build BossArena

1. **Create Boss Model:**
   - Assemble/import TimDrive character model
   - Add Humanoid to root part
   - Place in `Workspace/Boss/TimDrive`

2. **Create Arena:**
   - Large part or folder defining arena bounds
   - Place in `Workspace/Arena`
   - Name it `Arena` or `BossArena`

3. **Create Arena Boundaries:**
   - Invisible walls around arena perimeter
   - Keeps boss and players contained

### Wire Up Boss

In **MainGameController.lua**, add:

```lua
-- Setup boss after loading boss level
local function LoadBossLevel()
    local bossModel = workspace.Boss:FindFirstChild("TimDrive")
    local arena = workspace.Arena
    
    if bossModel and arena then
        local boss = BossFightController.new(bossModel, arena)
        
        -- When boss is defeated, trigger level complete
        bossModel.Humanoid.Died:Connect(function()
            -- Award victory to all players
            for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
                LevelManager:OnLevelComplete(player)
            end
        end)
    end
end
```

## Step 8: Test in Studio

### Playtest Checklist

1. **Player Movement:**
   - Run game, press W/A/S/D to move
   - Press Space to jump
   - Press Shift to sprint
   - Press C to slide
   - Test wall jump near vertical surfaces

2. **Checkpoints:**
   - Touch checkpoint, reload game
   - Should respawn at checkpoint (after DataStore integration)
   - Verify checkpoint UI feedback

3. **Hazards:**
   - Walk into spike trap → take damage
   - Walk into fire → take damage over time
   - Jump on moving platform → should move with it

4. **Guards:**
   - Guard patrols between waypoints
   - Walk near guard → guard chases
   - Guard deals damage on touch

5. **Multiplayer:**
   - Open 2 instances of Studio
   - Run both clients
   - See other player move in real-time
   - Position should interpolate smoothly

6. **Boss Fight:**
   - Reach boss arena
   - Boss chases and attacks
   - Boss changes patterns at phase transitions
   - Defeat boss → level complete

## Step 9: Integrate Sound & Visual Effects

### Add Sound Manager

Create **SoundManager.lua** in ServerScriptService:

```lua
local SoundManager = {}

local function PlaySound(soundName, position)
    -- Create Sound instance
    local sound = Instance.new("Sound")
    sound.Name = soundName
    sound.Parent = workspace
    sound.PlayOnRemove = true
    
    -- Play from position (3D audio)
    local part = Instance.new("Part")
    part.Name = "SoundEmitter"
    part.CanCollide = false
    part.Transparency = 1
    part.Position = position
    part.Parent = workspace
    sound.Parent = part
    
    game:GetService("Debris"):AddItem(part, 10)
end

return SoundManager
```

Call from hazard systems:

```lua
-- In HazardSystem:OnHazardTouched
local SoundManager = require(game.ServerScriptService.SoundManager)
SoundManager:PlaySound("DamageTaken", character.HumanoidRootPart.Position)
```

### Add Particle Effects

In **HazardSystem.lua**, update fire hazard:

```lua
function HazardSystem:InitFireHazard(hazard)
    local part = hazard.part
    
    -- Create particle emitter
    local particles = Instance.new("ParticleEmitter")
    particles.Name = "FireParticles"
    particles.Parent = part
    particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particles.Rate = 20
    particles.Speed = NumberRange.new(5)
end
```

## Step 10: UI Integration

### Create HUD Script (LocalScript in StarterGui)

```lua
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- Create UI folder
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HUD"
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Health bar
local healthLabel = Instance.new("TextLabel")
healthLabel.Name = "HealthLabel"
healthLabel.Parent = screenGui
healthLabel.Text = "HP: 100/100"
healthLabel.Position = UDim2.new(0, 10, 0, 10)
healthLabel.Size = UDim2.new(0, 150, 0, 30)

-- Update on health change
local humanoid = character:WaitForChild("Humanoid")
humanoid:GetPropertyChangedSignal("Health"):Connect(function()
    healthLabel.Text = "HP: " .. math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)
end)

-- Checkpoint label
local checkpointLabel = Instance.new("TextLabel")
checkpointLabel.Name = "CheckpointLabel"
checkpointLabel.Parent = screenGui
checkpointLabel.Text = "Checkpoint: 0"
checkpointLabel.Position = UDim2.new(0, 10, 0, 50)
checkpointLabel.Size = UDim2.new(0, 150, 0, 30)

game:GetService("ReplicatedStorage").Events.CheckpointReached.OnClientEvent:Connect(function(player, checkpointIndex, score)
    checkpointLabel.Text = "Checkpoint: " .. checkpointIndex .. " | Score: " .. score
end)
```

## Troubleshooting

### Players Can't Move
- Check PlayerMovement module is in ServerScriptService
- Verify UserInputService is working (Studio vs published game)
- Check Humanoid exists on character

### Guards Not Chasing
- Ensure GuardAI models have Humanoid and HumanoidRootPart
- Check vision cone angle and detection range in CONFIG
- Verify raycasting isn't being blocked by terrain

### Multiplayer Not Syncing
- Verify RemoteEvents exist in ReplicatedStorage/Events
- Check that client scripts in StarterPlayer/StarterPlayerScripts include MultiplayerSync
- Monitor latency — high ping will cause jitter (interpolation helps)

### Hazards Not Dealing Damage
- Verify hazard parts are in Hazards/ folder
- Check hazard names match detection patterns (SpikeBlock, FireZone, etc.)
- Ensure Humanoid.Health > 0 before damage

### Boss Not Moving
- Ensure TimDrive model has Humanoid with max health > 0
- Check Arena part exists and is sized appropriately
- Verify BossFightController is initialized in MainGameController

## Next Steps

1. **Playtesting:** Get feedback on difficulty and pacing
2. **Animations:** Create/import animations for movement states
3. **More Levels:** Duplicate Level1, modify layout, increase difficulty
4. **Dialogue/Narrative:** Add NPC interactions, story progression
5. **Leaderboard:** Integrate DataStore for persistent scores
6. **Cosmetics:** Add skins, emotes, victory animations

---

**Happy developing!** Reference the TODO comments in each script for specific implementation areas.
