# Scientist Run - Architecture Overview

System diagram and design decisions for the game scaffold.

## System Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                      MainGameController                         │
│  (Orchestrates all systems, spawns players, loads levels)       │
└──────────────────────────┬──────────────────────────────────────┘
           │
           ├─────────────────────────────────────────┐
           │                                         │
           v                                         v
┌──────────────────────────┐        ┌────────────────────────────┐
│   LevelManager           │        │  Per-Player Systems        │
│ ─────────────────────── │        │ ──────────────────────────┐ │
│ • Level loading         │        │ • PlayerMovement         │ │
│ • Checkpoints tracking  │        │ • MultiplayerSync        │ │
│ • Progression/scoring   │        │ • Health tracking        │ │
│ • Level complete logic  │        │ • Input handling         │ │
└───────┬────────────────┘        │ • Animation state        │ │
        │                          └─────────────────────────┘ │
        │                                    │                  │
        │                                    v                  │
        │                        ┌────────────────────────────┐ │
        │                        │  HazardSystem              │ │
        │                        │ ──────────────────────────┐ │
        │                        │ • Spike traps             │ │
        │                        │ • Fire zones              │ │
        │                        │ • Electricity             │ │
        │                        │ • Moving platforms        │ │
        │                        │ • Timed obstacles         │ │
        │                        │ • Bottomless pits         │ │
        │                        └────────────────────────────┘ │
        │                                    │
        └────────────────────────────────────┼──────────────────┘
                                             │
                                             v
        ┌──────────────────────────┐   ┌─────────────────────┐
        │      GuardAI             │   │  BossFightController│
        │ ──────────────────────── │   │ ─────────────────── │
        │ • Patrol logic           │   │ • Phase management  │
        │ • Detection & chase      │   │ • Attack patterns   │
        │ • Pathfinding (TODO)     │   │ • Health tracking   │
        │ • Comedic behavior       │   │ • Minion spawning   │
        └──────────────────────────┘   └─────────────────────┘
                 │                              │
                 └──────────────┬───────────────┘
                                │
                                v
                    ┌──────────────────────────┐
                    │   Network Layer          │
                    │ ────────────────────────┐ │
                    │ • RemoteEvents          │ │
                    │ • Position sync         │ │
                    │ • Animation replication │ │
                    │ • Latency compensation  │ │
                    └──────────────────────────┘
```

## Data Flow

### Player Spawning

```
1. Player joins → MainGameController.PlayerAdded()
2. Character spawns → Character.Added event fires
3. Create PlayerMovement(player, character)
   └─ Sets up input handlers
   └─ Initializes physics loop
4. Create MultiplayerSync(player, character)
   └─ Starts network update loop
5. LevelManager:SpawnPlayerAtCheckpoint(player, 1)
   └─ Positions player at level start
```

### Movement → Network → Render

```
Client (LocalPlayer)
├─ PlayerMovement.UpdateMovementInput()
│  └─ Reads UserInputService (keyboard)
│
├─ PlayerMovement.ApplyMovement()
│  └─ Updates rootPart.AssemblyLinearVelocity
│
├─ MultiplayerSync.SendPositionUpdate()
│  └─ Fires SyncPosition RemoteEvent to server
│
Server
├─ Receives SyncPosition packet
├─ Validates position (TODO: anti-cheat)
├─ Broadcasts to all other clients
│
Other Clients
├─ MultiplayerSync.ReceivePositionUpdate()
│  └─ Stores targetPosition
│
├─ RenderStepped → Interpolates toward target
│  └─ Lerp from currentPos to targetPos over INTERPOLATION_TIME
│
└─ Result: Smooth remote player movement
```

### Damage Flow

```
Player touches Hazard
    ↓
HazardSystem.OnHazardTouched()
    ↓
(Debounce check)
    ↓
DamagePlayer(player, damage, knockback, hitPart)
    ↓
humanoid:TakeDamage(damage)
humanoid.Health decreased
    ↓
If health <= 0:
    LevelManager.OnPlayerDied(player)
        ↓
        lives--
        If lives > 0:
            Respawn at last checkpoint
        Else:
            Game Over
```

### Checkpoint Progression

```
Player touches Checkpoint → CheckpointDetector
    ↓
LevelManager.OnCheckpointReached(player, index)
    ↓
If index > lastCheckpoint:
    lastCheckpoint = index
    score += POINTS_CHECKPOINT
    
Broadcast: checkpointReachedEvent:FireAllClients()
    ↓
Client updates UI
Client can see on HUD: "Checkpoint 3 reached!"
```

### Boss Phase Transitions

```
BossFightController.UpdatePhase()
    ↓
(Every frame) Check health% vs thresholds
    ├─ 100-66% → Phase 1
    ├─  66-33% → Phase 2
    └─   0-33% → Phase 3
    ↓
If phase changed:
    OnPhaseTransition(newPhase)
    ├─ Update attack patterns
    ├─ Increase speed/difficulty
    ├─ (Phase 3) Spawn minions
    └─ Broadcast: bossPhaseEvent:FireAllClients()
    ↓
