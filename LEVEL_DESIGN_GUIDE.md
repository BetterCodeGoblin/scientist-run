# Scientist Run — Level Design Guide
**Comprehensive 3D Blockout & Layout Documentation**

---

## Overview

Scientist Run is a cooperative heist-stealth game where players infiltrate a research facility to steal/sabotage a mysterious experiment. The game features vertical level design, split-based multiplayer (players can diverge and reunite), guard AI with patrol routes and sightlines, and escalating difficulty through 7 stages.

### Design Principles
- **Verticality:** Each stage has 2-3 vertical levels to enable sneaking, climbing, vents
- **Multiple Paths:** Guards, cameras, and locked routes allow alternative approaches
- **Sightline Transparency:** Players understand guard vision cones and can plan accordingly
- **Co-op Divergence:** Players can split at key points, handle objectives independently, then reunite
- **Checkpoint Flow:** 3-4 checkpoints per stage allow players to reset if caught without losing all progress

---

## Stage 1: Entrance Hall

**Difficulty:** 1/7 (Tutorial)  
**Player Count:** 1-2  
**Objectives:** Reach the main staircase, familiarize with stealth mechanics  
**Time Estimate:** 8-12 minutes

### ASCII Map (Top-Down View)

```
┌─────────────────────────────────────────────┐
│                   FLOOR 2                    │
│  [WINDOW]   [GUARD]   [CONTROL ROOM]        │
│     W                    C │                 │
│    ╱                       └─────┐           │
│   ╱         ╔═════════════╗      │           │
│  ╱   ╔════════╣ BALCONY   ║════════           │
│ ╱    ║        ║ (OVERLOOK)║      │           │
└─┼────╬────────╚═════════════╝──┬──┘──────────┘
  │    ║         MAIN ATRIUM      │
  │    ║      (2-STORY DROP)      │
┌─┼────╬────────────────────────┬─┴──┐
│ │    ║                        │    │
│ │    ╚═══════════╗    ╔══════╝    │
│ │  FRONT DESK   ║    ║ SECURITY   │
│ │  [SCANNER]    ║    ║ [CAMERA]   │
│ │               ║    ║            │
│ │      ENTRANCE ║    ║   CHECKPOINT
│ │       LOBBY   ║    ║     1 ✓    │
│ │               ║    ║            │
│ └───────────────╨────╨────────────┘
│         DOOR TO CHEMISTRY LAB →

FLOOR 1 (PLAYER START LEVEL)
```

### 3D Layout Details

**Vertical Structure:**
- **Ground Floor (Floor 1):** Entrance lobby, security checkpoint, front desk with scanner
- **Balcony (Floor 2):** Guard patrol route, control room overlook, window for escape route
- **Atrium:** 2-story drop in center (hazard, can be jumped from balcony with damage)

**Obstacle Placement:**
- Scanner at front desk (can disable with keycard or bypass left side via ductwork)
- Security camera mounted on balcony (overlooks lobby entrance)
- Guard standing in control room (Floor 2) with direct line of sight to lobby
- Locked security gate (requires keycard or circuit breaker)
- File cabinets blocking direct routes

**Guard Patrol Route:**
1. Control room → balcony (scan lobby below)
2. Balcony → staircase → front desk area
3. Front desk → loop back up stairs to control room
- **Cycle time:** 45 seconds
- **Sightlines:** Guard can see ~60% of lobby from balcony; full view of entry zone

**Player Path Strategy:**
- **Stealth Path:** Climb exterior wall → ductwork → bypass scanner → move through shadows
- **Direct Path:** Use guard patrol timing, sprint during blind moments to checkpoint 1
- **Alternative:** Disable circuit breaker (if found) to turn off camera, then proceed

**Checkpoints:**
1. **Checkpoint 1** (Security Gate): Players reach locked gate separating lobby from facility proper
   - Reward: Keycard OR circuit breaker hint
   - Reset: Returns to lobby entrance

