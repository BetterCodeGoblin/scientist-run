--[[
    MultiplayerSync.lua
    Handles networked synchronization: position, animation, latency compensation
    
    Dependencies:
    - Player.Character.HumanoidRootPart (networked)
    - Animator/Humanoid for animation replication
    - Remote Events in ReplicatedStorage.Events (client → server)
    - Remote Events in ReplicatedStorage.Events (server → clients)
    
    TODO: Implement interpolation for smooth movement on other clients
    TODO: Add lag compensation (client-side prediction + server correction)
    TODO: Optimize network bandwidth with position threshold checks
    TODO: Handle animation sync with timestamp validation
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local MultiplayerSync = {}
MultiplayerSync.__index = MultiplayerSync

-- Configuration
local CONFIG = {
    SYNC_RATE = 15, -- Network updates per second
    POSITION_THRESHOLD = 2, -- Only send position if moved > this distance
    EXTRAPOLATION_FACTOR = 0.1, -- Predict movement based on velocity
    INTERPOLATION_TIME = 0.1, -- Smooth movement over N seconds
    MAX_LATENCY = 0.5, -- Max acceptable latency before correction
}

-- Sync packet structure
local PACKET = {
    position = Vector3.new(0, 0, 0),
    velocity = Vector3.new(0, 0, 0),
    rotation = CFrame.new(),
    animationState = "",
    timestamp = 0,
}

function MultiplayerSync.new(player, character)
    local self = setmetatable({}, MultiplayerSync)
    
    self.player = player
    self.character = character
    self.humanoid = character:WaitForChild("Humanoid")
    self.rootPart = character:WaitForChild("HumanoidRootPart")
    self.animator = character:WaitForChild("Humanoid"):FindFirstChildOfClass("Animator")
    
    self.isLocalPlayer = player == Players.LocalPlayer
    self.lastSyncTime = tick()
    self.lastSyncPosition = self.rootPart.Position
    
    -- Interpolation tracking
    self.targetPosition = self.rootPart.Position
    self.targetRotation = self.rootPart.CFrame
    self.interpolationStart = tick()
    self.remoteLatency = 0.05 -- Default latency estimate
    
    -- Animation sync
    self.lastAnimationState = ""
    self.animationQueue = {}
    
    -- Remote events (must exist in ReplicatedStorage.Events)
    self.syncPositionEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("SyncPosition")
    self.syncAnimationEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("SyncAnimation")
    
    self:SetupNetworking()
    self:SetupInterpolation()
    
    return self
end

function MultiplayerSync:SetupNetworking()
    if self.isLocalPlayer then
        -- Client: Send position and animation updates to server
        RunService.Heartbeat:Connect(function()
            self:SendPositionUpdate()
            self:SendAnimationUpdate()
        end)
    else
        -- Remote player: Listen for sync events
        self.syncPositionEvent.OnClientEvent:Connect(function(packet)
            self:ReceivePositionUpdate(packet)
        end)
        
        self.syncAnimationEvent.OnClientEvent:Connect(function(packet)
            self:ReceiveAnimationUpdate(packet)
        end)
    end
end

function MultiplayerSync:SendPositionUpdate()
    --[[
    Client sends position to server at fixed rate
    Only send if player moved significantly to save bandwidth
    TODO: Implement delta compression (only send changed values)
    TODO: Add bandwidth estimation and adaptive rate
    ]]
    
    local currentTime = tick()
    if (currentTime - self.lastSyncTime) < (1 / CONFIG.SYNC_RATE) then
        return
    end
    
    local positionDelta = (self.rootPart.Position - self.lastSyncPosition).Magnitude
    if positionDelta < CONFIG.POSITION_THRESHOLD then
        return
    end
    
    local packet = {
        position = self.rootPart.Position,
        velocity = self.rootPart.AssemblyLinearVelocity,
        rotation = self.rootPart.CFrame,
        timestamp = currentTime,
    }
    
    -- Send to server (server broadcasts to other clients)
    self.syncPositionEvent:FireServer(packet)
    
    self.lastSyncTime = currentTime
    self.lastSyncPosition = self.rootPart.Position
end

function MultiplayerSync:ReceivePositionUpdate(packet)
    --[[
    Remote client receives position update and interpolates movement
    TODO: Implement prediction based on velocity history
    TODO: Add jitter buffering for stable playback
    ]]
    
    if not packet or not packet.position then return end
    
    local currentTime = tick()
    local latency = currentTime - packet.timestamp
    
    -- Clamp latency to reasonable bounds
    latency = math.max(0, math.min(latency, CONFIG.MAX_LATENCY))
    self.remoteLatency = latency * 0.8 + self.remoteLatency * 0.2 -- Smooth average
    
    -- Extrapolate based on velocity
    local extrapolatedPos = packet.position + packet.velocity * latency * CONFIG.EXTRAPOLATION_FACTOR
    
    self.targetPosition = extrapolatedPos
    self.targetRotation = packet.rotation
    self.interpolationStart = currentTime
end

function MultiplayerSync:SetupInterpolation()
    --[[
    Smoothly interpolate remote players' movement
    Runs on all clients for visual smoothness
    TODO: Adaptive interpolation speed based on latency
    TODO: Handle teleports (disable interpolation on large jumps)
    ]]
    
    RunService.RenderStepped:Connect(function()
        if self.isLocalPlayer then return end -- Don't interpolate self
        
        local currentTime = tick()
        local elapsedTime = currentTime - self.interpolationStart
        
        if elapsedTime < CONFIG.INTERPOLATION_TIME then
            local alpha = elapsedTime / CONFIG.INTERPOLATION_TIME
            local newPosition = self.rootPart.Position:Lerp(self.targetPosition, alpha)
            local newRotation = self.rootPart.CFrame:Lerp(self.targetRotation, alpha)
            
            -- Update position smoothly without triggering physics
            self.rootPart.CFrame = CFrame.new(newPosition) * newRotation:ToObjectSpace(CFrame.new())
        else
            -- Interpolation complete, snap to target
            self.rootPart.CFrame = CFrame.new(self.targetPosition) * self.targetRotation:ToObjectSpace(CFrame.new())
        end
    end)
end

function MultiplayerSync:SendAnimationUpdate()
    --[[
    Client sends animation state to server
    TODO: Implement animation parameter sync (speed, direction, etc.)
    TODO: Add animation transition validation
    ]]
    
    if not self.animator then return end
    
    local currentAnimState = self:GetCurrentAnimationState()
    
    if currentAnimState ~= self.lastAnimationState then
        local packet = {
            animationState = currentAnimState,
            timestamp = tick(),
        }
        
        self.syncAnimationEvent:FireServer(packet)
        self.lastAnimationState = currentAnimState
    end
end

function MultiplayerSync:ReceiveAnimationUpdate(packet)
    --[[
    Remote client receives animation state and plays it
    TODO: Validate animation exists in character's Animator
    TODO: Handle animation queuing for smooth transitions
    ]]
    
    if not packet or not packet.animationState then return end
    
    self:PlayRemoteAnimation(packet.animationState)
end

function MultiplayerSync:GetCurrentAnimationState()
    --[[
    Returns humanoid state enum as string for network sync
    TODO: Track custom animation states from PlayerMovement
    ]]
    
    if not self.humanoid then return "none" end
    
    local state = self.humanoid:GetState()
    return tostring(state)
end

function MultiplayerSync:PlayRemoteAnimation(animationState)
    --[[
    Play animation on remote character
    TODO: Integrate with character's Animator for custom animations
    TODO: Add animation smoothing/blending
    ]]
    
    -- Map state to animation
    -- This is a stub; actual animation playing depends on your animation system
    -- print("[" .. self.player.Name .. "] Playing animation: " .. animationState)
end

function MultiplayerSync:CompensateForLatency()
    --[[
    Applies client-side prediction for smoother feel
    Moves character ahead by predicted amount, server corrects if needed
    TODO: Implement server-side validation of predicted positions
    TODO: Add rollback for invalid predictions
    ]]
    
    if self.isLocalPlayer then
        local predictedPos = self.rootPart.Position + self.rootPart.AssemblyLinearVelocity * self.remoteLatency
        return predictedPos
    end
    
    return self.rootPart.Position
end

function MultiplayerSync:GetNetworkStatus()
    --[[
    Returns diagnostic info about network sync
    Useful for debug UI
    ]]
    
    return {
        latency = self.remoteLatency,
        lastSyncTime = self.lastSyncTime,
        targetPosition = self.targetPosition,
        currentPosition = self.rootPart.Position,
    }
end

function MultiplayerSync:SetAnimationQueue(animations)
    --[[
    Queue animations to play in sequence
    Useful for cutscenes or choreographed sequences
    TODO: Implement actual queue playback system
    ]]
    
    self.animationQueue = animations
end

function MultiplayerSync:Destroy()
    -- Cleanup connections
    -- TODO: Disconnect all Heartbeat/RenderStepped connections
end

return MultiplayerSync
