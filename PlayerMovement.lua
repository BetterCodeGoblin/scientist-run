--[[
    PlayerMovement.lua
    Handles all player movement: walk, jump, wall-jump, slide, parkour mechanics
    
    Dependencies:
    - Assumes player has Humanoid, RootPart, and Animate script
    - Fires custom signals for animation sync (RemoteEvents)
    
    TODO: Integrate with MultiplayerSync for client-side prediction
    TODO: Add footstep sounds (integrate with SoundManager)
    TODO: Tune jump height and air control based on playtesting
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local PlayerMovement = {}
PlayerMovement.__index = PlayerMovement

-- Configuration
local CONFIG = {
    WALK_SPEED = 16,
    SPRINT_SPEED = 25,
    JUMP_POWER = 50,
    WALL_JUMP_POWER = 60,
    SLIDE_SPEED = 35,
    WALL_SLIDE_FRICTION = 0.2,
    AIR_CONTROL = 0.15,
    PARKOUR_CLIMB_HEIGHT = 5,
    GROUND_RAYCAST_DISTANCE = 3.5,
    WALL_RAYCAST_DISTANCE = 5,
}

-- Movement state machine
local STATES = {
    IDLE = "idle",
    WALKING = "walking",
    SPRINTING = "sprinting",
    JUMPING = "jumping",
    FALLING = "falling",
    WALL_SLIDING = "wall_sliding",
    SLIDING = "sliding",
    WALL_JUMPING = "wall_jumping",
    CLIMBING = "climbing",
}

function PlayerMovement.new(player, character)
    local self = setmetatable({}, PlayerMovement)
    
    self.player = player
    self.character = character
    self.humanoid = character:WaitForChild("Humanoid")
    self.rootPart = character:WaitForChild("HumanoidRootPart")
    
    self.state = STATES.IDLE
    self.isGrounded = false
    self.wallNormal = nil
    self.lastGroundTime = 0
    self.coyoteFrames = 4 -- Frames to allow jump after leaving ground
    
    self.inputBuffer = {}
    self.moveDirection = Vector3.new(0, 0, 0)
    self.velocity = Vector3.new(0, 0, 0)
    
    self:SetupInputHandlers()
    self:SetupPhysics()
    
    return self
end

function PlayerMovement:SetupInputHandlers()
    --[[
    TODO: Consider mapping to ContextActionService for mobile/controller support
    Current: WASD for movement, Space for jump, Shift for sprint, C for slide
    ]]
    
    local inputMap = {
        [Enum.KeyCode.W] = "moveForward",
        [Enum.KeyCode.A] = "moveLeft",
        [Enum.KeyCode.S] = "moveBackward",
        [Enum.KeyCode.D] = "moveRight",
        [Enum.KeyCode.Space] = "jump",
        [Enum.KeyCode.LeftShift] = "sprint",
        [Enum.KeyCode.C] = "slide",
    }
    
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        local action = inputMap[input.KeyCode]
        if action then
            self.inputBuffer[action] = true
            
            if action == "jump" then
                self:HandleJumpInput()
            elseif action == "slide" then
                self:HandleSlideInput()
            end
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        local action = inputMap[input.KeyCode]
        if action then
            self.inputBuffer[action] = false
        end
    end)
end

function PlayerMovement:SetupPhysics()
    -- BodyVelocity for smooth movement (replace with AssemblyLinearVelocity in newer Roblox)
    -- TODO: Migrate to newer physics API once tested
    
    RunService.RenderStepped:Connect(function(deltaTime)
        self:UpdateGroundDetection()
        self:UpdateMovementInput()
        self:UpdateState()
        self:ApplyMovement(deltaTime)
    end)
end

function PlayerMovement:UpdateGroundDetection()
    --[[
    Raycasts downward to detect if player is on ground
    TODO: Improve with RaycastParams and handle multiple surface types
    ]]
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = { self.character }
    
    local rayResult = workspace:Raycast(
        self.rootPart.Position,
        Vector3.new(0, -CONFIG.GROUND_RAYCAST_DISTANCE, 0),
        raycastParams
    )
    
    self.isGrounded = rayResult ~= nil
    
    if self.isGrounded then
        self.lastGroundTime = tick()
    end
end

function PlayerMovement:DetectWall()
    --[[
    Detects adjacent walls for wall-jump and wall-slide mechanics
    Returns: (wallNormal, hitInstance) or (nil, nil)
    TODO: Cache wall detection, optimize raycasts
    ]]
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = { self.character }
    
    local directions = {
        self.rootPart.CFrame.RightVector,
        -self.rootPart.CFrame.RightVector,
        self.rootPart.CFrame.LookVector,
        -self.rootPart.CFrame.LookVector,
    }
    
    for _, direction in ipairs(directions) do
        local rayResult = workspace:Raycast(
            self.rootPart.Position,
            direction * CONFIG.WALL_RAYCAST_DISTANCE,
            raycastParams
        )
        
        if rayResult then
            return rayResult.Normal, rayResult.Instance
        end
    end
    
    return nil, nil
end

function PlayerMovement:UpdateMovementInput()
    local input = Vector3.new(0, 0, 0)
    
    if self.inputBuffer["moveForward"] then
        input = input + self.rootPart.CFrame.LookVector
    end
    if self.inputBuffer["moveBackward"] then
        input = input - self.rootPart.CFrame.LookVector
    end
    if self.inputBuffer["moveLeft"] then
        input = input - self.rootPart.CFrame.RightVector
    end
    if self.inputBuffer["moveRight"] then
        input = input + self.rootPart.CFrame.RightVector
    end
    
    if input.Magnitude > 0 then
        input = input.Unit
    end
    
    self.moveDirection = input
end

function PlayerMovement:HandleJumpInput()
    if self.isGrounded then
        self:Jump(CONFIG.JUMP_POWER)
    elseif (tick() - self.lastGroundTime) < (self.coyoteFrames / 60) then
        -- Coyote time: allow jump shortly after leaving ground
        self:Jump(CONFIG.JUMP_POWER)
    else
        -- Check for wall jump
        local wallNormal, _ = self:DetectWall()
        if wallNormal then
            self:WallJump(wallNormal)
        end
    end
end

function PlayerMovement:HandleSlideInput()
    if self.isGrounded and self.moveDirection.Magnitude > 0 then
        self.state = STATES.SLIDING
        -- TODO: Implement slide physics, duration, and cooldown
    end
end

function PlayerMovement:Jump(power)
    local jumpDirection = Vector3.new(0, 1, 0)
    self.humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    self.rootPart.AssemblyLinearVelocity = Vector3.new(
        self.rootPart.AssemblyLinearVelocity.X,
        power,
        self.rootPart.AssemblyLinearVelocity.Z
    )
    self.state = STATES.JUMPING
end

function PlayerMovement:WallJump(wallNormal)
    --[[
    Wall jump: propel player away from wall at angle
    TODO: Add screen shake, particle effects on wall jump
    ]]
    
    local jumpDirection = (Vector3.new(0, 1, 0) + wallNormal * 0.5).Unit
    self.rootPart.AssemblyLinearVelocity = jumpDirection * CONFIG.WALL_JUMP_POWER
    self.state = STATES.WALL_JUMPING
end

function PlayerMovement:UpdateState()
    local verticalVelocity = self.rootPart.AssemblyLinearVelocity.Y
    
    -- Transition logic
    if self.state == STATES.SLIDING then
        -- Check slide duration/cooldown
        -- TODO: Implement slide state management
    elseif self.state == STATES.WALL_SLIDING then
        -- Reduce downward velocity while on wall
        self.rootPart.AssemblyLinearVelocity = Vector3.new(
            self.rootPart.AssemblyLinearVelocity.X,
            math.max(verticalVelocity, -CONFIG.WALL_SLIDE_FRICTION * 10),
            self.rootPart.AssemblyLinearVelocity.Z
        )
    elseif not self.isGrounded and verticalVelocity < -5 then
        local wallNormal, _ = self:DetectWall()
        if wallNormal then
            self.state = STATES.WALL_SLIDING
        else
            self.state = STATES.FALLING
        end
    elseif self.isGrounded then
        if self.moveDirection.Magnitude > 0 then
            if self.inputBuffer["sprint"] then
                self.state = STATES.SPRINTING
            else
                self.state = STATES.WALKING
            end
        else
            self.state = STATES.IDLE
        end
    end
end

function PlayerMovement:ApplyMovement(deltaTime)
    local targetSpeed = CONFIG.WALK_SPEED
    
    if self.state == STATES.SPRINTING then
        targetSpeed = CONFIG.SPRINT_SPEED
    elseif self.state == STATES.SLIDING then
        targetSpeed = CONFIG.SLIDE_SPEED
    end
    
    local horizontalVelocity = self.rootPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
    local targetVelocity = self.moveDirection * targetSpeed
    
    -- Smooth acceleration
    local airControl = self.isGrounded and 1 or CONFIG.AIR_CONTROL
    local newVelocity = horizontalVelocity:Lerp(targetVelocity, 0.1 * airControl)
    
    self.rootPart.AssemblyLinearVelocity = Vector3.new(
        newVelocity.X,
        self.rootPart.AssemblyLinearVelocity.Y,
        newVelocity.Z
    )
    
    -- TODO: Update animation based on state
    -- self:PlayAnimation(self.state)
end

function PlayerMovement:GetState()
    return self.state
end

function PlayerMovement:Destroy()
    -- Cleanup connections
    -- TODO: Disconnect all connections
end

return PlayerMovement
