# SCIENTIST RUN — QA Testing & Balance Pass Strategy

**Document Version:** 1.0  
**Date:** May 5, 2026  
**Status:** Ready for Implementation  
**Scope:** Pre-Launch QA, Balance Testing, and Accessibility Review

---

## EXECUTIVE SUMMARY

This document outlines a comprehensive testing and balance strategy for **Scientist Run** to ensure:
- **Multiplayer stability** across 2-4 player sessions with realistic lag conditions
- **Exploit-free gameplay** preventing game-breaking mechanics (wall clips, infinite jumps, sequence softlocks)
- **Fair difficulty curve** with tuned obstacle timing, guard AI, and boss DPS calculations
- **Full accessibility** supporting colorblind players, motion-sensitive users, and deaf/hard-of-hearing players
- **KPI achievement** targeting session metrics, retention, and difficulty distribution

**Testing Timeline:** 3-4 weeks pre-launch  
**QA Team Size:** 4-6 testers (roles: generalist, balance specialist, accessibility auditor, stress tester)

---

## PART 1: MULTIPLAYER STRESS TEST SCENARIOS

### 1.1 Test Infrastructure

**Setup Requirements:**
- **Local Server:** Roblox Studio with networking enabled
- **Test Clients:** 4-8 simultaneous client instances (can run on single machine or distributed)
- **Network Simulation Tools:** Use Roblox Studio's network throttle or external tools (NetLimiter, Clumsy)
- **Logging:** Enable Roblox output console logging for all clients and server
- **Metrics Dashboard:** Record frame rate, latency, packet loss, and player position desync

**Pre-Test Checklist:**
- [ ] Server is running in multiplayer mode
- [ ] All clients have client-side prediction enabled
- [ ] Network replication rate set to 30 Hz
- [ ] Logging enabled for collision events and checkpoint triggers
- [ ] Test data clear (no residual player data from previous runs)

---

### 1.2 Scenario 1: Baseline Sync (Ideal Conditions)

**Objective:** Establish baseline multiplayer behavior with no network degradation

**Setup:**
- 4 players, ideal network (latency: 0-5ms, packet loss: 0%)
- Players spawn together in Stage 1
- All 4 players stay within visual range throughout stage

**Test Steps:**
1. All players enter Stage 1 together
2. Players move independently (no specific coordination)
3. Record player positions every 0.5 seconds on server and each client
4. Checkpoint 1: All players reach checkpoint together
5. Checkpoint 2: Players reach at different times; measure position sync
6. Stage 1 exit: All players finish stage

**Success Criteria:**
- [ ] Position desync <2 studs between any two players
- [ ] Collision detection consistent across all clients
- [ ] Checkpoint triggers for all players within 0.1 seconds of first player
- [ ] No player clipping through obstacles despite simultaneous movement
- [ ] Guard pathfinding appears consistent from all client perspectives

**Expected Duration:** 5-8 minutes  
**Repeat:** 3 times with fresh checkpoint resets

---

### 1.3 Scenario 2: High Latency (100-200ms)

**Objective:** Test gameplay stability when 1-2 players experience high latency

**Setup:**
- 4 players; artificially increase latency on 2 clients to 100-200ms
- Keep packet loss at 0%
- Run same playthrough as Scenario 1

**Network Config:**
```
Player A (Host): 5ms latency
Player B: 150ms latency (simulated)
Player C: 5ms latency
Player D: 200ms latency (simulated)
```

**Test Steps:**
1. All players enter Stage 1
2. Observe high-latency players' apparent positions vs. actual server positions
3. Run all 4 players through first obstacle course simultaneously
4. Measure desync on high-latency players when colliding with timed obstacles
5. Measure desync when low-latency players "pass" high-latency players

**Success Criteria:**
- [ ] High-latency players experience max 5 stud desync from server truth
- [ ] Low-latency players do not rubber-band when near high-latency players
- [ ] Collision events are correctly resolved despite latency differences
- [ ] Checkpoint triggers work correctly even with 200ms latency on one player
- [ ] Guard AI doesn't break or get confused by latent player positions

**Expected Failure Modes:**
- Rubber-banding (player jumps backward due to server correction)
- False collision on client side (player hits hazard locally but not on server)
- Guard targeting unreliable (chases ghost position)

**Mitigation Actions:**
- Increase client-side prediction window from 0.1s to 0.15s
- Add position smoothing for distant players
- Implement guard lead-ahead targeting (predict player position)

---

### 1.4 Scenario 3: Packet Loss (2-5%)

**Objective:** Simulate real-world network instability with dropped packets

**Setup:**
- 4 players; apply 3% packet loss to all connections
- Latency: 30-60ms baseline (realistic)
- Run Stage 1-2 playthrough

**Test Steps:**
1. All players enter with packet loss active
2. Players jump through moving platforms simultaneously
3. Measure checkpoint trigger reliability (does it register for all players?)
4. Measure hazard collision accuracy (does a spike hit register despite dropped packets?)
5. Test guard pathfinding under packet loss (does guard ever get "stuck" or teleport?)

**Success Criteria:**
- [ ] Checkpoint triggers register on 100% of attempts (0 missed triggers)
- [ ] Hazard collision accuracy >98% (1 false negative per 50 attempts acceptable)
- [ ] No player teleportation (max 3 stud jump between position updates)
- [ ] Guard movement appears smooth despite packet loss (linear interpolation works)
- [ ] No desync between player inventory/health state

**Expected Failure Modes:**
- Missed checkpoint triggers (player crosses but doesn't register)
- Delayed hazard collision (spike "activates" 0.5s late)
- Guard teleportation (jumps between positions due to missed updates)

**Mitigation Actions:**
- Implement checkpoint re-validation (query server if uncertain)
- Use generous collision hitboxes for critical hazards (laser width +10%)
- Send guard state updates at 60 Hz instead of 30 Hz

---

### 1.5 Scenario 4: Asymmetric Lag (Mixed Conditions)

**Objective:** Test when players have wildly different network conditions

**Setup:**
- Player A: 10ms latency, 0% loss (ideal)
- Player B: 150ms latency, 2% loss (moderate)
- Player C: 300ms latency, 5% loss (poor)
- Player D: 50ms latency, 0% loss (good)

**Test Steps:**
1. All 4 players spawn in Stage 2 (more complex obstacles)
2. Players race toward first checkpoint
3. Observe desync between players with vastly different network conditions
4. Measure if guard AI breaks when chasing players with 300ms latency
5. Run boss arena scenario: does Tim Drive's attack hitbox work correctly against all players?

**Success Criteria:**
- [ ] No player is "stuck" unable to progress due to desync
- [ ] Guard doesn't get completely lost tracking Player C (300ms delay)
- [ ] Boss attack hitboxes work consistently (at least 90% accuracy across all latencies)
- [ ] No player experiences involuntary teleportation
- [ ] Text/emotes are delivered to all players (social features robust)

**Expected Failure Modes:**
- Player C appears to be in wrong location to other players (visual glitch)
- Guard chases phantom position of Player C, never gets close
- Boss attacks "miss" Player C despite appearing to hit visually
- Players with good latency don't see Player C move for 0.5s at a time (big jumps)

**Mitigation Actions:**
- Implement client-side extrapolation for distant players (predict next position)
- Increase boss hitbox sizes (+15%) for fairness
- Add visual "lag indicator" so players understand desync is intentional, not glitch

---

### 1.6 Scenario 5: Mid-Game Disconnect & Rejoin

**Objective:** Ensure game gracefully handles player dropout and reconnection

**Setup:**
- 4 players enter Stage 3 together
- After 60 seconds, Player B's connection is severed
- Player B waits 30 seconds, then reconnects
- Continue until stage completion

**Test Steps:**
1. 4 players at checkpoint 1 of Stage 3
2. Disconnect Player B's network (alt-tab and kill client, or unplug network)
3. Server should mark Player B as "Away" and not fail the group
4. Other 3 players continue
5. After 30 seconds, Player B reconnects with fresh client
6. Player B spawns at current checkpoint (not where they left)
7. Continue stage and measure sync

**Success Criteria:**
- [ ] Game doesn't pause or reset when one player disconnects
- [ ] Disconnected player is marked "Away" (not blocking checkpoint progress)
- [ ] Rejoining player spawns at current checkpoint, fully healed
- [ ] No collision issues when rejoining player appears (no clipping into others)
- [ ] Health/dash charge states are correct upon rejoin
- [ ] Respawn 60-second timeout: if player doesn't rejoin, they're removed from roster

**Expected Failure Modes:**
- Game waits for Player B indefinitely (progress blocked)
- Player B teleports to spawn point when reconnecting (jarring)
- Player B rejoins with 0 health or old dash state (inconsistent)
- Game crashes when Player B tries to rejoin

**Mitigation Actions:**
- Implement 60-second auto-eviction for disconnected players
- Use server's checkpoint state (not client's) when player rejoins
- Add UI message: "Player [Name] is reconnecting..." to prevent confusion

