--[[
    HazardSystem.lua
    Manages level hazards: spike traps, moving platforms, fire, electricity, timed obstacles
    
    Dependencies:
    - Hazard parts tagged with appropriate attributes or names
    - Debounce system to prevent multiple hits
    - Signal system for death/damage events
    
    TODO: Integrate with LevelManager for hazard state persistence
    TODO: Add hazard visual effects (particles, lighting)
    TODO: Implement damage types and knockback physics
    TODO: Add environmental hazard combinations (fire + electricity = stronger effect)
]]

local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local HazardSystem = {}
HazardSystem.__index = HazardSystem

-- Hazard types
local HAZARD_TYPES = {
    SPIKES = "spikes",
    FIRE = "fire",
    ELECTRICITY = "electricity",
    MOVING_PLATFORM = "moving_platform",
    TIMED_OBSTACLE = "timed_obstacle",
    BOTTOMLESS_PIT = "bottomless_pit",
}

-- Configuration
local CONFIG = {
    DAMAGE_SPIKE = 25,
    DAMAGE_FIRE = 10,
    DAMAGE_ELECTRICITY = 30,
    KNOCKBACK_SPIKE = 50,
    KNOCKBACK_FIRE = 30,
    KNOCKBACK_ELECTRICITY = 80,
    FIRE_BURN_TIME = 3,
    ELECTRICITY_STUN_TIME = 1.5,
    DEBOUNCE_TIME = 0.5,
}

function HazardSystem.new(hazardFolder)
    local self = setmetatable({}, HazardSystem)
    
    self.hazardFolder = hazardFolder
    self.hazards = {}
    self.activeDebounces = {} -- Track debounces per player
    
    self:InitializeHazards()
    
    return self
end

function HazardSystem:InitializeHazards()
    --[[
    Scan folder for hazard parts and set up collision detection
    TODO: Support multiple hazard types in one folder
    TODO: Auto-detect hazard type from part name or attribute
    ]]
    
    if not self.hazardFolder then return end
    
    for _, child in ipairs(self.hazardFolder:GetDescendants()) do
        if child:IsA("BasePart") then
            local hazardType = self:DetectHazardType(child)
            
            if hazardType then
                self:RegisterHazard(child, hazardType)
            end
        end
    end
end

function HazardSystem:DetectHazardType(part)
    --[[
    Determine hazard type from part name or attributes
    Example names: "SpikeBlock", "FireZone", "ElectricWall", etc.
    TODO: Support attribute-based detection
    ]]
    
    local name = part.Name:lower()
    
    if name:match("spike") then
        return HAZARD_TYPES.SPIKES
    elseif name:match("fire") then
        return HAZARD_TYPES.FIRE
    elseif name:match("electric") or name:match("electricity") then
        return HAZARD_TYPES.ELECTRICITY
    elseif name:match("platform") or part:FindFirstChildOfClass("BodyVelocity") then
        return HAZARD_TYPES.MOVING_PLATFORM
    elseif name:match("timed") or part:FindFirstChildOfClass("Timer") then
        return HAZARD_TYPES.TIMED_OBSTACLE
    elseif name:match("pit") or name:match("void") then
        return HAZARD_TYPES.BOTTOMLESS_PIT
    end
    
    return nil
end

function HazardSystem:RegisterHazard(part, hazardType)
    --[[
    Set up collision detection for a hazard
    TODO: Use Region3 for large hazard zones
    TODO: Optimize with spatial partitioning
    ]]
    
    local hazard = {
        part = part,
        type = hazardType,
        active = true,
        handlers = {},
    }
    
    -- Setup touch detection
    part.Touched:Connect(function(hit)
        self:OnHazardTouched(hazard, hit)
    end)
    
    -- Setup hazard-specific behavior
    if hazardType == HAZARD_TYPES.MOVING_PLATFORM then
        self:InitMovingPlatform(hazard)
    elseif hazardType == HAZARD_TYPES.TIMED_OBSTACLE then
        self:InitTimedObstacle(hazard)
    elseif hazardType == HAZARD_TYPES.FIRE then
        self:InitFireHazard(hazard)
    elseif hazardType == HAZARD_TYPES.ELECTRICITY then
        self:InitElectricityHazard(hazard)
    end
    
    table.insert(self.hazards, hazard)
    
    return hazard
end

function HazardSystem:OnHazardTouched(hazard, hit)
    --[[
    Handle player touching hazard
    TODO: Check if hit is player (not other debris)
    TODO: Verify debounce per player
    ]]
    
    local character = hit.Parent
    if not character:FindFirstChild("Humanoid") then return end
    
    local player = game:GetService("Players"):GetPlayerFromCharacter(character)
    if not player then return end
    
    -- Check debounce
    if self:IsDebounced(player, hazard) then return end
    self:SetDebounce(player, hazard)
    
    -- Handle hazard type
    if hazard.type == HAZARD_TYPES.SPIKES then
        self:DamagePlayer(player, CONFIG.DAMAGE_SPIKE, CONFIG.KNOCKBACK_SPIKE, hit)
    elseif hazard.type == HAZARD_TYPES.FIRE then
        self:BurnPlayer(player, hit)
    elseif hazard.type == HAZARD_TYPES.ELECTRICITY then
        self:StunPlayer(player, hit)
    elseif hazard.type == HAZARD_TYPES.MOVING_PLATFORM then
        self:OnMovingPlatformTouched(hazard, hit, player)
    elseif hazard.type == HAZARD_TYPES.BOTTOMLESS_PIT then
        self:KillPlayer(player)
    end
