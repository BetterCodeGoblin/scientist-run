--[[
    LevelManager.lua
    Manages level progression: stage loading, checkpoints, progression tracking, scoring
    
    Dependencies:
    - Folder structure: Workspace.Levels.Level1, Level2, etc.
    - Checkpoint parts tagged/named appropriately
    - Remote events for client synchronization
    
    TODO: Implement save/load checkpoint data to DataStore
    TODO: Add leaderboard integration (highest score, fastest time)
    TODO: Support multiplayer progression (all players must reach checkpoint)
    TODO: Add level editor friendly attributes system
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local LevelManager = {}
LevelManager.__index = LevelManager

-- Progression states
local PROGRESSION_STATES = {
    INTRO = "intro",
    PLAYING = "playing",
    CHECKPOINT_REACHED = "checkpoint_reached",
    LEVEL_COMPLETE = "level_complete",
    GAME_OVER = "game_over",
}

-- Configuration
local CONFIG = {
    LEVEL_PREFIX = "Level",
    CHECKPOINT_PREFIX = "Checkpoint",
    SPAWN_PREFIX = "Spawn",
    START_LEVEL = 1,
    MAX_LIVES = 3,
    POINTS_CHECKPOINT = 500,
    POINTS_SPEEDRUN = 10, -- Points per second under time
}

function LevelManager.new()
    local self = setmetatable({}, LevelManager)
    
    self.currentLevelNumber = CONFIG.START_LEVEL
    self.currentLevel = nil
    self.state = PROGRESSION_STATES.INTRO
    self.playerProgress = {} -- Track per-player progress
    self.levelData = {} -- Level metadata
    self.leaderboardData = {}
    
    -- Remote events for sync
    self.levelLoadEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("LevelLoaded")
    self.checkpointReachedEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("CheckpointReached")
    self.levelCompleteEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("LevelComplete")
    
    self:InitializeLevels()
    
    return self
end

function LevelManager:InitializeLevels()
    --[[
    Scan workspace for level folders
    TODO: Support dynamic level loading from models
    TODO: Load level config from attributes
    ]]
    
    local levelsFolder = workspace:FindFirstChild("Levels")
    if not levelsFolder then
        warn("No Levels folder found in workspace")
        return
    end
    
    local levelNumber = 1
    for _, levelFolder in ipairs(levelsFolder:GetChildren()) do
        if levelFolder:IsA("Folder") then
            self:RegisterLevel(levelNumber, levelFolder)
            levelNumber = levelNumber + 1
        end
    end
    
    -- print("[LevelManager] Initialized " .. (levelNumber - 1) .. " levels")
end

function LevelManager:RegisterLevel(levelNumber, levelFolder)
    --[[
    Register a level and extract checkpoints/spawns
    TODO: Add level metadata: difficulty, timelimit, target score
    ]]
    
    local levelData = {
        number = levelNumber,
        folder = levelFolder,
        checkpoints = {},
        spawnPoint = nil,
        difficulty = "normal", -- TODO: Read from attribute
        timeLimit = nil,
        targetScore = 1000,
    }
    
    -- Find spawn point
    local spawn = levelFolder:FindFirstChild(CONFIG.SPAWN_PREFIX .. "1") or levelFolder:FindFirstChild("Spawn")
    if spawn then
        levelData.spawnPoint = spawn.Position
    end
    
    -- Find checkpoints
    local checkpointIndex = 1
    local checkpoint = levelFolder:FindFirstChild(CONFIG.CHECKPOINT_PREFIX .. checkpointIndex)
    while checkpoint do
        table.insert(levelData.checkpoints, {
            index = checkpointIndex,
            part = checkpoint,
            position = checkpoint.Position,
            active = false,
        })
        
        checkpointIndex = checkpointIndex + 1
        checkpoint = levelFolder:FindFirstChild(CONFIG.CHECKPOINT_PREFIX .. checkpointIndex)
    end
    
    self.levelData[levelNumber] = levelData
end

function LevelManager:LoadLevel(levelNumber)
    --[[
    Load level into workspace, position players at spawn
    TODO: Hide previous level
    TODO: Trigger intro sequence
    TODO: Initialize hazards and enemies
    ]]
    
    if not self.levelData[levelNumber] then
        warn("Level " .. levelNumber .. " not found")
        return
    end
    
    self.currentLevelNumber = levelNumber
    self.currentLevel = self.levelData[levelNumber]
    self.state = PROGRESSION_STATES.INTRO
    
    -- Make level visible/active
    if self.currentLevel.folder.Parent == ReplicatedStorage then
        -- Clone from template storage
        self.currentLevel.folder.Parent = workspace
    else
        self.currentLevel.folder.Parent = workspace
    end
    
    -- Activate first checkpoint
    if #self.currentLevel.checkpoints > 0 then
        self.currentLevel.checkpoints[1].active = true
    end
    
    self.state = PROGRESSION_STATES.PLAYING
    
    -- Notify clients
    self.levelLoadEvent:FireAllClients(levelNumber, self.currentLevel.spawnPoint)
end

function LevelManager:SpawnPlayerAtCheckpoint(player, checkpointIndex)
    --[[
    Respawn player at specified checkpoint
    TODO: Restore player state (health, powerups)
    TODO: Play respawn animation
    ]]
    
    if not player.Character then return end
    
    local checkpoint = self.currentLevel.checkpoints[checkpointIndex]
    if not checkpoint then return end
    
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if rootPart then
        rootPart.CFrame = CFrame.new(checkpoint.position + Vector3.new(0, 3, 0))
    end
    
    -- Reset player velocity
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Health = humanoid.MaxHealth
    end
end

function LevelManager:OnCheckpointReached(player, checkpointIndex)
    --[[
    Player reached a checkpoint
    TODO: Award points
    TODO: Trigger checkpoint animation/effect
    TODO: Update save progress
    ]]
    
    if not self.playerProgress[player] then
        self.playerProgress[player] = {
            level = self.currentLevelNumber,
            lastCheckpoint = 0,
            score = 0,
            lives = CONFIG.MAX_LIVES,
            startTime = tick(),
        }
    end
    
    local progress = self.playerProgress[player]
    
    -- Only count if advancing forward
    if checkpointIndex > progress.lastCheckpoint then
        progress.lastCheckpoint = checkpointIndex
        progress.score = progress.score + CONFIG.POINTS_CHECKPOINT
        
        self.state = PROGRESSION_STATES.CHECKPOINT_REACHED
        
        -- Notify clients
        self.checkpointReachedEvent:FireAllClients(player, checkpointIndex, progress.score)
        
        -- TODO: Save checkpoint to DataStore
    end
end

function LevelManager:OnPlayerDied(player)
    --[[
    Handle player death
    TODO: Decrease lives
    TODO: Respawn at last checkpoint or game over
    ]]
    
    if not self.playerProgress[player] then
        return
    end
    
    local progress = self.playerProgress[player]
    progress.lives = progress.lives - 1
    
    if progress.lives <= 0 then
        self.state = PROGRESSION_STATES.GAME_OVER
        self:EndLevel(player, false)
    else
        -- Respawn at last checkpoint
        local checkpointIndex = math.max(1, progress.lastCheckpoint)
        self:SpawnPlayerAtCheckpoint(player, checkpointIndex)
    end
end

function LevelManager:OnLevelComplete(player)
    --[[
    Player reached end of level
    TODO: Calculate final score (time bonus, lives bonus)
    TODO: Unlock next level
    TODO: Show level complete screen
    ]]
    
    if not self.playerProgress[player] then
        return
    end
    
    local progress = self.playerProgress[player]
    local elapsedTime = tick() - progress.startTime
    
    -- Time bonus (10 points per second saved under 5 minute target)
    local timeBonus = math.max(0, 300 - elapsedTime) * CONFIG.POINTS_SPEEDRUN
    progress.score = progress.score + timeBonus
    
    -- Lives bonus (100 points per life remaining)
    local livesBonus = progress.lives * 100
    progress.score = progress.score + livesBonus
    
    self.state = PROGRESSION_STATES.LEVEL_COMPLETE
    
    -- Notify clients
    self.levelCompleteEvent:FireAllClients(
        player,
        self.currentLevelNumber,
        progress.score,
        elapsedTime,
        progress.lives
    )
    
    -- TODO: Save score to leaderboard
    -- TODO: Unlock next level
end

function LevelManager:EndLevel(player, success)
    --[[
    Cleanup and transition
    TODO: Save progress to DataStore
    TODO: Show summary screen
    TODO: Load next level or return to menu
    ]]
    
    -- print("[LevelManager] Level ended - Success: " .. tostring(success))
    
    if success then
        self:OnLevelComplete(player)
        
        -- Auto-load next level
        if self.levelData[self.currentLevelNumber + 1] then
            -- TODO: Add transition delay
            self:LoadLevel(self.currentLevelNumber + 1)
        end
    else
        -- Game over
        self.state = PROGRESSION_STATES.GAME_OVER
    end
end

function LevelManager:GetPlayerProgress(player)
    return self.playerProgress[player]
end

function LevelManager:GetCurrentLevelData()
    return self.currentLevel
end

function LevelManager:ResetLevelProgress(player)
    --[[
    Reset player progress for current level
    TODO: Respawn at level start
    ]]
    
    if not self.playerProgress[player] then
        self.playerProgress[player] = {
            level = self.currentLevelNumber,
            lastCheckpoint = 0,
            score = 0,
            lives = CONFIG.MAX_LIVES,
            startTime = tick(),
        }
    else
        local progress = self.playerProgress[player]
        progress.lastCheckpoint = 0
        progress.lives = CONFIG.MAX_LIVES
        progress.startTime = tick()
    end
    
    self:SpawnPlayerAtCheckpoint(player, 1)
end

function LevelManager:SaveProgressToDataStore(player)
    --[[
    Save player progress persistently
    TODO: Implement DataStore calls
    TODO: Handle DataStore errors gracefully
    ]]
    
    local progress = self.playerProgress[player]
    if not progress then return end
    
    -- TODO: Save to DataStore
    -- local playerDS = DataStoreService:GetDataStore("PlayerProgress")
    -- playerDS:SetAsync(player.UserId, progress)
end

function LevelManager:LoadProgressFromDataStore(player)
    --[[
    Load saved progress from DataStore
    TODO: Handle missing/corrupted data
    ]]
    
    -- TODO: Load from DataStore
    -- local playerDS = DataStoreService:GetDataStore("PlayerProgress")
    -- local data = playerDS:GetAsync(player.UserId)
    -- self.playerProgress[player] = data or {...}
end

function LevelManager:GetLeaderboard()
    --[[
    Get top scores for current level
    TODO: Sort and return top 10
    ]]
    
    return self.leaderboardData[self.currentLevelNumber] or {}
end

return LevelManager