---

### 1.7 Scenario 6: Full Stage Playthrough (4-Player, Mixed Conditions)

**Objective:** Run complete Stage 1-3 with 4 players under realistic mixed network conditions

**Setup:**
- 4 players with latency spread: 10ms, 80ms, 150ms, 30ms
- 1% packet loss on all connections
- No artificial throttling; use realistic internet conditions
- Record telemetry throughout

**Test Steps:**
1. All players spawn in Stage 1
2. Navigate through all obstacles to Stage 2
3. Complete Stage 2 with all checkpoints
4. Enter Stage 3 and complete first checkpoint
5. Exit game cleanly
6. Review recorded telemetry for anomalies

**Success Criteria:**
- [ ] All 4 players complete stages without critical errors
- [ ] No forced disconnections or timeouts
- [ ] Checkpoint system works 100% of attempts (12 checkpoints across 3 stages)
- [ ] Guard behavior is predictable and fair (not broken by latency)
- [ ] No hazard collision anomalies reported
- [ ] No player reports "feeling cheated" due to perceived lag disadvantage

**Data to Collect:**
- Player positions (server vs. client) at 1-second intervals
- Checkpoint trigger timestamps (accuracy ±0.1s)
- Guard chase events (did guard successfully tag any player? What was desync?)
- Hazard collision events (did collision occur when expected?)
- Network metrics (packet loss %, RTT latency, packet reorder count)

**Report Template:**
```
Stage 1 Playthrough:
  Players: A(10ms), B(80ms), C(150ms), D(30ms)
  Duration: 4:32
  Desync Average: 2.1 studs
  Checkpoint Triggers: 2/2 success
  Guard Chases: 1 (Player C evaded)
  Anomalies: None

[Repeat for Stages 2-3]
```

---

## PART 2: EXPLOIT DETECTION CHECKLIST

### 2.1 Movement & Collision Exploits

**A. Wall Clipping**

| Exploit | Description | Detection Method | Test Case |
|---------|-------------|------------------|-----------|
| **OOB Jump** | Jump out of level bounds through weak wall | Trigger volume; check for players outside level bounds | Attempt jump at every wall, especially corners |
| **Platform Edge Clip** | Jump through moving platform edge to skip section | Frame-by-frame replay; check collision hitbox vs. visual model | Jump to every moving platform edge; try to pass through |
| **Ledge Exploit** | Hang on ledge indefinitely, skip timed hazard | Timer limit on ledge grab; check if player is moving toward exit | Grab ledge and hold; measure max hang time (should be 3-4s) |
| **Convex Hull Bypass** | Exploit gaps in character collision capsule | Collision mesh inspection; test with thin walls/spikes | Walk between spike obstacles; verify spacing is impossible |

**Test Procedure:**
1. For each exploit type, identify the most likely location in each stage
2. Attempt exploit 10 times from that location
3. If 2+ successful exploits, flag for fixing
4. Document successful exploit with video, location, and reproduction steps

**Success Criteria:**
- [ ] 0 confirmed out-of-bounds exploits
- [ ] 0 platform edge clips that skip sections
- [ ] Ledge hang maxes at 4 seconds; no infinite hang
- [ ] All thin walls/gaps verified passable only by correct method

---

**B. Infinite Jump / Stun Glitch**

| Exploit | Description | Detection Method | Test Case |
|---------|-------------|------------------|-----------|
| **Double Jump** | Jump while in air, gain extra height | Frame-by-frame input log; verify only 1 jump per ground contact | Mash jump button in air; measure height gained |
| **Jump-Dash Chain** | Use dash mid-air, reset jump cooldown | Check if jump is only enabled when grounded | Jump, dash, try to jump again before landing |
| **Guard Stun Loop** | Get tagged by guard, exploit stun duration to repeat stun | Stun cooldown timer; check if guard can tag before cooldown ends | Get tagged, move toward guard, attempt second tag quickly |
| **Momentum Preservation** | Slide, buffer jump input, launch infinitely | Verify jump height resets each air phase | Slide, jump, measure if height varies or is consistent |

**Test Procedure:**
1. Create scenarios to trigger each glitch type
2. Attempt 15 times under different conditions
3. Measure output (jump height, dash charges, stun duration)
4. Compare to expected values; flag deviations >5%

**Success Criteria:**
- [ ] Jump height consistent (±5%) regardless of mashing
- [ ] Dash charges deplete correctly; no refund mid-air
- [ ] Guard stun cooldown enforced (3s minimum between tags)
- [ ] No momentum preservation bugs in jump-dash chains

---

**C. Speed / Sequence Skips**

| Exploit | Description | Detection Method | Test Case |
|---------|-------------|------------------|-----------|
| **Parkour Shortcut** | Find alternate route that skips intended sequence | Level design review; compare speedrun routes to intended path | Analyze top 10 speedruns; verify all use intended sequence |
| **Timed Platform Softlock** | Jump to platform during "inactive" phase; get stuck | Hitbox state logging; verify platform is impassable when inactive | Jump to timed platform during off-phase; attempt to progress |
| **Guard Pathfinding Loop** | Lead guard in circle; guard gets stuck in navigation | Guard AI logging; check for infinite path loops | Lead guard around complex obstacle repeatedly; check for halt |
| **Checkpoint Skip** | Jump over checkpoint trigger; skip stage section | Checkpoint position logging; verify trigger volume is large enough | Attempt to jump over/around checkpoint 10 times from all angles |

**Test Procedure:**
1. Speedrun Stage 1-3 multiple times; record best routes
2. Attempt to find shortcuts via wall jumping, unexpected jumps, etc.
3. For each potential shortcut, verify it's intended or fixable
4. Create a "intended speedrun route" documentation

**Success Criteria:**
- [ ] All speedrun routes follow intended design (no major skips)
- [ ] Timed platforms are impassable during off-phase
- [ ] Guard AI never gets stuck in navigation loop
- [ ] Checkpoint triggers cover entire passage; impossible to skip

---

### 2.2 Game State & Progression Exploits

**D. Health / Invulnerability Loops**

| Exploit | Description | Detection Method | Test Case |
|---------|-------------|------------------|-----------|
| **Health Pickup Spam** | Get tagged by guard, grab health before knockback lands | Health state logging; verify invulnerability frame covers all damage | Get tagged, grab health pickup instantly; check health state |
| **Invul Frame Extension** | Use animation stall to extend invulnerability | Damage event logging; check if damage is ignored outside window | Get damaged, move to next hazard during recovery; measure time |
| **Respawn Immunity** | Exploit respawn invulnerability to farm checkpoints | Respawn state machine review; verify immunity duration is 1-2s max | Die, respawn, attempt to damage enemy guards during invulnerability |