end

function HazardSystem:DamagePlayer(player, damage, knockback, hitPart)
    --[[
    Deal damage and knockback to player
    TODO: Integrate with health system
    TODO: Add damage animation
    ]]
    
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    
    if humanoid and rootPart then
        humanoid:TakeDamage(damage)
        
        -- Apply knockback
        local knockbackDirection = (rootPart.Position - hitPart.Position).Unit
        rootPart.AssemblyLinearVelocity = knockbackDirection * knockback + Vector3.new(0, 30, 0)
        
        -- TODO: Play damage animation/sound
    end
end

function HazardSystem:BurnPlayer(player, hitPart)
    --[[
    Burn damage over time
    TODO: Add visual burning effect
    TODO: Allow extinguishing (water hazard)
    ]]
    
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Apply initial burn damage
    humanoid:TakeDamage(CONFIG.DAMAGE_FIRE)
    
    -- Damage over time for CONFIG.FIRE_BURN_TIME seconds
    local burnConnection
    local burnElapsed = 0
    
    burnConnection = RunService.Heartbeat:Connect(function(deltaTime)
        if not player.Character then
            burnConnection:Disconnect()
            return
        end
        
        burnElapsed = burnElapsed + deltaTime
        
        if burnElapsed >= 1 then
            humanoid:TakeDamage(CONFIG.DAMAGE_FIRE)
            burnElapsed = 0
        end
        
        if burnElapsed >= CONFIG.FIRE_BURN_TIME then
            burnConnection:Disconnect()
        end
    end)
    
    -- TODO: Add burning particle effect
end

function HazardSystem:StunPlayer(player, hitPart)
    --[[
    Stun player briefly, disable input
    TODO: Integrate with PlayerMovement input system
    TODO: Add visual stun effect (stars, dizziness)
    ]]
    
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    
    if humanoid and rootPart then
        humanoid:TakeDamage(CONFIG.DAMAGE_ELECTRICITY)
        
        -- Strong knockback
        rootPart.AssemblyLinearVelocity = Vector3.new(0, 20, 0)
        
        -- TODO: Lock player input for CONFIG.ELECTRICITY_STUN_TIME
        -- Notify PlayerMovement to disable input
    end
end

function HazardSystem:InitMovingPlatform(hazard)
    --[[
    Set up moving platform behavior
    Uses BodyVelocity or PrismaticConstraint for movement
    TODO: Support waypoint-based pathing
    TODO: Add falling off platform physics
    ]]
    
    local platform = hazard.part
    
    -- Check if platform already has velocity object
    if platform:FindFirstChildOfClass("BodyVelocity") then
        return
    end
    
    -- Create movement behavior (stub)
    local speed = 10
    local direction = Vector3.new(1, 0, 0)
    
    -- TODO: Implement actual platform movement
    -- Options: BodyVelocity, Velocity property, AssemblyLinearVelocity, or constraints
end

function HazardSystem:OnMovingPlatformTouched(hazard, hit, player)
    --[[
    Handle player landing on moving platform
    TODO: Make player a child of platform for smooth movement
    TODO: Detect when player leaves platform
    ]]
    
    -- Platform behavior is automatic; just track that player is on it
    -- print("Player on moving platform")
end

function HazardSystem:InitTimedObstacle(hazard)
    --[[
    Set up timed obstacle (appears/disappears)
    TODO: Read timing from attributes or part properties
    TODO: Create visual indicator for timing
    ]]
    
    local part = hazard.part
    local showDuration = 2
    local hideDuration = 2
    
    -- TODO: Implement timed visibility toggle
    local function ToggleVisibility()
        part.CanCollide = not part.CanCollide
        part.Transparency = part.CanCollide and 0 or 0.5
    end
end

function HazardSystem:InitFireHazard(hazard)
    --[[
    Set up fire hazard visual effects
    TODO: Add particle emitters
    TODO: Add ambient sound loop
    ]]
    
    -- TODO: Create fire particle effect child
end

function HazardSystem:InitElectricityHazard(hazard)
    --[[
    Set up electricity hazard visual effects
    TODO: Add lightning particle effect
    TODO: Add sound effect loop
    TODO: Add screen distortion effect
    ]]
    
    -- TODO: Create electricity visual effect
end

function HazardSystem:KillPlayer(player)
    --[[
    Kill player instantly (bottomless pit)
    TODO: Trigger respawn system
    TODO: Add death animation
    ]]
    
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Health = 0
    end
end

function HazardSystem:IsDebounced(player, hazard)
    if not self.activeDebounces[player] then
        self.activeDebounces[player] = {}
    end
    
    return self.activeDebounces[player][hazard] ~= nil
end

function HazardSystem:SetDebounce(player, hazard)
    if not self.activeDebounces[player] then
        self.activeDebounces[player] = {}
    end
    
    self.activeDebounces[player][hazard] = true
    
    game:GetService("Debris"):AddItem(
        setmetatable({}, {
            __index = function()
                self.activeDebounces[player][hazard] = nil
            end
        }),
        CONFIG.DEBOUNCE_TIME
    )
end

function HazardSystem:DisableHazard(hazard)
    hazard.active = false
    hazard.part.CanCollide = false
    -- TODO: Fade out or remove visual
end

function HazardSystem:EnableHazard(hazard)
    hazard.active = true
    hazard.part.CanCollide = true
    -- TODO: Fade in or restore visual
end

return HazardSystem