Client visual feedback (boss color change, music, etc.)
```

## Key Design Decisions

### 1. Modular Architecture

**Why:** Each system is self-contained and testable.

- PlayerMovement handles ONLY input/physics
- GuardAI handles ONLY NPC behavior
- HazardSystem handles ONLY hazard logic
- LevelManager handles ONLY progression/scoring

**Benefit:** Easy to test each system independently. Easy to extend.

### 2. Event-Driven Synchronization

**Why:** Server is source of truth, but doesn't push every frame.

- Client sends position → Server broadcasts → All clients interpolate
- This reduces bandwidth (not syncing every frame)
- Interpolation makes movement smooth despite network latency

**Benefit:** Smooth multiplayer without constant network spam.

### 3. Debounce System for Hazards

**Why:** Prevents instant multiple-hit exploits.

```lua
-- Without debounce: touching spike continuously = infinite damage
-- With debounce: touching spike = damage once per CONFIG.DEBOUNCE_TIME
```

**Benefit:** Fair and predictable damage mechanics.

### 4. Configuration Tables

**Why:** Game balance can be tuned without rewriting code.

```lua
-- Change this:
CONFIG.WALK_SPEED = 16

-- Instead of:
-- Find all instances of `16` related to speed in the codebase
```

**Benefit:** Non-programmers can balance the game by editing numbers.

### 5. Phase-Based Boss Difficulty

**Why:** Boss becomes harder as health decreases, maintaining tension.

```
Phase 1 (100-66% HP):
  - Speed: 15
  - Attacks: Charge, Laser, Shockwave
  - Interval: 2 seconds

Phase 2 (66-33% HP):
  - Speed: 20
  - Attacks: Above + Slam, Spin
  - Interval: 1.5 seconds

Phase 3 (33-0% HP):
  - Speed: 25
  - Attacks: All above + Explode, Minions
  - Interval: 1 second
```

**Benefit:** Boss fight feels progressively harder and more dangerous.

## Networking Model

### Client vs Server Responsibilities

| Operation | Where | Why |
|-----------|-------|-----|
| Input handling | Client | Lower latency (instant response) |
| Physics simulation | Client (with server validation TODO) | Smooth local movement |
| Position synchronization | Server | Anti-cheat, authority |
| Damage calculation | Server | Anti-cheat, prevents cheating health |
| Animation state | Both | Smoothness + consistency |
| Hazard activation | Server | Authoritative hit detection |
| Level progression | Server | Prevents save-scumming |

### Latency Compensation

**Client-side prediction (TODO):**
```lua
-- Client extrapolates player movement based on velocity
-- Server corrects if prediction deviates too much
-- Feels responsive locally, authoritative globally
```

**Interpolation:**
```lua
-- Remote players are rendered slightly in the past
-- Movement is smoothly interpolated between sync packets
-- Hides network jitter from player perception
```

## Extensibility Points

### Adding a New Hazard Type

1. Add to `HAZARD_TYPES` enum in HazardSystem
2. Implement `Init<HazardType>()` method
3. Add handler in `OnHazardTouched()`

```lua
local HAZARD_TYPES = {
    SPIKES = "spikes",
    -- Add new:
    LASER_BEAM = "laser_beam",
}

function HazardSystem:InitLaserBeam(hazard)
    -- Setup behavior
end

function HazardSystem:OnHazardTouched(hazard, hit)
    if hazard.type == HAZARD_TYPES.LASER_BEAM then
        self:DamagePlayer(player, CONFIG.DAMAGE_LASER, CONFIG.KNOCKBACK_LASER, hit)
    end
end
```

### Adding a New Guard Behavior

1. Add to `STATES` in GuardAI
2. Implement `<BehaviorName>Behavior()` method
3. Add transition logic in `UpdateState()`

```lua
local STATES = {
    PATROL = "patrol",
    -- Add new:
    INVESTIGATING = "investigating",
}

function GuardAI:InvestigatingBehavior()
    -- Move toward sound source
end

function GuardAI:UpdateState()
    if self.state == STATES.INVESTIGATING then
        self:InvestigatingBehavior()
    end
end
```

### Adding a New Boss Attack

1. Add to `ATTACK_TYPES` in BossFightController
2. Implement `Attack<Name>()` method
3. Add to phase configs

```lua
local ATTACK_TYPES = {
    CHARGE = "charge",
    -- Add new:
    TELEPORT_BARRAGE = "teleport_barrage",
}

PHASE_CONFIG[PHASES.PHASE_3].attacks = {
    -- ...existing...
    ATTACK_TYPES.TELEPORT_BARRAGE,
}

function BossFightController:AttackTeleportBarrage()
    -- Teleport around arena, shoot projectiles
end
```

## Performance Considerations

### Optimization Strategies

1. **Spatial Partitioning (TODO)** — Use Region3 for large hazard zones instead of raycasting every frame
2. **Animation Pooling** — Cache animations instead of loading per-frame
3. **Network Batching** — Send multiple sync packets in one remote call
4. **Raycasting Throttling** — Only raycast for walls every N frames, not every frame
5. **Debounce Optimization** — Use Debris:AddItem() instead of manual timer cleanup

### Profiling Points

Test these under load (10+ players):

- Network event fire rate (should be < 20/sec per player)
- Raycasting frequency (should be throttled to < 60/sec)
- Garbage collection (should not spike above 10ms)
- Humanoid:MoveTo() call frequency

## Future Improvements

1. **Pathfinding Service** — Replace simple MoveTo with actual pathfinding for guards
2. **Lag Compensation** — Full client-side prediction + server validation
3. **Animation Blending** — Smooth transitions between animation states
4. **Sound System** — Positional audio for guards, hazards, boss
5. **Particle System** — Visual effects for damage, hazards, boss attacks
6. **DataStore Integration** — Persistent progress, leaderboards, cosmetics
7. **Mobile Support** — Touch input, mobile camera, button UI
8. **Ragdoll System** — Fun death animations instead of simple health = 0

---

**Architect Notes:** This scaffold is designed to be modular, extensible, and easy to understand. Each system is relatively self-contained, making it easy to modify or replace individual parts without affecting others.