**Test Procedure:**
1. Intentionally cause damage events
2. Log health state before, during, and after damage
3. Measure invulnerability window duration
4. Verify health pickups don't affect damage cooldown

**Success Criteria:**
- [ ] Invulnerability window is exactly 1.5-2.0 seconds after damage
- [ ] Health pickups provide +1 health only if not currently damaged
- [ ] Can't pick up health during knockback stun (control disabled)

---

**E. Boss Fight Exploits**

| Exploit | Description | Detection Method | Test Case |
|---------|-------------|------------------|-----------|
| **Tim Phase Skip** | Damage Tim during wrong phase; skip to next phase | Phase state machine review; verify health gate is enforced | Try to hit Tim during Phase 1 shield; verify no damage taken |
| **Tim Hitbox Abuse** | Stand outside attack range; Tim can't hit | Attack hitbox visualization; verify coverage | Stand at corners of arena; measure if Tim's attacks reach |
| **Tim Pathfinding Loop** | Lead Tim in circles; he gets stuck | Tim AI logging; check path updates | Run circles around arena; verify Tim doesn't halt |
| **Arena Edge Exploit** | Jump to unreachable platform; Tim can't reach | Level bounds review; verify no OOB platforms | Jump to every arena corner; verify reachable by Tim or hazardous |

**Test Procedure:**
1. Fight Tim 5 times, attempting known exploits each time
2. Test all corner positions of arena
3. Measure Tim's ability to target and hit from each position
4. Verify phase gates work correctly

**Success Criteria:**
- [ ] Tim takes 0 damage during Phase 1 (shield active)
- [ ] Tim's attacks reach at least 70% of arena space
- [ ] Tim never gets stuck in pathfinding (timeout max 5 seconds)
- [ ] No unreachable platforms in arena (all reachable or hazardous)

---

### 2.3 Guard AI Exploits

**F. Guard Confusion / Behavioral Exploits**

| Exploit | Description | Detection Method | Test Case |
|---------|-------------|------------------|-----------|
| **Guard Target Cycling** | Get guards to chase each other instead of players | Guard target logging; verify target is always a player, never a guard | Make guards spawn next to each other; check targeting |
| **Guard Stun Loop** | Tag guard, escape, get re-tagged before cooldown | Guard chase cooldown review; verify minimum 3s between tag attempts | Get tagged, sprint away, circle back toward guard immediately |
| **Pathfinding Deadlock** | Two guards block each other on narrow platform | Multi-agent pathfinding review; check for collision avoidance | Force two guards onto narrow platform; observe behavior |
| **Range Exploit** | Attack guard from outside their detection range | Guard detection radius logging; verify consistent 60-stud range | Stand at exactly 70 studs from guard; move closer slowly |

**Test Procedure:**
1. Spawn guards in controlled scenarios
2. Log target, position, and state changes
3. Attempt to confuse guard behavior
4. Verify guards always pursue players, never each other

**Success Criteria:**
- [ ] Guards only target players (never other guards)
- [ ] Guard detection range is consistently 60 studs (±2)
- [ ] No pathfinding deadlocks between guards
- [ ] Guards can tag players across all stage areas (no dead zones)

---

### 2.4 Exploit Testing Summary Table

**Test Execution:**

| Category | Exploit Type | Test Count | Pass Target | Status |
|----------|--------------|-----------|-------------|--------|
| **Movement** | Wall clipping | 40 | 0 clips | 🔲 |
| **Movement** | Infinite jump | 30 | 0 glitches | 🔲 |
| **Movement** | Sequence skip | 20 | 0 unintended skips | 🔲 |
| **Game State** | Health exploitation | 20 | 0 exploits | 🔲 |
| **Game State** | Boss phase skip | 15 | 0 skips | 🔲 |
| **AI** | Guard confusion | 25 | 0 breakages | 🔲 |
| **Misc** | Progression softlock | 10 | 0 softlocks | 🔲 |

**Total Test Cases:** 160  
**Target Completion Rate:** 95%+ pass (1-2 exploits acceptable; note for post-launch patch)

---

## PART 3: BALANCE PASS METRICS

### 3.1 Obstacle Difficulty Tuning

**Objective:** Ensure obstacle difficulty increases smoothly across stages without jarring difficulty spikes

#### **A. Platform Jump Timing**

**Metric Definition:**
- **Platform Gap:** Distance between platforms (in studs)
- **Player Jump Range:** Player can jump 15 studs horizontal, 8 studs vertical (default)
- **Difficulty Threshold:**
  - Easy: 5-10 stud gaps (high margin for error)
  - Medium: 10-13 stud gaps (challenging but passable)
  - Hard: 13-15 stud gaps (high skill required; fails if timing slightly off)

**Stage-by-Stage Tuning:**

| Stage | Avg Gap | Max Gap | Easy % | Med % | Hard % | Target Distribution |
|-------|---------|---------|--------|-------|--------|---------------------|
| 1     | 7 studs | 10 studs | 80%   | 20%  | 0%    | 70% Easy, 30% Med   |
| 2     | 9 studs | 12 studs | 60%   | 40%  | 0%    | 60% Easy, 40% Med   |
| 3     | 11 studs | 14 studs | 30%  | 60%  | 10%   | 30% Easy, 50% Med, 20% Hard |
| 4     | 12 studs | 15 studs | 20%  | 50%  | 30%   | 20% Easy, 40% Med, 40% Hard |
| 5     | 13 studs | 15 studs | 10%  | 40%  | 50%   | 10% Easy, 30% Med, 60% Hard |

**Testing Procedure:**
1. Measure gap distance for every platform sequence in each stage
2. Classify each gap as Easy/Medium/Hard based on thresholds
3. Calculate percentage of each difficulty type per stage
4. Compare to target distribution
5. Adjust platform positions to meet target percentages

**Tuning Actions:**
- **If Stage 2 is 70% Easy (target 60%):** Move 2-3 platforms further apart
- **If Stage 4 is 40% Hard (target 40%):** Stage is balanced ✓
- **If Stage 5 is 20% Hard (target 60%):** Increase gap distances significantly

**Success Criteria:**
- [ ] Every stage matches target distribution within ±10%
- [ ] No stage has >50% gaps at minimum difficulty (too easy)
- [ ] No stage has >60% gaps at max difficulty (too punishing)

---

#### **B. Timed Obstacle Synchronization**

**Metric Definition:**
- **Window Size:** Time window during which player can safely pass obstacle (in seconds)
- **Cycle Time:** Total time for obstacle to complete one cycle (e.g., laser opens/closes)
- **Difficulty Formula:** Window Size / Cycle Time = Success Probability

**Timing Parameters:**

| Obstacle Type | Cycle Time | Easy Window | Med Window | Hard Window |
|---------------|-----------|------------|-----------|------------|
| **Laser Grid** | 4s | 2.0s (50%) | 1.5s (37%) | 1.0s (25%) |
| **Swinging Bar** | 3s | 1.5s (50%) | 1.0s (33%) | 0.7s (23%) |
| **Moving Platform** | 5s | 3.0s (60%) | 2.0s (40%) | 1.5s (30%) |
| **Conveyor Belt** | N/A (constant) | N/A | N/A | N/A |
| **Rolling Boulder** | N/A (spawn-based) | N/A | N/A | N/A |

**Stage Tuning:**