**Difficulty Curve Justification:**
- Single guard with predictable pattern (teaches timing)
- Scanner is bypassable without alarm (non-lethal approach viable)
- Open sightlines teach player to understand vision cones
- No instant-death hazards (atrium drop damages but doesn't kill)

**Co-op Mechanics:**
- **Split Option 1:** One player disables scanner, other waits for guard
- **Split Option 2:** Players can reunite at checkpoint 1 before proceeding
- Communication: Guard announcements hint at player presence but don't auto-alert

**Vertical Gameplay:**
- Wall climb up to balcony (if skilled)
- Ductwork shortcut (risk/reward)
- Rooftop window escape (future use)

---

## Stage 2: Chemistry Lab

**Difficulty:** 2/7 (Patrol Introduction)  
**Player Count:** 1-2  
**Objectives:** Acquire chemical sample, don't trigger sprinkler system  
**Time Estimate:** 12-15 minutes

### ASCII Map (Top-Down View)

```
┌──────────────────────────────────────────────┐
│            FLOOR 2 (MEZZANINE)               │
│  [OFFICE]  [OBSERVATION]  [STORAGE]          │
│    O          ■ CAMERA ■       S             │
│    │          └─────────┘      │             │
│    └──────────────────────────┘              │
│         ╔═══════════════════╗               │
│         ║  GUARD CATWALK    ║               │
│         ║    (OVERLOOK)     ║               │
│         ╚═══════════════════╝               │
└──────────────────────────────────────────────┘
         VIEWING WINDOWS (SHATTER = ALERT)

┌──────────────────────────────────────────────┐
│           FLOOR 1 (MAIN LAB)                 │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │ COUNTER  │FUME HOOD│        ANALYSIS   │  │
│  │ [SAMPLE] │(ACTIVE) │     STATION       │  │
│  │ [DESK]   │ H₂SO₄   │      [*GOAL*]     │  │
│  │ WORKBENCH          │                    │  │
│  │ ↓Checkpoint 2      │                    │  │
│  ├────────────────────┼────────────────────┤  │
│  │ STORAGE SHELVES    │  CLEANING SUPPLIES │  │
│  │ (FLAMMABLE BOXES)  │  [GAS CANS]        │  │
│  │                    │                    │  │
│  └────────────────────┴────────────────────┘  │
│                                               │
│  [SPRINKLER SYSTEM PANEL] ← Hackable        │
│       (CENTER CEILING)                      │
│                                               │
│  EXIT → (LOCKED, requires code)            │
│                                              │
└──────────────────────────────────────────────┘

FLOOR 0 (SUBLEVEL - HAZARD ZONE)
  ┌─────────────────────────────────────────┐
  │ DRAINAGE PIT (TOXIC ACID RUNOFF)        │
  │ [PIPE MAZE] (Can be traversed for      │
  │  shortcuts but 5 sec = 10 DMG/sec)      │
  │ EMERGENCY EXIT (Sealed, can open)      │
  └─────────────────────────────────────────┘
```

### 3D Layout Details

**Vertical Structure:**
- **Floor 2 (Mezzanine):** Office, observation room, storage, guard catwalk with camera
- **Floor 1 (Main Lab):** Workbenches, fume hoods, analysis station (goal), chemical storage
- **Floor 0 (Sublevel):** Toxic drainage pit with pipe maze shortcut

**Obstacle Placement:**
- **Fume hood** (active, releases toxic gas every 8 seconds) — hazard that damages players who enter
- **Flammable boxes** in storage (knocked over → fire cascade → sprinkler alarm)
- **Sprinkler system** (if triggered, floods lab and alerts guards across facility)
- **Gas cans** near exit (flammable, can be used as distraction or for sabotage route)
- **Locked exit door** (requires 4-digit code or security override)
- **Observation camera** on mezzanine (360° view of lab floor)
- **Viewing windows** (shatter = alert; can be blocked with paper/paint)

**Guard Patrol Route:**
1. Guard A: Catwalk → office → observation room (watching lab below) → back to catwalk
2. Guard B (if multiplayer spawns): Enters lab via side door every 90 seconds, sweeps lab perimeter
- **Cycle time:** 60 seconds (Guard A), 90 seconds (Guard B)
- **Sightlines:** Guard A has full view of lab from catwalk; Guard B has close-range patrol

**Player Path Strategy:**
- **Stealth Path:** Disable camera → sneak to goal → hide during Guard B sweep → exit
- **Distraction Path:** Trigger fume hood sequence (wait for safe window) → move while gas evacuates → grab sample
- **Hazard Shortcut:** Navigate toxic pipes (Floor 0) to bypass main lab entirely (risky but fast)
- **Sabotage Path:** Open gas cans → create fire hazard → guards investigate → slip out

**Checkpoints:**
1. **Checkpoint 2 (Lab Entrance):** Players breach the lab itself
   - Reward: Sample location revealed, guard patrol pattern unlocked
2. **Checkpoint 2.5 (After Goal Grab):** Sample in hand, now must exit safely
   - Reset: Returns to lab entrance but keeps "sample acquired" flag

**Difficulty Curve Justification:**
- Introduces environmental hazards (fume hood, acid pit)
- Two guard routes encourage timing mastery
- Goal is accessible but guarded (teaches risk assessment)
- Multiple solutions (stealth, distraction, sabotage) allow player agency
- Sprinkler system escalates consequences (learning curve)

**Co-op Mechanics:**
- **Split Path 1:** One player disables camera (office), other times guard B sweep
- **Split Path 2:** One grabs sample while other creates distraction (fume hood)
- **Convergence:** Both must reunite at exit to open locked door (requires two keycards OR one code)
- **Dynamic Guard Spawning:** If players split, second guard may appear earlier

**Vertical Gameplay:**
- Climb shelving to reach upper catwalk (risky but bypasses floor patrol)
- Jump across fume hoods (precise timing, avoids toxic gas)
- Pipe maze shortcut (vertical descent to Floor 0, horizontal traverse, climb back up)
- Window jump to adjacent building (if shattered; loud but enables escape)

---

## Stage 3: Machine Room

**Difficulty:** 3/7 (Machinery Hazards + Multiple Guards)  
**Player Count:** 2 (Highly encouraged)  
**Objectives:** Disable central generator, acquire power control codes  
**Time Estimate:** 14-18 minutes

### ASCII Map (Top-Down View)

```
┌─────────────────────────────────────────────────────┐
│               FLOOR 3 (CONTROL CATWALK)             │
│  ╔══════════════════════════════════════════════╗   │
│  ║  [OFFICE] [CONTROL PANEL] [GUARD STATION]   ║   │
│  ║    O         C              ⊙ GUARD        ║   │
│  ║                             (STATIONARY)    ║   │
│  ║         ╔═══════════════════╗               ║   │
│  ║         ║  OBSERVATION PIT  ║               ║   │
│  ║         ║  (WATCHES FLOOR2) ║               ║   │
│  ║         ╚═══════════════════╝               ║   │
│  └─────────────────────────────────────────────┘   │
│            REINFORCED GLASS BARRIER                 │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│          FLOOR 2 (MAIN MACHINERY FLOOR)             │
│                                                     │
│  ┌──────────────────────────────────────────────┐  │
│  │ HEAVY MACHINERY SECTION                      │  │
│  │ ╭─────────────────────────────────────────╮  │  │
│  │ │ [TURBINE 1] ⚙️  [TURBINE 2] ⚙️ [T3] ⚙️  │  │  │
│  │ │  (SPINNING - LETHAL BLADES)             │  │  │
│  │ │  [FURNACE] 🔥 [STEAM VENTS] 💨         │  │  │
│  │ │  (EXTREME HEAT, STEAM JETS)             │  │  │
│  │ │ ╔═════════════════════════════════════╗ │  │  │
│  │ │ ║ CENTRAL GENERATOR [PRIMARY GOAL]    ║ │  │  │
│  │ │ ║ ■□□ (3 circuit breakers to disable) ║ │  │  │
│  │ │ ╚═════════════════════════════════════╝ │  │  │
│  │ │ [COOLING SYSTEM] │ [POWER CONDUITS]     │  │  │
│  │ ╰─────────────────────────────────────────╯  │  │
│  └──────────────────────────────────────────────┘  │
│                    ▲                                │
│         GUARD PATROL LOOP (PERIMETER)              │
│         [GUARD A ↑] [GUARD B ↓]                   │
│                                                    │
│  Checkpoint 3 ✓ (ENTRY POINT)                    │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│        FLOOR 1 (SUBLEVEL - COOLANT PIPES)          │
│                                                     │
│  [COOLANT PUMP] ◯  [RESERVE TANK] □               │
│  (HIGH PRESSURE)   (TOXIC BRINE)                   │
│                                                     │
│  {PIPE NETWORK - Can be used to bypass            │
│   machinery but pressurized water = damage}        │
│                                                    │
│  [VALVE CONTROL] (Shuts down furnace)             │
└─────────────────────────────────────────────────────┘
```

### 3D Layout Details

**Vertical Structure:**
- **Floor 3 (Control Catwalk):** Office, control panel, guard station with reinforced glass barrier
- **Floor 2 (Main Machinery):** Heavy turbines, furnace, steam vents, central generator (goal), guard patrol
- **Floor 1 (Sublevel):** Coolant system, pressure pumps, toxic brine tank, valve controls

**Obstacle Placement:**
- **Spinning Turbines** (Turbine 1-3): Lethal blades rotating at 3000 RPM — instant death if touched
- **Furnace** (active): Radiates extreme heat; proximity > 3 seconds = burn damage (5 HP/sec)
- **Steam Vents**: Release pressurized steam every 12 seconds, knockback effect, brief blindness
- **Central Generator**: Three circuit breakers must be disabled simultaneously (requires both players OR perfect timing)
- **Power Conduits**: Electrified cables; touching = 15 damage, brief stun (teaches avoidance)
- **Coolant Pumps** (Sublevel): Pressurized jets, knocks players back, can be diverted for shortcuts
- **Guard Station** (Floor 3): Reinforced glass prevents shots but allows guards to call reinforcements

**Guard Patrol Route:**
1. **Guard A** (Clockwise): Enters Floor 2 → patrols around turbines (left side) → checks generator area → exits via upper stairwell
2. **Guard B** (Counter-clockwise): Enters Floor 2 → patrols right side (coolant access) → crosses to generator → exits opposite stairwell
3. **Guard C** (Stationary): Floor 3 control station, monitors Floor 2 via cameras and observation pit
- **Cycle time:** 90 seconds per guard (staggered start)
- **Sightlines:** Guards A & B have partial view (machinery blocks LOS), Guard C has full overhead view
- **Alert Radius:** If machinery triggered (turbines spin up, furnace flares), all guards know player location

**Player Path Strategy:**
- **Synchronization Path** (Multiplayer Required): Player 1 disables breaker 1 (left), Player 2 disables breaker 2 (right) simultaneously, both retreat to safety, Player 1 disables breaker 3 (center) during guard changeover
- **Timing Path** (Single Player or Patient Coop): Wait for guard A/B to pass, disable all breakers in sequence before next patrol cycle
- **Distraction Path** (Advanced): Trigger furnace overload (heat alarm) → guards investigate → player disables generator unguarded
- **Sublevel Bypass** (Risky): Navigate coolant pipes (Floor 1) to reach generator from below, bypass main floor guards entirely

**Checkpoints:**
1. **Checkpoint 3 (Machine Room Entry):** Players enter the main floor
   - Reward: Machinery hazard indicators revealed, guard count displayed
2. **Checkpoint 3.5 (Generator Breaker 1 Disabled):** First circuit breaker down
   - Penalty: Alert level increases; guards patrol faster
3. **Checkpoint 3.75 (All Breakers Disabled):** Generator shuts down
   - Reward: Facility-wide power failure (alarm but guards temporarily disoriented)
   - Next stage unlocked

**Difficulty Curve Justification:**
- Machinery hazards are **undodgeable** (players must plan around them, not through them)
- Guard patrol is **coordinated** (breaking line of sight requires both guards to pass)
- Goal requires **cooperation** (two breakers simultaneously reward teamwork, punish selfishness)
- Escalation is **clear** (each disabled breaker increases alert level, teaching resource management)
- Multiple solutions encourage **different playstyles** (speed runners, stealth experts, distractors)

**Co-op Mechanics:**
- **Mandatory Split:** Players must diverge (left vs. right) to disable breakers simultaneously
- **Communication Mechanic:** Callouts ("Guard A entering left corridor," "Steam vent in 5 sec")
- **Emergency Convergence:** If one player is spotted, other can create distraction, reunite at generator
- **Timing Puzzle:** Breakers must be hit within 3-second window (teaches precision co-op)

**Vertical Gameplay:**
- Climb machinery (risky but fast)
- Swing on overhead cables (between turbines)
- Drop to Floor 1 (coolant pipes) for alternate route
- Use steam vent knockback strategically (launch player to upper ledge)

---

## Stage 4: Biology Lab

**Difficulty:** 4/7 (Biohazard Threats + Alarm Systems)  
**Player Count:** 1-2  
**Objectives:** Isolate viral sample, neutralize containment protocol  
**Time Estimate:** 16-20 minutes

### ASCII Map (Top-Down View)

```
┌────────────────────────────────────────────────────┐
│            FLOOR 2 (RESEARCH OFFICES)              │
│  ┌──────────────────────────────────────────────┐  │
│  │ [DIRECTOR'S OFFICE]  [LAB MANAGER]  [SECURE] │  │
│  │    D                    M              SAFE  │  │
│  │ (KEYCARD ACCESS)    (FILES)           (2-FACTOR)
│  │                                               │  │
│  │ ╔══════════════════════════════════════════╗  │  │
│  │ ║  OBSERVATION DOME  (WATCHES LAB BELOW)  ║  │  │
│  │ ║  [GUARD POST] ⊙                         ║  │  │
│  │ ╚══════════════════════════════════════════╝  │  │
│  └──────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────┐
│         FLOOR 1 (MAIN BIOHAZARD LAB)               │
│                                                    │
│  CONTAINMENT PODS:                                │
│  ┌──────────────────────────────────────────────┐ │
│  │ CHAMBER 1  │ CHAMBER 2  │ CHAMBER 3  │       │ │
│  │ [BACTERIA] │ [VIRUS] ✓  │ [FUNGUS]   │ AIRLOCK
│  │  (Dormant) │ *[GOAL]*   │ (Dormant)  │       │ │
│  │            │ (ACITVE)   │            │       │ │
│  │ GLASS ISOLATION PODS                 │       │ │
│  │ (Shatter = Biohazard Release = Alarm)│       │ │
│  │ (Can be disabled via control panel)   │       │ │
│  │                                      │       │ │
│  │ [BIOMETRIC SCANNER] [ALARM PANEL]    │       │ │
│  │ (Requires fingerprint)    (Disable)  │       │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  SAMPLE STORAGE:                                  │
│  ┌──────────────────────────────────────────────┐ │
│  │ [CRYOGENIC FREEZER] [BACKUP SAMPLES]        │ │
│  │ ◯                    ◯                       │ │
│  │ (WHERE VIRUS KEPT)  (Decoys?)               │ │
│  │                                              │ │
│  │ [SECURITY CAMERA] ■■■ (Multi-angle)        │ │
│  │ [MOTION SENSOR] (Detects fast movement)     │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Checkpoint 4 ✓ (LAB ENTRANCE)                   │
└────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────┐
│      FLOOR 0 (SUBLEVEL - VENTILATION/DECON)       │
│                                                    │
│  [DECONTAMINATION SHOWER] (Can override)         │
│  [EMERGENCY EXHAUST DUCT] (Loud but safe exit)   │
│  [HAZMAT SUITS] (Pickup → Biohazard immunity)    │
│  [WASTE DISPOSAL] (Can dump evidence)            │
│                                                    │
└────────────────────────────────────────────────────┘
```

### 3D Layout Details

**Vertical Structure:**
- **Floor 2 (Research Offices):** Director's office, lab manager area, secure safe, observation dome with guard post
- **Floor 1 (Main Lab):** Containment chambers (bacteria, virus, fungus), cryogenic storage, security systems
- **Floor 0 (Sublevel):** Decontamination, emergency exhaust, hazmat suit pickup, waste disposal

**Obstacle Placement:**
- **Isolation Chambers** (Glass Pods): Three chambers with visible samples; virus is active (glowing, pulsing)
- **Biometric Scanner**: Requires fingerprint (or hacked with IT access) to access control panel
- **Motion Sensors**: Mounted in four corners, detect fast movement (sprinting = instant alert)
- **Security Cameras**: Multi-angle coverage, blind spot near ceiling duct
- **Alarm Panel**: Centrally located, if triggered activates full facility lockdown
- **Cryogenic Freezer**: Where real sample stored; locked with electronic latch
- **Backup Samples**: Decoys designed to confuse players (destroying them triggers secondary alarm)

**Guard Patrol Route:**
1. **Guard A** (Stationary): Observation dome, watches entire lab via multiple monitors
2. **Guard B** (Active): Enters lab every 2 minutes → sweeps left side (bacteria/fungus chambers) → checks storage → exits
3. **Guard C** (Roving): Director's office → lab manager → safe area (checks for breaches)
- **Cycle time:** 120 seconds (Guard B), variable (Guard C)
- **Sightlines:** Guard A has 360° view from observation dome; Guard B has close-range corridor patrol; Guard C focused on upper floor
- **Alarm Escalation:** If motion sensor triggered, all guards converge on lab within 30 seconds

**Player Path Strategy:**
- **Stealth Path:** Disable motion sensors via control panel → retrieve sample from cryogenic freezer → slip out via emergency duct
- **Hacker Path**: Crack biometric scanner with IT tools → unlock control panel → disable cameras → access freezer remotely
- **Decoy Path**: Deliberately break wrong sample pods → guards investigate → player slips to real sample during confusion
- **Hazmat Path**: Retrieve hazmat suit from Floor 0 → wear suit → biohazard protocols bypass motion sensors (suit movement appears safe)

**Checkpoints:**
1. **Checkpoint 4 (Lab Entrance):** Players reach main biohazard lab
   - Reward: Sample location displayed, hazmat suit location hinted
2. **Checkpoint 4.5 (Sample In Possession):** Virus sample acquired
   - Penalty: Silent alarm triggered (guards alerted but don't know location yet)
   - New Objective: Reach emergency exit before lockdown

**Difficulty Curve Justification:**
- **Environmental Threat** (biohazard) is non-violent (teaches restraint, planning)
- **Sensor-based** detection (unlike gun-wielding guards) encourages cautious movement
- **Multiple sample options** (real vs. decoy) punish reckless looting
- **Non-lethal consequences** (alarms, lockdowns) escalate stakes without insta-death
- **Hazmat Suit mechanic** rewards exploration and environmental awareness

**Co-op Mechanics:**
- **Decentralized Objectives**: One player hacks scanner while other retrieves suit
- **Distraction Play**: One player triggers decoy alarm while other grabs real sample
- **Split Timing**: Player 1 disables motion sensors (control panel), Player 2 grabs sample during 8-second window
- **Emergency Extraction**: If caught, players can split (one creates distraction, other evacuates via emergency duct)

**Vertical Gameplay:**
- Climb observation dome exterior (risky, loud, but bypasses interior guards)
- Duct crawl from sublevel to upper floor (tight spaces, safe from patrols)
- Swing across samples using ceiling pipes (flashy but hard to control)
- Drop to decontamination sublevel for emergency exit (safe but long recovery time)

---

## Stage 5: Server Farm

**Difficulty:** 5/7 (Data Security + Time Pressure)  
**Player Count:** 1-2  
**Objectives:** Corrupt primary database, establish uplink, exfiltrate data  
**Time Estimate:** 18-22 minutes

### ASCII Map (Top-Down View)

```
┌───────────────────────────────────────────────────────┐
│              FLOOR 2 (NETWORK OPS)                    │
│                                                       │
│  ╔═══════════════════════════════════════════════╗   │
│  ║ [IT SECURITY OFFICE]  [NETWORK MONITOR ROOM] ║   │
│  ║  ⊙ [GUARD] (24/7)        [MAIN CONSOLE]     ║   │
│  ║                          ■ [ALERT DISPLAY]   ║   │
│  ║                                               ║   │
│  ║  ╔═════════════════════════════════════════╗ ║   │
│  ║  ║ SECONDARY OBSERVATION                 ║ ║   │
│  ║  ║ (OVERLOOKING SERVER FLOOR)            ║ ║   │
│  ║  ╚═════════════════════════════════════════╝ ║   │
│  ║                                               ║   │
│  ╚═══════════════════════════════════════════════╝   │
│         REINFORCED STEEL CAGE (SERVER ROOM)          │
└───────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────┐
│           FLOOR 1 (SERVER FARM FLOOR)                 │
│                                                       │
│  RACK SECTION A:                                      │
│  ╔═══════════════════════════════════════════════╗   │
│  ║ ▯▯▯▯▯▯ ▯▯▯▯▯▯ ▯▯▯▯▯▯ [ROUTER] [FIREWALL] ║   │
│  ║ SERVER RACKS (48u EACH)                     ║   │
│  ║ (RED LINES = LIVE CABLES, DANGEROUS)        ║   │
│  ║ ▯▯▯▯▯▯ ▯▯▯▯▯▯ ▯▯▯▯▯▯ [DATABASE] [BACKUP]  ║   │
│  ╚═══════════════════════════════════════════════╝   │
│        ║ ║ ║ ║ ║ [CONDUIT PASSAGE] ║ ║ ║ ║ ║        │
│  ╔═══════════════════════════════════════════════╗   │
│  ║ RACK SECTION B:                              ║   │
│  ║ ▯▯▯▯▯▯ ▯▯▯▯▯▯ ▯▯▯▯▯▯ [PRIMARY DATABASE] ✓ ║   │
│  ║ SERVER RACKS (RESEARCH DIVISION)            ║   │
│  ║ ▯▯▯▯▯▯ ▯▯▯▯▯▯ ▯▯▯▯▯▯ [CORRUPTION TARGET]   ║   │
│  ║                                               ║   │
│  ║ [UPLOAD TERMINAL] ◆ (EXFILTRATE DATA)        ║   │
│  ║ [KILL SWITCH] ◇ (BLACKOUT - LOUD)            ║   │
│  ╚═══════════════════════════════════════════════╝   │
│                                                       │
│  ┌─────────────────────────────────────────────────┐ │
│  │ COOLING UNIT (VENTS STEAM EVERY 30 SEC)        │ │
│  │ [TEMPERATURE INDICATOR] (Above 80°C = Alarm)   │ │
│  │ [COOLANT INJECTION SYSTEM] (Can override)      │ │
│  └─────────────────────────────────────────────────┘ │
│                                                       │
│  Checkpoint 5 ✓ (SERVER ROOM ENTRY)                 │
└───────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────┐
│         FLOOR 0 (SUBLEVEL - CABLE RUNS)              │
│                                                       │
│  [POWER DISTRIBUTION] ◯ (Hub for all systems)       │
│  [FIBER OPTIC JUNCTION] ◯ (Can tap for data)        │
│  [BACKUP GENERATOR] ◯ (Supplies power if main cut)  │
│  [EMERGENCY DOWNLINK] (Payload exfiltration)        │
│                                                       │
│  CABLE TRAYS (Can be traversed, electrified risk)   │
│                                                       │
└───────────────────────────────────────────────────────┘
```

### 3D Layout Details

**Vertical Structure:**
- **Floor 2 (Network Operations):** IT security office (guard station), network monitor room, observation catwalk with reinforced steel cage enclosure
- **Floor 1 (Server Farm):** Dual server rack sections (A & B), primary database (goal), upload terminal, cooling units, temperature monitors
- **Floor 0 (Sublevel):** Power distribution, fiber optic junctions, backup generator, emergency downlink

**Obstacle Placement:**
- **Live Server Cables** (Red conduits between racks): Electrified; touching = 8 damage per contact, brief stun
- **Temperature Sensors**: Continuously monitor cooling system; overheat (>80°C) = facility-wide alarm
- **Cooling Vents**: Release steam bursts every 30 seconds, brief blindness and knockback
- **Primary Database** (Floor 1, Rack Section B): Target for corruption; requires USB insertion or terminal access
- **Upload Terminal** (Floor 1): Exfiltration point; 45-second upload time (vulnerable window)
- **Kill Switch** (Floor 1): Facility-wide blackout; loud alarm but disables cameras/sensors for 20 seconds
- **Backup Generator** (Floor 0): If kill switch activated, generator auto-restarts power after 20 seconds

**Guard Patrol Route:**
1. **Guard A** (Stationary, IT Security Office): Watches Floor 1 monitors 24/7, calls alerts to other guards
2. **Guard B** (Active, Floor 1): Patrols server racks left side (Section A) → checks cooling unit → returns to right side (Section B)
3. **Guard C** (Roving, Observation Catwalk): Circles overhead on catwalk, can spot players on floor below
- **Cycle time:** 75 seconds (Guard B), continuous (Guard A monitoring), 60 seconds (Guard C)
- **Sightlines:** Guard A has monitor view (can see alerts/motion); Guard B has direct LOS around racks; Guard C has bird's-eye view but blocked by rack height
- **Alert Escalation**: Temperature alarm brings all guards to floor within 20 seconds

**Player Path Strategy:**
- **Silent Corruption Path**: Navigate between racks → reach primary database → insert USB → exfiltrate via terminal (requires 45 sec exposed)
- **Distraction Path**: Deliberately trigger temperature alarm (overheat via coolant override) → guards investigate cooling unit → player corrupts database unguarded
- **Blackout Path** (Risky): Activate kill switch (loud) → 20-second darkness period → corruption + exfiltration during chaos → escape before generator restart
- **Sublevel Data Tap** (Stealth): Navigate Floor 0 cable runs → tap fiber optic junction → remote exfiltration (bypasses upload terminal entirely)

**Checkpoints:**
1. **Checkpoint 5 (Server Room Entry):** Players enter facility
   - Reward: Guard patrol patterns visible on monitors if undetected
2. **Checkpoint 5.5 (Database Corrupted):** Primary database sabotaged
   - New Objective: Exfiltrate data before facility lockdown
   - Penalty: Alert level increases; guards patrol faster
3. **Checkpoint 5.75 (Data Exfiltrated):** Payload uploaded/transmitted
   - Reward: Mission success condition active; now just escape

**Difficulty Curve Justification:**
- **Fragile Machinery** (servers, cooling) creates non-violent failure modes
- **Time Pressure** (45-second upload window) escalates tension without lethal threat
- **Multiple Failure Points** (temperature, guards, cables) teach resource planning
- **Active Monitoring** (Guard A on screens) punishes errors before physical contact
- **Strategic Choices** (distraction vs. speed vs. stealth) reward creative thinking

**Co-op Mechanics:**
- **Distributed Objectives**: One player corrupts DB while other exfiltrates data
- **Timing Puzzle**: Distraction (temperature spike) gives 30-second window; both objectives must complete in that window
- **Cable Management**: Two players can safely traverse electrified cables if coordinated (one grounds, other crosses)
- **Backup Plan**: If spotted, one player triggers kill switch (loud but buys time) while other extracts

**Vertical Gameplay:**
- Climb server racks to reach observation catwalk (avoid guard sight lines)
- Swing across hot cables using overhead conduits (risky but fast)
- Drop to sublevel for fiber optic tap (safe route but time-consuming)
- Crawl through cable trays (tight, cramped, electrification hazard)

---

## Stage 6: Testing Chamber

**Difficulty:** 6/7 (Experimental Hazards + Unpredictable Mechanics)  
**Player Count:** 2 (Strongly Recommended)  
**Objectives:** Survive experimental run, disable facility failsafe, retrieve prototype  
**Time Estimate:** 20-25 minutes

### ASCII Map (Top-Down View)

```
┌───────────────────────────────────────────────────────┐
│          FLOOR 3 (OBSERVATION TOWER)                  │
│                                                       │
│  ╔═══════════════════════════════════════════════╗   │
│  ║ [COMMAND CENTER] [CONTROL PANEL] [SCIENTIST]║   │
│  ║ ⊙ [GUARD]            ◆ [FAILSAFE SWITCH]    ║   │
│  ║ (EMERGENCY LOCKDOWN)  (TARGET to disable)    ║   │
│  ║                                               ║   │
│  ║ ╔═══════════════════════════════════════════╗║   │
│  ║ ║  OBSERVATION DOME (360° VIEW)            ║║   │
│  ║ ║  (Can see entire test chamber below)    ║║   │
│  ║ ╚═══════════════════════════════════════════╝║   │
│  ╚═══════════════════════════════════════════════╝   │
│                    ▼ TRANSPARENT FLOOR ▼            │
└───────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────┐
│         FLOOR 2 (EXPERIMENTAL CHAMBER)                │
│                                                       │
│  ╔═════════════════════════════════════════════════╗ │
│  ║                                                 ║ │
│  ║  ┌──────────────────────────────────────────┐  ║ │
│  ║  │ PLASMA ARC CORRIDOR ⚡                    │  ║ │
│  ║  │ (Arcs fire every 8 seconds, lethal)      │  ║ │
│  ║  │ ┌──────┐      ┌──────┐      ┌──────┐    │  ║ │
│  ║  │ │SAFE  │ ████ │ ARC  │ ████ │SAFE  │    │  ║ │
│  ║  │ │ZONE1 │      │ZONE  │      │ZONE2 │    │  ║ │
│  ║  │ └──────┘      └──────┘      └──────┘    │  ║ │
│  ║  └──────────────────────────────────────────┘  ║ │
│  ║         ║                ║                      ║ │
│  ║  ┌──────────────────────────────────────────┐  ║ │
│  ║  │ GRAVITY INVERSION CHAMBER 🌀             │  ║ │
│  ║  │ (Gravity inverts every 12 seconds)       │  ║ │
│  ║  │ (Falling UP can cause disorientation)    │  ║ │
│  ║  │         [PLATFORM A] [PLATFORM B]        │  ║ │
│  ║  └──────────────────────────────────────────┘  ║ │
│  ║         ║                ║                      ║ │
│  ║  ┌──────────────────────────────────────────┐  ║ │
│  ║  │ TEMPORAL DISTORTION ZONE ⏳              │  ║ │
│  ║  │ (Time dilates - slow/fast movement)      │  ║ │
│  ║  │ [PAST ECHO] [PRESENT] [FUTURE SHADOW]   │  ║ │
│  ║  │ (Paradox if touched = damage)            │  ║ │
│  ║  └──────────────────────────────────────────┘  ║ │
│  ║                                                 ║ │
│  ║  ╔═════════════════════════════════════════╗  ║ │
│  ║  ║ PROTOTYPE UNIT [GOAL] ✓                 ║  ║ │
│  ║  ║ (In center chamber, heavily guarded)    ║  ║ │
│  ║  ╚═════════════════════════════════════════╝  ║ │
│  ║                                                 ║ │
│  ║  [PANIC BUTTON] ⚠️ (Triggers test sequence)    ║ │
│  ║  [EMERGENCY OVERRIDE] (Cancels experiment)     ║ │
│  ║                                                 ║ │
│  ╚═════════════════════════════════════════════════╝ │
│                                                       │
│  Checkpoint 6 ✓ (CHAMBER ENTRY)                     │
└───────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────┐
│        FLOOR 1 (SUBLEVEL - EXPERIMENT CONTROLS)       │
│                                                       │
│  [PRIMARY POWER COUPLING] ◯ (Supply to chamber)      │
│  [FAILSAFE CIRCUIT] ◯ (Can be severed)              │
│  [EXPERIMENT LOG] ◯ (Contains shutdown codes)       │
│  [BACKUP CONTAINMENT] ◯ (Seal chamber emergency)    │
│                                                       │
│  TUNNEL SYSTEM (Narrow, cramped, safe from hazards) │
│                                                       │
└───────────────────────────────────────────────────────┘
```

### 3D Layout Details

**Vertical Structure:**
- **Floor 3 (Observation Tower):** Command center, control panel, scientist NPC, guard station, failsafe switch, observation dome with full transparency
- **Floor 2 (Experimental Chamber):** Three experimental zones (Plasma, Gravity, Temporal) with prototype at center
- **Floor 1 (Sublevel):** Power couplings, failsafe circuit, experiment logs, emergency containment controls

**Obstacle Placement:**
- **Plasma Arc Corridor**: Electrical arcs fire every 8 seconds across corridor width; lethal on contact (instant death or heavy damage)
- **Gravity Inversion Zone**: Gravity reverses every 12 seconds; players who don't adapt fall "up" into ceiling (damage, disorientation)
- **Temporal Distortion Zone**: Time moves at variable rates; players can become "out of sync" (ghosted images cause damage if touched)
- **Prototype Unit** (Center Chamber): Surrounded by force field (deactivates when failsafe disabled)
- **Panic Button**: Activates experiment sequence (tests become MORE dangerous for 60 seconds)
- **Emergency Override**: Cancels experiment (safe but loud alarm)

**Guard Patrol Route:**
1. **Guard A** (Stationary, Command Center Floor 3): Monitors all chamber data, calls alerts
2. **Guard B** (Active, Chamber Floor 2): Enters chamber → patrols plasma corridor → gravity zone → temporal zone → checks prototype → exits
3. **Guard C** (Roving, Observation Dome): Watches chamber from above, can spot intruders from overhead vantage
- **Cycle time:** 90 seconds (Guard B), continuous (Guard A monitoring), 60 seconds (Guard C)
- **Sightlines:** Guard A has sensor data (movement tracked); Guard B has direct LOS; Guard C has bird's-eye view
- **Alert Escalation**: If prototype breached, all guards converge + automated defenses activate

**Player Path Strategy:**
- **Timing Gambit Path**: Navigate each hazard zone during safe windows (8-sec plasma rhythm, 12-sec gravity cycle, temporal sync) → reach failsafe switch (Floor 3) → deactivate field → grab prototype → escape
- **Panic Button Path**: Deliberately trigger panic button (tests escalate) → guard B distracted managing hazards → Player A reaches failsafe → Player B grabs prototype during chaos
- **Sublevel Sabotage Path**: Navigate sublevel tunnels → sever failsafe circuit → field drops without alert → grab prototype → exfiltrate via tunnel system
- **Emergency Override Path** (Loud): Trigger emergency override (facility-wide alarm) → 15-second window before guards arrive → both players sprint to prototype → escape via ceiling vent

**Checkpoints:**
1. **Checkpoint 6 (Chamber Entry):** Players enter experimental chamber
   - Reward: Hazard zone timers displayed, guard patrol pattern revealed
2. **Checkpoint 6.5 (Failsafe Disabled):** Force field around prototype deactivated
   - Penalty: Guard B enters chamber immediately (accelerated patrol)
3. **Checkpoint 6.75 (Prototype Acquired):** Prototype in player possession
   - New Objective: Escape chamber alive
   - Time Limit: 60 seconds before secondary lockdown

**Difficulty Curve Justification:**
- **Unpredictable Hazards** (variable timings) punish rote memorization; rewards adaptive thinking
- **Mandatory Cooperation** (two objectives: failsafe + prototype) requires team coordination
- **Escalating Danger** (panic button increases hazard intensity) creates risk/reward decisions
- **Multiple Failure Modes** (plasma, gravity, temporal) teach hazard awareness without redundancy
- **Time Pressure** (60-sec escape window after prototype grab) escalates tension

**Co-op Mechanics:**
- **Synchronized Hazard Crossing**: Both players must cross plasma/gravity/temporal zones together (timing must align)
- **Objective Split**: Player 1 disables failsafe (Floor 3) while Player 2 navigates chamber to reach prototype
- **Backup Routes**: If Player 1 caught in hazard, Player 2 can trigger emergency override (loud but saves partner)
- **Emergency Extraction**: Both players can escape via ceiling vent if they reunite at chamber center within 60 seconds

**Vertical Gameplay:**
- Climb observation dome exterior to reach control panel (bypass guard entirely)
- Swing across plasma arcs using overhead cables (risk/reward for speed)
- Use gravity inversion strategically (jump "up" to reach upper ledges during inversion window)
- Drop to sublevel tunnels for full bypass route (time-consuming but safe from hazards)

---

## Stage 7: Tim Drive's Lair

**Difficulty:** 7/7 (Boss Stage + Climactic Finale)  
**Player Count:** 1-2  
**Objectives:** Confront Tim Drive, acquire final data core, escape facility  
**Time Estimate:** 25-30 minutes

### ASCII Map (Top-Down View)

```
┌───────────────────────────────────────────────────────┐
│           FLOOR 4 (PENTHOUSE OBSERVATORY)             │
│                                                       │
│  ╔═══════════════════════════════════════════════╗   │
│  ║                                               ║   │
│  ║  [TIM DRIVE THRONE] ◊ (FINAL BOSS)           ║   │
│  ║  ⊙ ⊙ ⊙ (ELITE GUARDS - SURROUNDING)          ║   │
│  ║                                               ║   │
│  ║  ╔═════════════════════════════════════════╗ ║   │
│  ║  ║ [DATA CORE VAULT] (FINAL OBJECTIVE) ◆   ║ ║   │
│  ║  ║ (Tim Drive's personal collection)       ║ ║   │
│  ║  ╚═════════════════════════════════════════╝ ║   │
│  ║                                               ║   │
│  ║  [PERSONAL DEFENSE ARRAY]                    ║   │
│  ║  (Automated turrets, holographic decoys)     ║   │
│  ║                                               ║   │
│  ║  ╔═════════════════════════════════════════╗ ║   │
│  ║  ║ OBSERVATION WINDOWS (360° VIEWS)        ║ ║   │
│  ║  ║ (Overlook entire facility below)        ║ ║   │
│  ║  ╚═════════════════════════════════════════╝ ║   │
│  ║                                               ║   │
│  ╚═══════════════════════════════════════════════╝   │
│                                                       │
└───────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────┐
│       FLOOR 3 (EXECUTIVE SUITE / SECURE WING)         │
│                                                       │
│  ╔═════════════════════════════════════════════════╗ │
│  ║ [BOARDROOM]  [TIM'S OFFICE]  [SERVER CLOSET]   ║ │
│  ║                                                 ║ │
│  ║  [REINFORCED VAULT DOOR] ◈ (Floor 4 Access)   ║ │
│  ║  (Requires override or key from Tim Drive)     ║ │
│  ║                                                 ║ │
│  ║  [EXECUTIVE TERMINAL] (Contains override code) ║ │
│  ║  [PERSONAL SECURITY PANEL] (Turret controls)   ║ │
│  ║                                                 ║ │
│  ║  ╔═══════════════════════════════════════════╗ ║ │
│  ║  ║ EXECUTIVE LOUNGE (OBSERVATION DOME)      ║ ║ │
│  ║  ║ (Overlooks Floor 2 below)                ║ ║ │
│  ║  ╚═══════════════════════════════════════════╝ ║ │
│  ╚═════════════════════════════════════════════════╝ │
│                                                       │
│  Checkpoint 7 ✓ (SECURE WING ENTRY)                 │
│                                                       │
└───────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────┐
│         FLOOR 2 (SURVEILLANCE CENTER)                 │
│                                                       │
│  ╔═════════════════════════════════════════════════╗ │
│  ║ [MAIN SURVEILLANCE ROOM]                       ║ │
│  ║ ║ ║ ║ ║ ║ ║ SECURITY MONITORS (360° FEED)     ║ │
│  ║ ║ ║ ║ ║ ║ ║ [ALARM JUNCTION]                  ║ │
│  ║ ║ ║ ║ ║ ║ ║ (Disable = Facility-wide override) ║ │
│  ║                                                 ║ │
│  ║ [COMMUNICATION HUB] (Radio intercept point)    ║ │
│  ║ [EMERGENCY EVACUATION TRIGGER] (Tim's escape) ║ │
│  ║                                                 ║ │
│  ║ ╔═════════════════════════════════════════╗   ║ │
│  ║ ║ COMMUNICATIONS TOWER (CAN BE JAMMED)   ║   ║ │
│  ║ ║ (Prevents Tim from calling reinforcements) ║ │
│  ║ ╚═════════════════════════════════════════╝   ║ │
│  ║                                                 ║ │
│  ║ [VAULT OVERRIDE PANEL] (Alternative access)   ║ │
│  ╚═════════════════════════════════════════════════╝ │
│                                                       │
└───────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────┐
│      FLOOR 1 (PENTHOUSE LOBBY / MAIN ATRIUM)         │
│                                                       │
│  ╔═════════════════════════════════════════════════╗ │
│  ║ [GRAND ENTRANCE]  [ELEVATOR BANK]              ║ │
│  ║ (Players must reach executive suite)           ║ │
│  ║                                                 ║ │
│  ║ [SECURITY CHECKPOINT] ⊙⊙ (Elite Guards)      ║ │
│  ║ (Tim Drive's personal security detail)         ║ │
│  ║                                                 ║ │
│  ║ [SURVEILLANCE DRONE DOCKING] (AUTO-SPAWN)      ║ │
│  ║ (New drone every 60 seconds if not hacked)    ║ │
│  ║                                                 ║ │
│  ║ [WEAPON CACHE] (For Tim Drive only)            ║ │
│  ║                                                 ║ │
│  ╚═════════════════════════════════════════════════╝ │
│                                                       │
│  Checkpoint 7.5 ✓ (PENTHOUSE LOBBY)                 │
│                                                       │
└───────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────┐
│        FLOOR 0 (SUBLEVEL - ESCAPE ROUTES)            │
│                                                       │
│  [EMERGENCY HELIPAD] (Tim's escape vehicle)         │
│  [SERVICE TUNNELS] (Alternative extraction)         │
│  [BACKUP POWER CORE] (Cuts power to security)       │
│  [HIDDEN ARMORY] (Optional weapons for players)     │
│                                                       │
│  NETWORK: Connection to elevator shaft (50-story   │
│  drop to ground level = certain death unless       │
│  parachute/glide tech equipped)                    │
│                                                       │
└───────────────────────────────────────────────────────┘
```

### 3D Layout Details

**Vertical Structure:**
- **Floor 4 (Penthouse Observatory):** Tim Drive's throne, personal defense array, data core vault (final objective), elite guards
- **Floor 3 (Executive Suite):** Boardroom, Tim's office, vault door (Floor 4 access), security panel (turret controls), executive terminal
- **Floor 2 (Surveillance Center):** Main surveillance room, alarm junction, communication hub, communications tower, vault override panel
- **Floor 1 (Penthouse Lobby):** Grand entrance, elevator bank, security checkpoint (elite guards), drone docking station, weapon cache
- **Floor 0 (Sublevel):** Emergency helipad (Tim's escape), service tunnels, backup power core, hidden armory

**Obstacle Placement:**
- **Reinforced Vault Door** (Floor 3): Blocks access to Floor 4; requires override code (from terminal) or key (from Tim Drive)
- **Personal Defense Array** (Floor 4): Automated turrets + holographic decoys; can be disabled via security panel (Floor 3)
- **Data Core Vault** (Floor 4): Tim Drive's personal data collection; locked with biometric scanner (Tim's fingerprint only)
- **Surveillance Drones** (Floor 1): Auto-spawn every 60 seconds if not disabled (can be hacked via communication hub)
- **Elite Guard Detail** (Floor 1 & 4): Three elite guards (better AI, faster reactions, coordinated tactics)
- **Elevator Bank** (Floor 1): Slow ascent (20 seconds to Floor 3); vulnerable during transit
- **Service Tunnels** (Floor 0): Safe escape route but time-consuming; leads to external extraction point

**Tim Drive (Boss) Mechanics:**
- **Health Pool:** 100 HP (higher than standard enemies)
- **Combat Style:** Ranged (uses weapon from cache); can activate turrets mid-fight
- **Weaknesses:** 
  - If security panel hacked, turrets offline (forces direct confrontation)
  - If communication hub jammed, can't call reinforcements (elite guards don't respawn)
  - If data core stolen, panics and makes mistakes (more vulnerable)
- **Dialogue:** Taunts players, reveals story beats (why he's conducting experiments, what he wants)
- **Escape Condition:** If HP drops below 25%, Tim attempts emergency evacuation (helipad on Floor 0)

**Guard Patrol Route:**
1. **Elite Guard A** (Floor 1 Checkpoint): Blocks elevator access, attacks intruders on sight
2. **Elite Guard B** (Floor 3 Boardroom): Patrols executive suite, guards vault door
3. **Elite Guard C** (Floor 4): Tim's personal bodyguard, stands beside throne
4. **Surveillance Drones** (Autonomous): Spawn at docking station, patrol facility, alert on intruders
- **Cycle time:** Varies (guards attack on sight, no patrol patterns)
- **Sightlines:** Guards have 360° LOS (no blind spots); drones have thermal imaging
- **Alert Escalation:** Any intruder sighting → all guards converge + Tim activates security systems

**Player Path Strategy:**

**Path A: Direct Assault (High Risk, High Reward)**
1. Sprint through Floor 1 security checkpoint (may require combat)
2. Ride elevator to Floor 3 (exposed but fast)
3. Fight past Floor 3 guards, reach executive terminal
4. Override vault door via terminal
5. Ascend to Floor 4, confront Tim Drive directly
6. Disable defense array (security panel) or use combat
7. Grab data core (if Tim still alive) or steal from vault after defeating him
8. Emergency helipad escape (Floor 0) or service tunnel extraction

**Path B: Stealth Infiltration (Medium Risk, Longer Duration)**
1. Hack surveillance drones at communication hub (Floor 2)
2. Use hacked drones as cover to bypass elite guards
3. Jam communications (prevents Tim calling reinforcements)
4. Hack vault override panel (Floor 2) for remote door unlock
5. Navigate to Floor 4 via ventilation/service routes (lengthy but undetected)
6. Steal data core while Tim distracted (if drones still active)
7. Escape via service tunnels before Tim realizes theft

**Path C: Sabotage & Chaos (Medium Risk, Medium Duration)**
1. Disable backup power core (Floor 0) → cuts security power
2. Guards lose tactical advantage (no turrets, limited comms)
3. Tim Drive panics, activates emergency evacuation
4. In chaos, infiltrate facility, grab data core
5. Chase Tim to helipad (optional final confrontation)
6. Secure extraction before helipad launches

**Path D: Negotiation/Interrogation (Story-Dependent)**
1. Reach Tim Drive's floor undetected
2. Initiate dialogue before combat
3. Tim reveals motivations (optional story beat)
4. Combat becomes optional (can be avoided with leverage)
5. Grab data core via dialogue choice

**Checkpoints:**
1. **Checkpoint 7 (Secure Wing Entry):** Players reach Floor 3
   - Reward: Executive terminal access revealed, vault override panel located
   - Penalty: Elite guards alerted to presence
2. **Checkpoint 7.5 (Penthouse Lobby Clear):** Players defeat/bypass lobby guards
   - New Objective: Reach Tim Drive on Floor 4
3. **Checkpoint 7.75 (Data Core Acquired):** Final objective in possession
   - New Objective: Escape facility alive
   - Time Limit: 120 seconds before facility self-destructs

**Difficulty Curve Justification (Entire Campaign Summary):**

| Stage | Mechanic Focus | Difficulty | Multiplayer Role | Learning Goal |
|-------|---|---|---|---|
| 1. Entrance Hall | Guard timing, scanner bypass | 1/7 | Optional | Stealth fundamentals |
| 2. Chemistry Lab | Environmental hazards | 2/7 | Optional | Risk assessment |
| 3. Machine Room | Coordinated guards, mandatory split | 3/7 | Encouraged | Cooperation |
| 4. Biology Lab | Sensor detection, biohazards | 4/7 | Optional | Non-lethal approach |
| 5. Server Farm | Time pressure, data exfiltration | 5/7 | Optional | Objectives under stress |
| 6. Testing Chamber | Unpredictable hazards, failsafe puzzle | 6/7 | Strongly Encouraged | Adaptive thinking |
| 7. Tim Drive's Lair | Boss encounter, multiple strategies | 7/7 | Optional | Player agency, story climax |

**Co-op Mechanics (Final Stage):**
- **Objective Split**: One player hacks communications hub (prevents reinforcements), other handles vault override
- **Combat Split**: If combat unavoidable, Player 1 engages Tim directly while Player 2 disables turrets
- **Extraction Race**: After data core grab, both players must reach helipad/tunnel extraction point within time limit
- **Emergency Sacrifice**: If one player is captured, other can trigger facility self-destruct (backup plan for escape)

**Vertical Gameplay (Final Stage):**
- Climb exterior elevator shaft (risky but bypasses interior guards)
- Use zip line from Floor 4 observatory to Floor 0 helipad (fast but exposed)
- Navigate service tunnel network (time-consuming but safe)
- Crash through windows (loud, dramatic, enables helipad jump)

---

## Overall Campaign Flow & Difficulty Curve

### Player Progression
- **Stages 1-2**: Learning stealth, hazard avoidance, basic guard patterns
- **Stages 3-4**: Introducing multiplayer cooperation, environmental complexity
- **Stages 5-6**: Time pressure, active alarm states, escalating hazard layers
- **Stage 7**: Boss encounter, player agency, multiple valid solutions

### Difficulty Scaling
- **Single Player**: Possible for all stages; requires patience and mastery
- **2-Player Co-op**: Recommended for Stages 3, 6, 7 (mandatory split mechanics); viable but challenging for others
- **Replayability**: Multiple paths per stage encourage different playstyles (speedrun, stealth purist, sabotage-focused)

### Story Beats
- **Stages 1-2**: Infiltrate facility (reconnaissance)
- **Stages 3-5**: Sabotage infrastructure (weaken defenses)
- **Stage 6**: Retrieve experimental prototype (core objective)
- **Stage 7**: Confront architect of conspiracy (Tim Drive), escape with evidence

---

## Design Principles Applied

✓ **Verticality**: Each stage has 2-3 vertical levels (enables multi-path gameplay)  
✓ **Sightlines**: Guards' vision cones are transparent to players (teach planning)  
✓ **Multiple Paths**: 3-4 valid approaches per stage (speed, stealth, sabotage, direct)  
✓ **Non-Lethal Options**: Sensors, alarms, hazards available (not just combat)  
✓ **Co-op Divergence**: Players can split and reunite (enables dynamic gameplay)  
✓ **Checkpoints**: 3-4 per stage (prevents total loss on single mistake)  
✓ **Difficulty Curve**: Clear escalation from Stage 1 → 7  
✓ **Boss Encounter**: Tim Drive is climactic, with multiple valid strategies  
✓ **Escape Mechanics**: Each stage rewards successful infiltration with extraction options  

---

**END OF LEVEL DESIGN GUIDE**

*Document Version: 1.0 (Complete)*  
*Created: May 5, 2026*  
*Deliverable Status: ✓ All 7 Stages Documented*
