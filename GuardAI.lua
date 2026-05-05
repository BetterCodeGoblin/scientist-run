--[[
    GuardAI.lua
    Patrol guards with chase detection, pathfinding, and comedic behavior
    
    Dependencies:
    - Model with Humanoid, HumanoidRootPart
    - Waypoints defined in workspace or configuration
    - Custom signals for state changes
    
    TODO: Integrate with PathfindingService for dynamic pathfinding
    TODO: Add comedic animations (slipping, panicking, looking around confused)
    TODO: Implement fear/alertness states with visual indicators
]]

local PathfindingService = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")

local GuardAI = {}
GuardAI.__index = GuardAI

-- Configuration
local CONFIG = {
    PATROL_SPEED = 12,
    CHASE_SPEED = 20,
    RETREAT_SPEED = 25,
    DETECTION_RANGE = 50,
    ATTACK_RANGE = 15,
    VISION_CONE = 120, -- degrees
    REACTION_TIME = 0.5, -- seconds
    PATROL_WAIT_TIME = 2,
    CHASE_TIMEOUT = 10, -- seconds before losing target
    COMEDY_CHANCE = 0.1, -- 10% chance per update for comedic action
}

-- AI States
local STATES = {
    IDLE = "idle",
    PATROL = "patrol",
    ALERT = "alert",
    CHASING = "chasing",
    ATTACKING = "attacking",
    RETREATING = "retreating",
    CONFUSED = "confused", -- Comedic state: lost target
}

function GuardAI.new(guardModel, patrolWaypoints)
    local self = setmetatable({}, GuardAI)
    
    self.model = guardModel
    self.humanoid = guardModel:WaitForChild("Humanoid")
    self.rootPart = guardModel:WaitForChild("HumanoidRootPart")
    self.patrolWaypoints = patrolWaypoints or {}
    
    self.state = STATES.IDLE
    self.targetPlayer = nil
    self.lastDetectionTime = 0
    self.currentWaypointIndex = 1
    self.isMoving = false
    
    self.reactionTimer = 0
    self.comedyTimer = 0
    self.chaseTimer = 0
    
    self:SetupAI()
    
    return self
end

function GuardAI:SetupAI()
    RunService.Heartbeat:Connect(function(deltaTime)
        self:UpdateAI(deltaTime)
    end)
    
    -- Handle humanoid death
    self.humanoid.Died:Connect(function()
        self:OnDeath()
    end)
end

function GuardAI:UpdateAI(deltaTime)
    self.reactionTimer = math.max(0, self.reactionTimer - deltaTime)
    self.comedyTimer = math.max(0, self.comedyTimer - deltaTime)
    self.chaseTimer = self.targetPlayer and (self.chaseTimer + deltaTime) or 0
    
    -- Sense players in range
    if self.reactionTimer <= 0 then
        self:DetectPlayers()
        self.reactionTimer = CONFIG.REACTION_TIME
    end
    
    -- Handle comedic moments
    if self.comedyTimer <= 0 and math.random() < CONFIG.COMEDY_CHANCE then
        self:DoComedyAction()
        self.comedyTimer = 1
    end
    
    -- Update state machine
    self:UpdateState(deltaTime)
end

function GuardAI:DetectPlayers()
    --[[
    Scan for players within detection range and vision cone
    Returns first visible player in range, or nil
    ]]
    
    local players = game:GetService("Players"):GetPlayers()
    local closestPlayer = nil
    local closestDistance = math.huge
    
    for _, player in ipairs(players) do
        if player.Character then
            local targetPos = player.Character:FindFirstChild("HumanoidRootPart")
            if targetPos then
                local distance = (targetPos.Position - self.rootPart.Position).Magnitude
                
                if distance < CONFIG.DETECTION_RANGE then
                    if self:IsInVisionCone(targetPos.Position) then
                        if distance < closestDistance then
                            closestDistance = distance
                            closestPlayer = player
                        end
                    end
                end
            end
        end
    end
    
    if closestPlayer then
        self.targetPlayer = closestPlayer
        self.lastDetectionTime = tick()
        self.chaseTimer = 0
        self.state = STATES.ALERT
    elseif self.targetPlayer and (tick() - self.lastDetectionTime) > CONFIG.CHASE_TIMEOUT then
        -- Lost target
        self.targetPlayer = nil
        self.state = STATES.CONFUSED
    end
end

function GuardAI:IsInVisionCone(targetPos)
    --[[
    Check if targetPos is within guard's vision cone
    TODO: Implement line-of-sight check (raycasting for obstacles)
    ]]
    
    local directionToTarget = (targetPos - self.rootPart.Position).Unit
    local forwardDirection = self.rootPart.CFrame.LookVector
    
    local angleToTarget = math.acos(math.min(1, forwardDirection:Dot(directionToTarget)))
    local angleInDegrees = math.deg(angleToTarget)
    
    return angleInDegrees <= (CONFIG.VISION_CONE / 2)
end

function GuardAI:UpdateState(deltaTime)
    if self.state == STATES.PATROL then
        self:PatrolBehavior()
    elseif self.state == STATES.ALERT then
        self:AlertBehavior()
    elseif self.state == STATES.CHASING then
        self:ChaseBehavior()
    elseif self.state == STATES.ATTACKING then
        self:AttackBehavior()
    elseif self.state == STATES.RETREATING then
        self:RetreatingBehavior()
    elseif self.state == STATES.CONFUSED then
        self:ConfusedBehavior()
    end