| Stage | Avg Success Window % | Expected Pass Rate | Tuning Action |
|-------|---------------------|-------------------|---------------|
| 1 | 55% | 85% (easy) | ✓ Ideal |
| 2 | 48% | 70% (moderate) | ✓ Ideal |
| 3 | 40% | 55% (challenging) | If <50%, widen windows by 0.2s |
| 4 | 35% | 45% (hard) | If <40%, widen windows by 0.3s |
| 5 | 30% | 35% (very hard) | ✓ Acceptable for expert stage |

**Testing Procedure:**
1. Record timing of each obstacle (laser on/off times, platform position, etc.)
2. Calculate window size for each obstacle
3. Run controlled tests: player attempts to pass 20 times per obstacle
4. Measure actual pass rate vs. theoretical success percentage
5. Adjust obstacle timing to match target pass rates

**Tuning Actions:**
- **If Stage 2 has 55% pass rate (target 70%):** Widen laser window by 0.3s
- **If Stage 4 has 35% pass rate (target 45%):** Increase platform cycle time by 0.5s (less rushed)
- **If Stage 5 has 50% pass rate (target 35%):** Tighten windows—reduce success probability

**Success Criteria:**
- [ ] Each stage achieves target pass rate ±10%
- [ ] No stage is too easy (>85% pass) or too hard (<30% pass)
- [ ] Difficulty increases steadily from Stage 1 to 5 (no sudden spikes)

---

#### **C. Hazard Density & Spacing**

**Metric Definition:**
- **Hazard Density:** Number of hazard objects per 100 studs of level progress
- **Safe Zone:** Uninterrupted safe area where player can catch breath (length in studs)
- **Exhaustion Factor:** Average duration between safe zones (in seconds)

**Spacing Parameters:**

| Stage | Hazard Count | Level Length | Density | Avg Safe Zone | Exhaustion |
|-------|-------------|--------------|---------|---------------|-----------|
| 1 | 15 | 400 studs | 3.75 | 30 studs | 15s |
| 2 | 25 | 450 studs | 5.5 | 20 studs | 12s |
| 3 | 40 | 500 studs | 8.0 | 15 studs | 10s |
| 4 | 55 | 550 studs | 10.0 | 10 studs | 8s |
| 5 | 70 | 600 studs | 11.7 | 8 studs | 6s |

**Testing Procedure:**
1. Measure level length from start to final checkpoint
2. Count all hazard objects in each stage
3. Identify safe zones (10+ stud sections with no hazards)
4. Calculate density and average safe zone size
5. Speedrun each stage; measure time between hazards encountered

**Tuning Actions:**
- **If Stage 2 has 8 hazards (target 25):** Add 17 hazards (spike pads, steam vents, etc.)
- **If Stage 4 safe zones average 15 studs (target 10):** Remove or relocate some hazards to create spacing
- **If Stage 5 exhaustion factor is 12s (target 6s):** Tighten hazards (reduce distance between objects)

**Success Criteria:**
- [ ] Hazard density increases smoothly (no stage jumps from 5 to 10 hazards/100)
- [ ] Safe zones shrink gradually (no stage suddenly removes all breathing room)
- [ ] Players report feeling pressure but not overwhelmed

---

### 3.2 Guard Chase Balance

**Objective:** Ensure guards provide appropriate challenge without feeling unfair or impossible to evade

#### **A. Guard Movement Speed & Catchability**

**Speed Parameters:**

| Guard Type | Movement Speed | Player Sprint Speed | Ratio | Catchability |
|-----------|----------------|-------------------|-------|--------------|
| **Standard** | 85% of player | 100% baseline | 0.85 | Beatable (skilled players escape) |
| **Elite** (Stage 5-6) | 110% of player | 100% baseline | 1.10 | Dangerous (must use environment) |

**Testing Procedure:**
1. Spawn guard on flat surface with no obstacles
2. Have player sprint in straight line away from guard
3. Measure time for guard to close distance (start 20 studs apart)
4. Repeat 5 times; calculate average catch time

**Expected Results:**
- **Standard Guard:** Catch player in 15-20 seconds on open ground
- **Elite Guard:** Catch player in 10-12 seconds on open ground
- **In Stage:** Skilled players should escape 60% of chases; casual players ~30%

**Tuning Actions:**
- **If Standard Guard catches player in 12s (too fast):** Reduce movement speed to 80%
- **If Elite Guard catches in 15s (too slow):** Increase to 115%
- **If players escape 80% of chases (too easy):** Improve guard pathfinding or increase elite guard count

**Success Criteria:**
- [ ] Standard guards feel catchable but threatening
- [ ] Elite guards feel dangerous but not impossible to escape
- [ ] Chase success rate: Standard ~40%, Elite ~60% (bias toward guards)
- [ ] Players don't report feeling cheated by guard speed

---

#### **B. Guard Detection & Aggression**

**Detection Range:**
- **Detection Radius:** 60 studs from guard to any player
- **Activation:** Guard transitions from patrol to chase within 1 second of detection
- **Re-engagement:** If player escapes guard LOS for >5 seconds, guard returns to patrol

**Testing Procedure:**
1. Spawn guard and player 70 studs apart (outside range)
2. Move player closer; log exact distance when guard detects
3. Repeat 10 times; verify consistent ~60 stud detection
4. Test line-of-sight: can guard detect player behind walls? (should be NO)
5. Escape and hide; measure re-engagement time (should reset patrol)

**Success Criteria:**
- [ ] Detection range is exactly 60 studs (±2 studs)
- [ ] Guards cannot detect through walls/solid obstacles
- [ ] Re-engagement timeout is 5-6 seconds (players can truly escape)
- [ ] No false positives (guard never chases non-existent player)

---

#### **C. Multiple Guard Coordination**

**Guard Spawning Logic:**
- **Stage 1-2:** 2 guards (scattered)
- **Stage 3:** 3 guards (one per checkpoint zone)
- **Stage 4-5:** 4 guards (positioned at chokepoints)
- **Stage 6:** Elite guards (faster, smarter)

**Coordination Testing:**
1. Spawn 3-4 guards in Stage 3
2. Have player attempt to evade all simultaneously
3. Log which guards successfully tag the player
4. Measure if guards "help" each other (one guard drives player toward another)
5. Test if guards ever block each other or collide

**Expectations:**
- Guards should NOT coordinate perfectly (silly vibe)
- Guards should NOT block each other (should pathfind around)
- Sometimes a guard accidentally helps another (comedy)

**Success Criteria:**
- [ ] Multiple guards create pressure but aren't perfectly synchronized
- [ ] No guard-to-guard collisions or blocking
- [ ] 2-guard team catches player ~35% of time (coordinated effort)
- [ ] 4-guard team catches player ~50% of time (tough but escapable)

---

### 3.3 Boss DPS Calculations & Phase Tuning

**Objective:** Ensure Tim Drive is challenging but winnable; phases are distinct and fair

#### **A. Tim Drive Health & Phase Gates**

**Health Pool:**

| Phase | Health | Expected Duration | Hit Requirement |
|-------|--------|------------------|-----------------|
| **Phase 1** | 100 HP | 2 minutes (no direct damage) | Destroy 3 desks (proxy damage) |
| **Phase 2** | 150 HP | 2-2.5 minutes | Land 5 parkour hits (direct damage) |
| **Phase 3** | 50 HP | 1.5-2 minutes | Land 3 final hits (direct damage) |

**Phase Gates:**
- Phase 1 → Phase 2: Happens automatically after 2 minutes OR all 3 desks destroyed (whichever first)
- Phase 2 → Phase 3: Happens after 5 parkour hits successfully landed
- Victory: Tim defeated after 3 final hits in Phase 3

