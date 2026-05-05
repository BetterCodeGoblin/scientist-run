--[[
    BossFightController.lua
    Tim Drive boss fight orchestration: 3-phase fight with attack patterns and mechanics
    
    Dependencies:
    - Boss character model with Humanoid and animations
    - Arena boundaries (part or folder)
    - Remote events for client visual sync
    - Health bar UI on clients
    
    TODO: Implement attack pattern randomization within phases
    TODO: Add phase transition animations and dialogue
    TODO: Integrate with audio system for boss music/sounds
    TODO: Add player feedback (screen shake, particle effects)
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BossFightController = {}
BossFightController.__index = BossFightController

-- Phase definitions
local PHASES = {
    INTRO = "intro",
    PHASE_1 = "phase_1",
    PHASE_2 = "phase_2",
    PHASE_3 = "phase_3",
    DEFEATED = "defeated",
}

-- Attack types
local ATTACK_TYPES = {
    CHARGE = "charge",
    LASER = "laser",
    SHOCKWAVE = "shockwave",
    SLAM = "slam",
    SUMMON_MINIONS = "summon_minions",
    SPIN_ATTACK = "spin_attack",
    EXPLODE = "explode",
}

-- Configuration per phase
local PHASE_CONFIG = {
    [PHASES.PHASE_1] = {
        healthThreshold = 100,
        speed = 15,
        attackInterval = 2,
        attacks = { ATTACK_TYPES.CHARGE, ATTACK_TYPES.LASER, ATTACK_TYPES.SHOCKWAVE },
        difficulty = 1,
    },
    [PHASES.PHASE_2] = {
        healthThreshold = 66,
        speed = 20,
        attackInterval = 1.5,
        attacks = { ATTACK_TYPES.CHARGE, ATTACK_TYPES.LASER, ATTACK_TYPES.SLAM, ATTACK_TYPES.SPIN_ATTACK },
        difficulty = 1.5,
    },
    [PHASES.PHASE_3] = {
        healthThreshold = 33,
        speed = 25,
        attackInterval = 1,
        attacks = { ATTACK_TYPES.SHOCKWAVE, ATTACK_TYPES.SLAM, ATTACK_TYPES.SPIN_ATTACK, ATTACK_TYPES.EXPLODE, ATTACK_TYPES.SUMMON_MINIONS },
        difficulty = 2,
    },
}

local GLOBAL_CONFIG = {
    BOSS_MAX_HEALTH = 300,
    DAMAGE_LASER = 20,
    DAMAGE_SLAM = 30,
    DAMAGE_SHOCKWAVE = 15,
    DAMAGE_EXPLODE = 40,
    KNOCKBACK_BASE = 50,
    ATTACK_RANGE = 60,
    ARENA_RADIUS = 100,
    LASER_COOLDOWN = 0.3,
    PHASE_TRANSITION_TIME = 3,
}

function BossFightController.new(bossModel, arena)
    local self = setmetatable({}, BossFightController)
    
    self.boss = bossModel
    self.humanoid = bossModel:WaitForChild("Humanoid")
    self.rootPart = bossModel:WaitForChild("HumanoidRootPart")
    self.arena = arena
    
    self.maxHealth = GLOBAL_CONFIG.BOSS_MAX_HEALTH
    self.humanoid.MaxHealth = self.maxHealth
    self.humanoid.Health = self.maxHealth
    
    self.phase = PHASES.INTRO
    self.isDefeated = false
    self.lastAttackTime = 0
    self.lastPhaseTransitionTime = 0
    
    self.targetPlayer = nil
    self.activePlayers = {}
    
    -- Remote events for visual sync
    self.bossAttackEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("BossAttack")
    self.bossPhaseEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("BossPhaseChange")
    
    self:SetupBoss()
    
    return self
end

function BossFightController:SetupBoss()
    --[[
    Initialize boss behavior, movement, and attack loop
    ]]
    
    self.humanoid.Died:Connect(function()
        self:OnBossDefeated()
    end)
    
    RunService.Heartbeat:Connect(function(deltaTime)
        self:UpdateBoss(deltaTime)
    end)
end

function BossFightController:UpdateBoss(deltaTime)
    if self.isDefeated then return end
    
    -- Update phase based on health
    self:UpdatePhase()
    
    -- Choose target
    self:AcquireTarget()
    
    -- Movement and attacks
    if self.targetPlayer and self.targetPlayer.Character then
        self:UpdateMovement(deltaTime)
        self:UpdateAttacks(deltaTime)
    else
        -- No target, idle
        self.humanoid:MoveTo(self.rootPart.Position)
    end
end

function BossFightController:UpdatePhase()
    --[[
    Transition between phases based on health percentage
    TODO: Add phase transition dialogue/cutscene
    ]]
    
    local healthPercent = (self.humanoid.Health / self.maxHealth) * 100
    local newPhase = nil
    
    if healthPercent > 66 then
        newPhase = PHASES.PHASE_1
    elseif healthPercent > 33 then
        newPhase = PHASES.PHASE_2
    else
        newPhase = PHASES.PHASE_3
    end
    
    if newPhase and newPhase ~= self.phase then
        self:OnPhaseTransition(newPhase)
    end
end

function BossFightController:OnPhaseTransition(newPhase)
    --[[
    Handle phase transition: animation, dialogue, ability unlock
    TODO: Play transition animation
    TODO: Display phase dialogue/subtitle
    ]]
    
    local oldPhase = self.phase
    self.phase = newPhase
    self.lastPhaseTransitionTime = tick()
    self.lastAttackTime = tick()
    
    -- print("[Boss] Phase transition: " .. oldPhase .. " -> " .. newPhase)
    -- print("[Boss] Health: " .. self.humanoid.Health .. " / " .. self.maxHealth)
    
    -- Notify clients
    self.bossPhaseEvent:FireAllClients(newPhase, self.humanoid.Health)
    
    -- Spawn minions in phase 3
    if newPhase == PHASES.PHASE_3 then
        self:SpawnMinions()
    end
end

function BossFightController:AcquireTarget()
    --[[
    Select player closest to boss as target
    TODO: Add threat system (target who deals damage)
    TODO: Switch targets if current target too far away
    ]]
    
    local closestDistance = math.huge
    local closestPlayer = nil
    
    for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
        if player.Character then
            local targetPart = player.Character:FindFirstChild("HumanoidRootPart")
            if targetPart then
                local distance = (targetPart.Position - self.rootPart.Position).Magnitude
                
                if distance < closestDistance and distance < GLOBAL_CONFIG.ATTACK_RANGE * 2 then
                    closestDistance = distance
                    closestPlayer = player
                end
            end
        end
    end
    
    self.targetPlayer = closestPlayer
end

function BossFightController:UpdateMovement(deltaTime)
    --[[
    Move towards target while avoiding arena boundaries
    TODO: Implement strafe/circle movement
    TODO: Add ability to move to arena center for AoE attacks
    ]]
    
    local targetPos = self.targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not targetPos then return end
    
    local direction = (targetPos.Position - self.rootPart.Position).Unit
    local moveDistance = PHASE_CONFIG[self.phase].speed * deltaTime
    
    local newPos = self.rootPart.Position + direction * moveDistance
    
    -- Keep within arena
    local distanceFromCenter = (newPos - self.arena.Position).Magnitude
    if distanceFromCenter > GLOBAL_CONFIG.ARENA_RADIUS then
        newPos = self.arena.Position + (newPos - self.arena.Position).Unit * GLOBAL_CONFIG.ARENA_RADIUS
    end
    
    self.humanoid:MoveTo(newPos, false)
end

function BossFightController:UpdateAttacks(deltaTime)
    --[[
    Execute attacks based on phase and cooldown
    TODO: Add combo attacks
    TODO: Implement probability weights for attack selection
    ]]
    
    local timeSinceAttack = tick() - self.lastAttackTime
    local phaseConfig = PHASE_CONFIG[self.phase]
    
    if timeSinceAttack >= phaseConfig.attackInterval then
        self:ExecuteAttack()
        self.lastAttackTime = tick()
    end
end

function BossFightController:ExecuteAttack()
    --[[
    Choose and execute random attack from current phase
    ]]
    
    local phaseConfig = PHASE_CONFIG[self.phase]
    local attacks = phaseConfig.attacks
    local selectedAttack = attacks[math.random(#attacks)]
    
    if selectedAttack == ATTACK_TYPES.CHARGE then
        self:AttackCharge()
    elseif selectedAttack == ATTACK_TYPES.LASER then
        self:AttackLaser()
    elseif selectedAttack == ATTACK_TYPES.SHOCKWAVE then
        self:AttackShockwave()
    elseif selectedAttack == ATTACK_TYPES.SLAM then
        self:AttackSlam()
    elseif selectedAttack == ATTACK_TYPES.SPIN_ATTACK then
        self:AttackSpin()
    elseif selectedAttack == ATTACK_TYPES.EXPLODE then
        self:AttackExplode()
    elseif selectedAttack == ATTACK_TYPES.SUMMON_MINIONS then
        self:SpawnMinions()
    end
end

function BossFightController:AttackCharge()
    --[[
    Charge at target player in straight line
    TODO: Implement charging physics
    TODO: Add knockback to players hit
    ]]
    
    if not self.targetPlayer or not self.targetPlayer.Character then return end
    
    local targetPos = self.targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if targetPos then
        local direction = (targetPos.Position - self.rootPart.Position).Unit
        self.rootPart.AssemblyLinearVelocity = direction * 60
        
        -- TODO: Play charge animation
        -- TODO: Deal damage on impact
    end
end

function BossFightController:AttackLaser()
    --[[
    Fire laser projectile at target
    TODO: Spawn laser projectile
    TODO: Implement laser hit detection
    ]]
    
    if not self.targetPlayer or not self.targetPlayer.Character then return end
    
    -- print("[Boss] Firing laser!")
    
    -- TODO: Create laser projectile
    -- local laser = self:CreateLaserProjectile()
    -- laser.CFrame = self.rootPart.CFrame + self.rootPart.CFrame.LookVector * 10
    
    self.bossAttackEvent:FireAllClients(ATTACK_TYPES.LASER, self.rootPart.Position)
end

function BossFightController:AttackShockwave()
    --[[
    Create shockwave that damages all nearby players
    TODO: Implement AoE damage
    TODO: Add visual shockwave effect
    ]]
    
    -- print("[Boss] Shockwave!")
    
    local players = game:GetService("Players"):GetPlayers()
    for _, player in ipairs(players) do
        if player.Character then
            local targetPart = player.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = player.Character:FindFirstChild("Humanoid")
            
            if targetPart and humanoid then
                local distance = (targetPart.Position - self.rootPart.Position).Magnitude
                
                if distance < 50 then
                    humanoid:TakeDamage(GLOBAL_CONFIG.DAMAGE_SHOCKWAVE)
                    
                    -- Knockback away from boss
                    local knockbackDirection = (targetPart.Position - self.rootPart.Position).Unit
                    targetPart.AssemblyLinearVelocity = knockbackDirection * GLOBAL_CONFIG.KNOCKBACK_BASE
                end
            end
        end
    end
    
    self.bossAttackEvent:FireAllClients(ATTACK_TYPES.SHOCKWAVE, self.rootPart.Position)
end

function BossFightController:AttackSlam()
    --[[
    Boss slams ground, damages nearby players
    TODO: Implement ground slam particle effect
    TODO: Add damage falloff based on distance
    ]]
    
    -- print("[Boss] Slam attack!")
    
    self:DamagePlayersInRadius(40, GLOBAL_CONFIG.DAMAGE_SLAM)
    self.bossAttackEvent:FireAllClients(ATTACK_TYPES.SLAM, self.rootPart.Position)
end

function BossFightController:AttackSpin()
    --[[
    Boss spins in place hitting all nearby players
    TODO: Implement rotating collision detection
    ]]
    
    -- print("[Boss] Spin attack!")
    
    self:DamagePlayersInRadius(45, GLOBAL_CONFIG.DAMAGE_SHOCKWAVE)
    self.bossAttackEvent:FireAllClients(ATTACK_TYPES.SPIN_ATTACK, self.rootPart.Position)
end

function BossFightController:AttackExplode()
    --[[
    Boss explodes in large AoE (phase 3 only)
    TODO: Spawn explosion particle effect
    TODO: Implement stage 2 knockback
    ]]
    
    -- print("[Boss] EXPLODE!")
    
    self:DamagePlayersInRadius(70, GLOBAL_CONFIG.DAMAGE_EXPLODE)
    self.bossAttackEvent:FireAllClients(ATTACK_TYPES.EXPLODE, self.rootPart.Position)
end

function BossFightController:DamagePlayersInRadius(radius, damage)
    --[[
    Deal damage to all players within radius
    ]]
    
    local players = game:GetService("Players"):GetPlayers()
    for _, player in ipairs(players) do
        if player.Character then
            local targetPart = player.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = player.Character:FindFirstChild("Humanoid")
            
            if targetPart and humanoid then
                local distance = (targetPart.Position - self.rootPart.Position).Magnitude
                
                if distance < radius then
                    local damageMultiplier = 1 - (distance / radius) -- Closer = more damage
                    humanoid:TakeDamage(damage * damageMultiplier)
                    
                    local knockbackDirection = (targetPart.Position - self.rootPart.Position).Unit
                    targetPart.AssemblyLinearVelocity = knockbackDirection * GLOBAL_CONFIG.KNOCKBACK_BASE
                end
            end
        end
    end
end

function BossFightController:SpawnMinions()
    --[[
    Spawn enemy minions (phase 3)
    TODO: Implement minion AI (simple patrol/chase)
    TODO: Limit minion count
    ]]
    
    -- print("[Boss] Summoning minions!")
    
    -- TODO: Spawn minion clones around arena
    -- local minionCount = 3
    -- for i = 1, minionCount do
    --     local minion = self:CreateMinionClone()
    --     minion.Parent = workspace
    -- end
end

function BossFightController:OnBossDefeated()
    --[[
    Handle boss defeat
    TODO: Play death animation
    TODO: Trigger victory sequence
    TODO: Award rewards/progression
    ]]
    
    self.isDefeated = true
    
    -- print("[Boss] Tim Drive defeated!")
    
    -- Notify clients
    self.bossPhaseEvent:FireAllClients(PHASES.DEFEATED, 0)
    
    -- TODO: Trigger victory event
    -- TODO: Award completion bonus
    -- TODO: Load next level or show victory screen
end

function BossFightController:GetBossStats()
    --[[
    Return diagnostic info about boss
    Useful for debug UI
    ]]
    
    return {
        phase = self.phase,
        health = self.humanoid.Health,
        maxHealth = self.maxHealth,
        healthPercent = (self.humanoid.Health / self.maxHealth) * 100,
        targetPlayer = self.targetPlayer and self.targetPlayer.Name or "None",
    }
end

function BossFightController:ResetBoss()
    --[[
    Reset boss for retry
    ]]
    
    self.humanoid.Health = self.maxHealth
    self.phase = PHASES.PHASE_1
    self.isDefeated = false
    self.lastAttackTime = tick()
end

return BossFightController