end

function GuardAI:PatrolBehavior()
    --[[
    Walk between patrol waypoints
    TODO: Add pathfinding for non-straight paths
    TODO: Add idle animations at waypoints
    ]]
    
    if #self.patrolWaypoints == 0 then
        self.humanoid:MoveTo(self.rootPart.Position)
        return
    end
    
    local currentWaypoint = self.patrolWaypoints[self.currentWaypointIndex]
    local distanceToWaypoint = (currentWaypoint - self.rootPart.Position).Magnitude
    
    if distanceToWaypoint < 5 then
        self.currentWaypointIndex = self.currentWaypointIndex % #self.patrolWaypoints + 1
    else
        self.humanoid:MoveTo(currentWaypoint, false)
    end
end

function GuardAI:AlertBehavior()
    --[[
    Player detected, move to prepare for chase
    TODO: Add alert animation/sound
    ]]
    
    if self.targetPlayer and self.targetPlayer.Character then
        local targetPos = self.targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetPos then
            local distance = (targetPos.Position - self.rootPart.Position).Magnitude
            
            if distance < CONFIG.ATTACK_RANGE then
                self.state = STATES.ATTACKING
            else
                self.state = STATES.CHASING
                self.humanoid:MoveTo(targetPos.Position, false)
            end
        end
    else
        self.state = STATES.PATROL
    end
end

function GuardAI:ChaseBehavior()
    --[[
    Chase the detected player at high speed
    TODO: Implement evasive logic if player escapes to high ground
    TODO: Add chase timeout for "lost in crowd" moments
    ]]
    
    if self.targetPlayer and self.targetPlayer.Character then
        local targetPos = self.targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetPos then
            local distance = (targetPos.Position - self.rootPart.Position).Magnitude
            
            if distance < CONFIG.ATTACK_RANGE then
                self.state = STATES.ATTACKING
            else
                -- Lead the target slightly (predictive pathfinding)
                local targetVelocity = targetPos.AssemblyLinearVelocity
                local predictedPos = targetPos.Position + targetVelocity * 0.3
                self.humanoid:MoveTo(predictedPos, false)
            end
            
            -- Timeout check
            if self.chaseTimer > CONFIG.CHASE_TIMEOUT then
                self.targetPlayer = nil
                self.state = STATES.CONFUSED
            end
        end
    else
        self.state = STATES.PATROL
    end
end

function GuardAI:AttackBehavior()
    --[[
    Guard reaches player, attempt capture/hit
    TODO: Implement actual attack (raycast, damage, knockback)
    TODO: Add attack animations and cooldown
    ]]
    
    if self.targetPlayer and self.targetPlayer.Character then
        local targetPos = self.targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetPos then
            local distance = (targetPos.Position - self.rootPart.Position).Magnitude
            
            if distance < CONFIG.ATTACK_RANGE then
                -- TODO: Deal damage or trigger game event
                -- local success = self:AttemptCapture(targetPos)
                -- if success then self.state = STATES.PATROL end
            else
                self.state = STATES.CHASING
            end
        end
    else
        self.state = STATES.PATROL
    end
end

function GuardAI:RetreatingBehavior()
    --[[
    Guard retreats from threat (low health, outnumbered, etc.)
    TODO: Implement retreat logic and conditions
    ]]
    
    -- Find nearest safe waypoint or retreat location
    if #self.patrolWaypoints > 0 then
        local retreatPoint = self.patrolWaypoints[1]
        self.humanoid:MoveTo(retreatPoint, false)
    end
end

function GuardAI:ConfusedBehavior()
    --[[
    Comedic state: guard lost the target and is confused
    Wanders around looking confused
    TODO: Add confused animations (looking around, scratching head)
    ]]
    
    local wanderRadius = 20
    local randomWander = self.rootPart.Position + Vector3.new(
        math.random(-wanderRadius, wanderRadius),
        0,
        math.random(-wanderRadius, wanderRadius)
    )
    
    self.humanoid:MoveTo(randomWander, false)
    
    -- Snap back to patrol after confused time
    if self.comedyTimer <= 0 then
        self.state = STATES.PATROL
    end
end

function GuardAI:DoComedyAction()
    --[[
    Perform random comedic action
    Examples: slip on banana, panic, look confused, spin around
    TODO: Implement actual comedy animations
    ]]
    
    local comedyActions = {
        "slip",
        "panic",
        "lookconfused",
        "spin",
        "stopandfacepalm",
    }
    
    local action = comedyActions[math.random(#comedyActions)]
    
    -- print("[" .. self.model.Name .. "] Comedy action: " .. action)
    
    -- TODO: Trigger corresponding animation or behavior
end

function GuardAI:OnDeath()
    --[[
    Guard defeated - cleanup
    TODO: Trigger death animation, ragdoll, or respawn
    ]]
    
    -- print("[" .. self.model.Name .. "] Guard defeated!")
end

function GuardAI:SetPatrolWaypoints(waypoints)
    self.patrolWaypoints = waypoints
    self.currentWaypointIndex = 1
end

function GuardAI:GetState()
    return self.state
end

function GuardAI:IsAlertToPlayer(player)
    return self.state == STATES.CHASING or self.state == STATES.ATTACKING
end

return GuardAI