**Testing Procedure:**
1. Fight Tim solo, speedrun-style (minimize damage taken, maximize hits)
2. Measure time to complete each phase
3. Count hits required to progress (should match above table)
4. Repeat fight 5 times; average results
5. Compare to expected duration

**Expected Results:**
- **Phase 1:** 1:45-2:15 (most time spent finding/destroying desks)
- **Phase 2:** 1:50-2:40 (parkour hits require positioning and timing)
- **Phase 3:** 1:30-2:00 (frantic, enemy spawn adds pressure)
- **Total Boss Time:** 5-6 minutes for experienced player

**Tuning Actions:**
- **If Phase 1 takes 3+ minutes:** Reduce desk health or hide them better (currently too hidden)
- **If Phase 2 takes <1 minute:** Reduce parkour hit count from 5 to 4 OR increase Tim's evasiveness
- **If Phase 3 is over 2:30:** Reduce final hit requirement from 3 to 2

**Success Criteria:**
- [ ] Total boss encounter lasts 5-7 minutes (challenging but not exhausting)
- [ ] Each phase feels distinct and has unique mechanic (desk destruction → parkour → survival)
- [ ] No phase is trivially easy (each requires some skill/strategy)

---

#### **B. Tim Drive Attack Patterns & Hitbox Accuracy**

**Phase 1 Attacks:**

| Attack | Cooldown | Projectile Speed | Damage | Dodgeability |
|--------|----------|------------------|--------|--------------|
| **Filing Cabinet** | 2.5s | Slow (10 studs/s) | 1 HP | Very easy (lots of warning) |
| **Paper Wall** | 3s | N/A (stationary) | 0 (blocking only) | Easy (see coming, plan route) |
| **Guard Summon** | 4s | N/A | N/A | Medium (fight guards normally) |

**Phase 2 Attacks:**

| Attack | Cooldown | Speed | Damage | Dodgeability |
|--------|----------|-------|--------|--------------|
| **Laser Printer** | 2s | Fast (20 studs/s) | 1 HP | Medium (visible projectile) |
| **Conveyor Trap** | 3s | N/A (floor) | Push effect | Hard (forces repositioning) |
| **Desk Slam** | 2.5s | N/A (telegraphed) | 1 HP | Medium (clear animation before hit) |

**Phase 3 Attacks:**
- **Combines all previous attacks** in rapid succession with 0.5s cooldowns
- **Guard waves:** 2 waves of 3 guards each

**Attack Pattern Verification:**
1. Fight Tim 10 times, tracking each attack type
2. Verify cooldown timings (use frame counter)
3. Measure projectile speeds (distance per frame)
4. Test hitbox accuracy (use dev tools to visualize hitboxes)
5. Count damage taken per phase (should be 2-5 hits max)

**Hitbox Accuracy Testing:**
- Create a test scenario where attack is guaranteed to hit
- Stand still; let attack land
- Verify damage is applied (no "ghost hits")
- Repeat with player moving; verify collision detection works mid-motion
- Test edge cases: player at edge of hitbox, rapid movement, lag

**Success Criteria:**
- [ ] Attacks follow expected cooldown patterns (±0.2s variance acceptable)
- [ ] Projectiles travel at expected speeds
- [ ] Hitboxes are accurate (no "hit me through walls" or "miss at point-blank")
- [ ] Player can avoid attacks with good positioning (not unavoidable)
- [ ] Phase difficulty scales smoothly (Phase 3 noticeably harder than Phase 2)

---

#### **C. Boss Difficulty Scaling & Retry Balance**

**Retry Adjustment (Post-Defeat):**

| Retry Count | Tim Health | Attack Speed | Guard Count | Difficulty |
|-------------|-----------|--------------|-------------|-----------|
| 1st attempt | 100% | 1x | Base | Baseline |
| 2nd attempt | 100% | 1.1x | Base | +10% attack speed |
| 3rd attempt | 100% | 1.2x | Base+1 | +20% attack speed, 1 extra guard |
| 4th+ attempts | 100% | 1.3x | Base+2 | +30% attack speed, 2 extra guards |

**Scaling Rationale:**
- Don't increase Tim's health (frustrating)
- Do increase attack speed and guard count (makes it harder to turtle, encourages skill improvement)
- Cap at 4th attempt (prevent infinite escalation if player is truly stuck)

**Testing Procedure:**
1. Fight Tim, intentionally lose a few times
2. Log attack cooldowns and guard count on each retry
3. Verify adjustments match table above
4. Measure if difficulty increase is noticeable but fair
5. Verify players who improve can beat him on retry (difficulty increase isn't punishing)

**Success Criteria:**
- [ ] Retry adjustments are visible but not punishing
- [ ] No retry should be mechanically impossible (always winnable with skill)
- [ ] Players should feel incentivized to improve, not frustrated

---

### 3.4 Balance Testing Metrics Summary

**Difficulty Curve Validation:**

| Metric | Stage 1 | Stage 2 | Stage 3 | Stage 4 | Stage 5 |
|--------|---------|---------|---------|---------|---------|
| Avg Pass Rate | 85% | 70% | 55% | 45% | 35% |
| Platform Gap Avg | 7 studs | 9 studs | 11 studs | 12 studs | 13 studs |
| Hazard Density | 3.75 | 5.5 | 8.0 | 10.0 | 11.7 |
| Safe Zone Avg | 30 studs | 20 studs | 15 studs | 10 studs | 8 studs |
| Playtime (avg) | 4 min | 5 min | 6 min | 7 min | 8 min |

**Testing Checklist:**
- [ ] All platform gaps measured and classified
- [ ] Timed obstacle windows calculated and tested
- [ ] Hazard density verified per stage
- [ ] Guard speed and detection verified
- [ ] Multi-guard coordination tested
- [ ] Tim Drive health pools and phase gates tested
- [ ] Boss attack patterns and hitboxes verified
- [ ] Difficulty scaling on retry verified
- [ ] No artificial difficulty spikes between stages
- [ ] Player feedback collected (not too hard, not too easy)

---

## PART 4: ACCESSIBILITY REVIEW

### 4.1 Colorblind Mode

**Objective:** Ensure all hazards are identifiable by colorblind players (not relying on color alone)

#### **Current Design Issues:**

| Hazard | Color | Symbol | Issue |
|--------|-------|--------|-------|
| **Laser Grid** | Neon green | Thin lines | ❌ Hard for Protanopia (red-blind) |
| **Electric Floor** | Electric blue | Arcing lines | ❌ Hard for Deuteranopia (green-blind) |
| **Spikes** | Bright red | Pointed shape | ❌ Hard for Tritanopia (blue-blind) |
| **Steam Vent** | White/transparent | Animated particles | ✓ OK (shape + animation) |
| **Rolling Boulder** | Brown/tan | Large sphere | ✓ OK (shape + size) |

#### **Colorblind-Friendly Redesign:**

**Strategy:** Add symbolic patterns and shapes to all hazards

| Hazard | Base Color | Symbol | Pattern | Result |
|--------|-----------|--------|---------|--------|
| **Laser Grid** | Green | Grid lines | Diagonal hatching + grid | Identifiable by all |
| **Electric Floor** | Blue | Arc/spark lines | Radiating pattern + sparks | Identifiable by all |
| **Spikes** | Red | Triangle points | Pointed spikes + texture | Identifiable by all |
| **Toxic Puddle** | Purple | Ripples | Circular waves + glow | Identifiable by all |
| **Platform Edge** | Gray/metal | Raised edge | 3D beveled edge | Identifiable by all |

**Implementation:**
1. Add hatching/pattern overlays to all colored hazards
2. Enhance particle effects to make hazards "feel" different (not just look different)
3. Add sound cues (optional but helpful)
4. Test with colorblind simulator tool (ChromaCheck, Color Blindness Simulator)

#### **Colorblind Mode: Gameplay Testing**

**Test Procedure:**
1. Enable colorblind mode (convert visuals to simulate color blindness)
2. Play through Stage 1 and Stage 4 (hazard-heavy)
3. Rate identifiability of each hazard type: Easy (1s), Moderate (2s), Hard (3s+)
4. Repeat for all three types:
   - Protanopia (Red-blind): ~1% of men
   - Deuteranopia (Green-blind): ~1% of men
   - Tritanopia (Blue-blind): ~0.001%, very rare

**Success Criteria:**
- [ ] All hazards identifiable within 1 second (recognition time)
- [ ] No hazard requires color differentiation as only identifier
- [ ] Each hazard has unique shape, pattern, or animation
- [ ] Colorblind players report comfortable gameplay experience

---

### 4.2 Motion Sensitivity / Vestibular Accommodations

**Objective:** Allow players with motion sickness or vestibular disorders to play safely

**Vestibular Disorder Facts:**
- Affects ~35-50% of adult population to some degree
- Symptoms: dizziness, nausea, balance issues triggered by:
  - Camera motion (especially quick pans)
  - Spinning/rotating visuals
  - Parallax scrolling
  - Screen shake

#### **Motion Sensitivity Settings:**

| Setting | Default | Sensitivity Mode | Effect |
|---------|---------|------------------|--------|
| **Camera Motion** | On | Off | Camera stays fixed on player (no panning) |
| **Screen Shake** | On (100%) | Off (0%) | Boss attacks don't shake screen |
| **Spin Effects** | On | Off | No rotating obstacles visible; replaced with static alternatives |
| **Parallax Depth** | On | Off | Background layers are flat (no depth perception) |
| **Bloom/Motion Blur** | On (100%) | Low (30%) | Reduce visual noise and motion blur |
| **Flash Intensity** | Normal | Low | Explosions and effects are less intense |
| **Field of View (FOV)** | 90° | 110° | Wider FOV reduces motion sickness |

#### **Implementation:**

**Spin Obstacles Alternative:**
- **Default:** Spinning bar obstacle rotates visibly
- **Motion Sensitivity ON:** Bar is static; represents "spinning" via animation (not visible rotation)
- Result: Player understands obstacle is spinning without experiencing vestibular trigger

**Camera Settings:**
- **Default:** Camera follows player with slight delay (cinematic feel)
- **Motion Sensitivity ON:** Camera locked to player (no relative motion)
- Result: Player movement doesn't cause camera pan, reducing motion sickness

**Screen Shake:**
- **Default:** Boss attacks cause screen shake (intensity varies by attack)
- **Motion Sensitivity ON:** No screen shake; replace with visual feedback (brief flash, damage indicator)
- Result: Same feedback without vestibular trigger

#### **Testing Procedure:**

1. **Playtest with vestibular-sensitive testers** (recruit from accessibility community)
2. **Measure session duration:** Track how long players can play before needing a break
   - Goal: >20 minutes without dizziness report
3. **Test each motion sensitivity setting:** Verify they work independently
4. **Measure completion rates:** Players with motion sensitivity should achieve comparable completion rates to others
5. **Collect feedback:** Ask specifically about dizziness, nausea, eye strain

**Success Criteria:**
- [ ] Vestibular-sensitive players report comfortable 20+ min sessions
- [ ] No player reports increased dizziness with motion sensitivity ON
- [ ] Motion sensitivity settings are toggle-able (can switch mid-game)
- [ ] Performance not impacted by motion sensitivity options
- [ ] Tutorial explains available settings on first launch

---

### 4.3 Deaf / Hard-of-Hearing (HoH) Accessibility

**Objective:** Ensure all audio cues have visual equivalents; no info is audio-only

#### **Current Audio Cues:**

| Sound | Purpose | Current | Visual Alternative |
|-------|---------|---------|-------------------|
| **Guard Alert Beep** | Guard detected player | Distinct beep | ✓ Need visual indicator |
| **Checkpoint Ding** | Reached checkpoint | Satisfying ding | ✓ Visual flash + text |
| **Hazard Hum** | Laser/electric active | Low hum | ✓ Particle effect visible |
| **Boss Laugh** | Tim talking/attacking | Evil laugh | ✓ Animation + text dialogue |
| **Splash Sound** | Hit hazard | Splash noise | ✓ Knockback + damage indicator |
| **Music** | Background atmosphere | Looping music | ✓ Primarily cosmetic (not info) |
| **Voice Lines** | Characters speaking | Lab jargon quotes | ✓ Subtitles required |

#### **Deaf/HoH Implementation:**

**1. Subtitles & Captions**
- All dialogue must have subtitles
- Format: `[Speaker Name]: "Dialogue text"`
- Example: `[Dr. Tim]: "I AM THE CLOUD!"`
- Placement: Bottom center, readable against any background
- Size: 16-18pt minimum

**2. Visual Indicators**
- **Guard Alert:** Red indicator on screen edge + on-screen text "Guard Spotted!"
- **Checkpoint:** Large visual flash + "+1 Checkpoint" notification
- **Hazard Activation:** Particle effect intensifies + subtle screen border glow
- **Boss Attack:** Large attack preview (red zone indicator) + direction arrow
- **Damage Taken:** Screen flash (color-coded) + damage indicator shows "-1 HP"

**3. Haptic Feedback (Optional)**
- Controller vibration for: guard detection, checkpoint reached, damage taken
- Vibration pattern varies by event (buzz for alert, pulse for damage)
- Helpful for players who can't see/hear but have tactile awareness

#### **Testing Procedure:**

1. **Silent playthrough:** Play entire game with sound OFF
2. Verify all critical information is still understandable
3. Check subtitle accuracy (no typos, proper speaker names)
4. Test readability: subtitles legible against all backgrounds
5. Verify visual indicators are noticeable (not too subtle)
6. Collect feedback from HoH testers

**Subtitle Testing Checklist:**
- [ ] All dialogue has subtitles (100% coverage)
- [ ] Subtitles are readable (16pt+, high contrast)
- [ ] Speaker names clearly identified
- [ ] Subtitle placement doesn't obscure hazards
- [ ] Special sounds noted (e.g., "[BEEP]", "[CRASH]") in subtitles

**Visual Indicator Testing:**
- [ ] Guard detection is clear and immediate
- [ ] Checkpoint reached is satisfying without sound
- [ ] Hazards are identifiable visually without audio cues
- [ ] Boss attacks have clear warning (not surprising)
- [ ] Damage taken is obvious (visual feedback)

**Success Criteria:**
- [ ] HoH players report understanding all game events
- [ ] Completion rates for HoH players match hearing players
- [ ] No critical information is audio-only
- [ ] Subtitles are accurate and clear

---

### 4.4 Additional Accessibility Checks

#### **Motor / Dexterity**

| Issue | Solution |
|-------|----------|
| Button mashing required | Implement hold-to-jump instead of mash |
| Requires fast reflexes | Offer "Easier" difficulty (longer windows, slower guards) |
| Complex button combos | Single-button alternative for core actions (if feasible) |

#### **Cognitive / Reading**

| Issue | Solution |
|-------|----------|
| Complex instructions | Tutorial uses videos + text (not text-only) |
| Overwhelming UI | Simplify HUD; hide non-essential info |
| New player confusion | In-game hints popup at key moments |

#### **Visual / Sight**

| Issue | Solution |
|-------|----------|
| Low vision | High contrast mode; enlarge UI elements |
| Colorblind | Patterns + symbols (addressed in 4.1) |
| Screen reader support | Not feasible for fast-paced game, but document anyway |

---

### 4.5 Accessibility Testing Summary

**Checklist:**

| Feature | Status | Notes |
|---------|--------|-------|
| Colorblind mode | 🔲 | Patterns added to all hazards |
| Motion sensitivity settings | 🔲 | Camera, screen shake, spin effects all toggle-able |
| Subtitles/Captions | 🔲 | 100% dialogue coverage required |
| Visual indicators (no audio dependency) | 🔲 | Guard alert, checkpoint, damage, hazards |
| HoH playtesting | 🔲 | 2+ HoH testers play through game |
| Colorblind playtesting | 🔲 | Test all 3 types (Prot, Deut, Trit) |
| Motion-sensitive playtesting | 🔲 | 2+ vestibular-sensitive testers |

**Expected Timeline:** 1-2 weeks (concurrent with other testing)

---

## PART 5: KPI TARGETS & PROGRESSION METRICS

### 5.1 Session Metrics

**Objective:** Define success criteria for player engagement and fun factor

#### **A. Average Session Duration**

**Target Definition:**
- **Session:** Continuous gameplay from launch until exit
- **Duration:** Total playtime from start to finish
- **Success Threshold:** 15-20 minutes (one full playthrough per session)

**Breakdown by Experience:**

| Player Type | Avg Session | Expected Behavior |
|-------------|-------------|-------------------|
| **First-time** | 8-12 min | Completes 2-3 stages; gets stuck or frustrated |
| **Casual** | 15-20 min | Completes stages 1-4 or boss attempt |
| **Dedicated** | 25-35 min | Full completion (all 7 stages + boss) |
| **Speedrunner** | 8-12 min | Optimized run, minimal errors |

**Measurement:**
- Timestamp game start and end for every player session
- Calculate duration per player
- Aggregate by player type (first-time vs. returning)
- Track over time (should increase as players improve)

**Target Metrics (1 Month Post-Launch):**
- Median session length: 18 minutes
- 75th percentile: 28 minutes
- 25th percentile: 10 minutes

**Red Flags:**
- Median <12 minutes (players leaving too quickly, likely stuck or frustrated)
- Median >40 minutes (possible stat anomaly; investigate if true)

---

#### **B. Completion Rate**

**Metrics:**

| Milestone | Target | Reasoning |
|-----------|--------|-----------|
| **Stage 1 Completion** | 95% | Tutorial stage; almost everyone should finish |
| **Stage 2 Completion** | 85% | Difficulty ramps; some players drop off |
| **Stage 3 Completion** | 70% | Mid-difficulty; challenging for casuals |
| **Stage 4 Completion** | 50% | Hard stage; intended challenge point |
| **Stage 5+ Completion** | 25% | Expert-only; optional |
| **Boss Completion** | 40% | Final challenge; not everyone completes |

**Dropoff Analysis:**
- If Stage 2 completion drops to 70% (target 85%): Stage 2 might be too hard; check obstacle timings
- If Boss completion is 15% (target 40%): Boss might be too hard or tedious; check health pools and attack patterns

**Measurement:**
- Track reach percentage: `% players who reached Stage X`
- Calculate completion rate: `(Players who finished Stage X) / (Players who started Stage X)`

**Expected Completion Curve:**
```
100% ┤ ▓
 90% ┤ ▓▓░
 80% ┤ ▓▓▓░
 70% ┤ ▓▓▓▓░
 60% ┤ ▓▓▓▓░░
 50% ┤ ▓▓▓▓░░░
 40% ┤ ▓▓▓▓░░░░
 30% ┤ ▓▓▓▓░░░░░
 20% ┤ ▓▓▓▓░░░░░░
     └─────────────────
      S1 S2 S3 S4 S5 Boss
```

---

#### **C. Difficulty Distribution (Player Felt Difficulty)**

**Survey-based Metric:**
After game completion (or exit), ask: "How difficult did this game feel?"
- 1 = Too Easy
- 3 = Just Right
- 5 = Too Hard

**Target Distribution:**

| Rating | Target % | Notes |
|--------|----------|-------|
| **1-2 (Too Easy)** | 15% | Some players find it easy; OK |
| **3 (Just Right)** | 70% | Majority should feel appropriately challenged |
| **4-5 (Too Hard)** | 15% | Some players find it hard; expected |

**Measurement:**
- Popup survey on exit screen: "How did the difficulty feel?"
- Track responses by player type (first-timer vs. returning)
- If first-timers say "too hard" (>30%), difficulty progression is broken

**Tuning Actions:**
- If "Just Right" <60%: Rebalance obstacles (likely too hard or too easy)
- If first-timers report "Too Hard" >40%: Stage 1-2 is too punishing; ease difficulty
- If "Too Easy" >25%: Game might be too casual; tighten mid-stage challenges

---

### 5.2 Retention Metrics

**Objective:** Players should want to play again (and again)

#### **A. Daily / Weekly / Monthly Active Users (DAU/WAU/MAU)**

**Definition:**
- **DAU:** Unique players who launched game at least once in a calendar day
- **WAU:** Unique players active in the past 7 days
- **MAU:** Unique players active in the past 30 days

**Target Metrics (Roblox Game, 500 Peak Concurrent):**

| Timeframe | Target | Notes |
|-----------|--------|-------|
| **DAU** | 300-400 (60-80% of PCU) | Daily active base |
| **D1 Retention** | 40% | 40% of new players return next day |
| **D7 Retention** | 15% | 15% play again by day 7 |
| **D30 Retention** | 8% | 8% are still playing after 30 days |

**Healthy Benchmark:**
- **Good:** D7 retention >20%, D30 retention >10%
- **Okay:** D7 retention 15-20%, D30 retention 5-10%
- **Poor:** D7 retention <15%, D30 retention <5%

**Measurement:**
- Track unique player IDs daily
- Calculate retention cohorts: cohort of players on Day 1, measure % still active on Day N

**Example Cohort Analysis:**
```
Cohort May 5 (Day 1 launch):
  500 players start game
  Day 2: 200 return (40% D1 retention)
  Day 3: 150 return (30%)
  Day 4: 120 return (24%)
  Day 7: 75 return (15% D7 retention)
  Day 14: 45 return (9%)
  Day 30: 40 return (8% D30 retention)
```

**Red Flags & Actions:**
- **If D1 retention <30%:** Game first impression is bad; check tutorial, Stage 1 difficulty
- **If D7 retention <10%:** Game lacks replayability; consider leaderboards, cosmetics, seasonal challenges
- **If D30 retention <5%:** Long-term engagement is broken; might need content updates or balance fixes

---

#### **B. Repeat Completion Rate**

**Definition:**
- % of players who complete the game more than once
- Indicates desire for replay value

**Target:**
- **Week 1:** 30% of completers play again
- **Month 1:** 50% of completers play again
- **Month 3:** 65% of completers have multiple completions

**Measurement:**
- Track completion events per player ID
- Calculate: `(Players with 2+ completions) / (Total players who completed once)`

**Interpretation:**
- High repeat rate = players love the game (good sign for long-term retention)
- Low repeat rate = one-and-done experience (needs replayability features like leaderboards, cosmetics, speedrun challenges)

---

#### **C. Average Session Gap (Return Interval)**

**Definition:**
- Days between player's last session and next session
- Shorter gap = healthier engagement

**Target:**
- **Casual players:** Return every 3-7 days
- **Dedicated players:** Return daily or every other day
- **Spenders:** Return more frequently (cosmetics encourage regular play)

**Measurement:**
- For each player, calculate gap between Session 1 and Session 2, Session 2 and Session 3, etc.
- Average gaps per player
- Track over time (should decrease as game improves and players get invested)

---

### 5.3 Monetization & Revenue Metrics

**Objective:** Cosmetics and battle pass provide nice-to-have value without mandatory spending

#### **A. Conversion Rate (% Players Who Spend)**

**Definition:**
- `(Players who bought cosmetics or pass) / (Total active players)`

**Target:** 8-12% conversion
- Roblox baseline: 5-15%
- Cosmetic-heavy games: 8-12% typical

**Measurement:**
- Track purchase events
- Calculate: `Spenders / DAU`
- Track over time

**Example:**
```
Week 1: 300 DAU, 24 spenders = 8% conversion ✓
Week 2: 350 DAU, 35 spenders = 10% conversion ✓
Week 3: 250 DAU, 15 spenders = 6% conversion ⚠ (investigate why fewer buyers)
```

---

#### **B. Average Revenue Per Paying User (ARPPU)**

**Definition:**
- Total revenue / number of paying players

**Target:** $3-5 per spender
- Implies: 8% conversion × $4 ARPPU = $0.32 ARPU (revenue per active player)

**Measurement:**
- Sum all Robux spent
- Divide by number of unique spenders
- Track by cosmetic category (hats vs. trails vs. battle passes)

**Example:**
```
Week 1:
  Total Revenue: $96 Robux
  Spenders: 24
  ARPPU: $4.00 ✓

Week 2:
  Total Revenue: $140
  Spenders: 35
  ARPPU: $4.00 ✓
```

---

#### **C. Whale/Spender Distribution**

**Definition:**
- Revenue concentration: Do 10% of spenders generate 50% of revenue?

**Target Distribution:**
- **Whales (top 10% spenders):** Generate 40-50% of revenue
- **Mid-tier (next 30%):** Generate 40% of revenue
- **Low-tier (remaining 60%):** Generate 10% of revenue

**Healthy Sign:**
- Revenue is NOT concentrated in <5% of players (indicates exploitative monetization)
- Most players who spend do so moderately ($2-10)

---

### 5.4 KPI Dashboard Template

**Track These Metrics Monthly:**

| Metric | Target | Week 1 | Week 2 | Week 3 | Week 4 | Status |
|--------|--------|--------|--------|--------|--------|--------|
| **DAU** | 300-400 | 450 | 380 | 320 | 280 | 🟡 Declining |
| **D1 Retention** | 40% | 42% | 38% | 35% | 32% | 🟡 Declining |
| **D7 Retention** | 15% | 16% | 14% | 12% | TBD | 🟡 Monitor |
| **Completion Rate (Boss)** | 40% | 38% | 41% | 42% | TBD | 🟢 On target |
| **Session Duration** | 18 min | 19 min | 18 min | 17 min | TBD | 🟢 On target |
| **Conversion Rate** | 8-12% | 10% | 9% | 8% | 7% | 🟡 Below target |
| **ARPPU** | $3-5 | $4.20 | $4.10 | $3.90 | TBD | 🟢 On target |

**Actions if Metrics Miss:**
- **Low DAU or declining retention:** Game may be too hard, or players are bored. Investigate Stage difficulty, boss tuning, or add leaderboards for replayability.
- **Low completion:** Difficulty spike somewhere. Review completion rates per stage to identify problem area.
- **Low conversion:** Cosmetics may not be appealing. A/B test cosmetic designs or pricing.

---

## PART 6: QA TESTING TIMELINE & RESOURCE ALLOCATION

### 6.1 3-Week Testing Schedule

**Week 1: Infrastructure & Baseline**
- [ ] Set up stress testing environment (clients, server, network sim)
- [ ] Run Scenario 1 (baseline) 3x
- [ ] Run Scenario 2 (high latency) 3x
- [ ] Document baseline metrics
- [ ] Begin exploit checklist (wall clips, infinite jumps)

**Week 2: Edge Cases & Balance**
- [ ] Run Scenario 3 (packet loss) 3x
- [ ] Run Scenario 4 (asymmetric lag) 3x
- [ ] Complete exploit detection (60/160 test cases)
- [ ] Begin obstacle tuning (measure gaps, timings, hazard density)
- [ ] Begin guard AI testing (speed, detection, coordination)

**Week 3: Boss & Accessibility**
- [ ] Run Scenario 5 (disconnect/rejoin) 3x
- [ ] Run Scenario 6 (full playthrough) 5x
- [ ] Complete exploit detection (160/160 test cases)
- [ ] Finalize balance metrics (boss health, phase gates, attack patterns)
- [ ] Colorblind mode testing
- [ ] Motion sensitivity testing
- [ ] Deaf/HoH subtitle and visual indicator testing

**Week 4 (Post-Launch): Monitoring & Tuning**
- [ ] Monitor KPI metrics daily
- [ ] Collect player feedback (difficulty surveys)
- [ ] Identify and fix critical bugs
- [ ] Apply balance hotfixes based on telemetry
- [ ] Monitor retention and adjust if needed

---

### 6.2 QA Team Roles

**Team Composition (4-6 testers):**

| Role | Responsibilities | Skills Needed |
|------|------------------|---------------|
| **QA Lead** | Oversee testing, track progress, report to dev team | Project management, organization |
| **Multiplayer Specialist** | Stress testing, network scenarios, desync detection | Networking knowledge, attention to detail |
| **Balance Tester** | Obstacle tuning, guard AI, boss DPS calculations | Spreadsheet analysis, pattern recognition |
| **Accessibility Auditor** | Colorblind, motion sensitivity, deaf/HoH testing | Empathy, accessibility knowledge, tester recruitment |
| **Exploit Finder** | Attempt exploits, find edge cases, report with repro steps | Curiosity, adversarial mindset, documentation |
| **General Tester** | Full playthroughs, feedback, quality assurance | Attention to detail, player perspective |

---

### 6.3 Testing Deliverables

**Pre-Launch (Final Report):**
1. ✅ Multiplayer stress test results (all 6 scenarios documented)
2. ✅ Exploit detection report (160 test cases, 0 critical exploits remaining)
3. ✅ Balance metrics report (difficulty curve verified, KPI targets set)
4. ✅ Accessibility compliance report (colorblind, motion, deaf/HoH tested)
5. ✅ Known issues list (any remaining minor issues documented)
6. ✅ Recommended day-1 patches (if critical issues found)

**Post-Launch (Weekly):**
1. KPI metrics dashboard
2. Player feedback summary
3. Bug report prioritization
4. Balance adjustment recommendations
5. Content roadmap adjustments

---

## CONCLUSION

This comprehensive QA and balance testing strategy ensures **Scientist Run** launches as a stable, fair, and accessible game. By systematically testing multiplayer stability, identifying exploits, balancing difficulty, and supporting accessibility, we maximize player satisfaction and long-term engagement.

**Key Success Factors:**
- ✅ Zero game-breaking multiplayer desync bugs
- ✅ Zero major exploits
- ✅ Smooth difficulty curve (no jarring spikes)
- ✅ Welcoming to all player types (colorblind, motion-sensitive, deaf/HoH)
- ✅ Target KPIs achieved within 30 days post-launch

**Launch Readiness Checklist:**
- [ ] All multiplayer scenarios tested and logged
- [ ] Exploit detection complete (0 critical issues)
- [ ] Balance metrics verified and locked
- [ ] Accessibility features implemented and tested
- [ ] KPI targets defined and dashboards ready
- [ ] Team trained on monitoring post-launch
- [ ] Day-1 hotfix plan in place (if needed)

---

**Document Status:** Ready for QA Team Implementation  
**Next Steps:** Onboard QA team, provision testing environment, begin Week 1 testing  
**Review Date:** May 22, 2026 (pre-launch review)

---

*Document prepared for Scientist Run development. Version 1.0 | May 5, 2026*
