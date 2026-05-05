# Scientist Run — Game Design Document

**Title:** Scientist Run  
**Platform:** Roblox  
**Genre:** Multiplayer Parkour, Race, Cooperative Mayhem  
**Target Audience:** Ages 8+  
**Game Style:** Silly, fast-paced, arcade-inspired  
**Version:** 1.0  
**Date:** May 2026

---

## 1. Game Overview

### 1.1 Concept
**Scientist Run** is a chaotic multiplayer parkour game set in a sprawling science lab gone haywire. Players take on the role of escaped lab experiments who must navigate through a series of escalating obstacle courses while evading pursuing security guards—all while racing toward freedom. The twist: the final confrontation isn't with some faceless AI, but with **Tim Drive**, the lab's quirky antagonist and unexpected final boss.

The game embraces silliness and cooperative chaos. Success requires both individual skill and team coordination. Friendly rivalry and mayhem are the core pillars of fun.

### 1.2 Core Loop
1. **Sprint & Escape:** Players enter a stage and immediately face pursuing guards
2. **Navigate Obstacles:** Parkour through platforms, jumps, slides, and environmental hazards
3. **Collect Power-ups:** Grab boosts, temporary invulnerability, or defensive items
4. **Reach Checkpoints:** Progress through escalating difficulty zones
5. **Final Sprint & Boss:** Survive the last gauntlet and face Tim Drive
6. **Victory/Retry:** Win as a team or respawn and try again

### 1.3 Unique Selling Points
- **Silly narrative** with quirky characters and absurd obstacles
- **True cooperative multiplayer** where team cohesion matters
- **Escalating difficulty curve** that keeps pace fresh across 5-7 stages
- **Boss encounter** that breaks formula with personality and unpredictability
- **Accessible to newcomers** but rewarding for skilled parkour players

---

## 2. Core Mechanics

### 2.1 Player Movement & Parkour

**Core Actions:**
- **Run/Sprint:** Standard directional movement with momentum-based physics
- **Jump:** Context-sensitive, with jump height scaling based on input timing (tap vs. hold)
- **Wall Run:** Detect vertical surfaces; allow brief wall-running to reach elevated platforms
- **Slide:** Press crouch mid-run to slide under low obstacles; maintains momentum
- **Grab/Climb:** Auto-detect ledges and climbable surfaces; allow 2-3 second hang before falling
- **Dash:** Limited-use directional dash (3 charges per stage, resets at checkpoints)

**Physics Feel:**
- Momentum-driven movement (players glide slightly after jumping)
- Slight air control (45% directional influence mid-air)
- Friction ramp on landing (brief slowdown before returning to full speed)
- Encourages flow and rhythm; punishes sudden direction changes

### 2.2 Obstacles & Environmental Hazards

**Obstacle Types:**
- **Moving Platforms:** Timed platforms that move in predictable arcs; require rhythm
- **Spinning Bars:** Rotator obstacles requiring precise timing and wall-runs to bypass
- **Pit Traps:** Strategic gaps requiring jumps or dashes; some have hazards (spikes, electric floors)
- **Laser Fields:** Timed laser grids that open/close; dodge or dash through
- **Swinging Pendulums:** Obstacles that swing in arcs; timing and positioning essential
- **Rolling Boulders:** Roblox physics objects that chase players (silly, non-lethal; knock players back)
- **Conveyor Belts:** Push players toward hazards; require counter-movement or jumping
- **Ice/Slippery Floors:** Reduced friction; encourages momentum play and risky slides

**Hazard Mechanics:**
- Contact with hazards (spikes, lasers, electric floors) removes 1 health
- Players spawn with 3 health; can collect health pickups
- Falling off the level respawns at the last checkpoint
- No instant kills—penalties are time-based (respawn delay) or momentum-based (knockback)

### 2.3 Guard AI & Pursuit Mechanics

**Guard Behavior:**
- **Detection Range:** Guards activate within 60 studs of any player
- **Chase State:** Once aware, guards pursue with increasing urgency
- **Pathfinding:** Use Roblox pathfinding to navigate platforms and obstacles (simplified; not pixel-perfect)
- **Patrol:** When idle, guards follow set patrol routes or stand at strategic bottlenecks
- **Group Behavior:** Up to 4 guards per stage; they don't perfectly coordinate (silly factor)

**Guard Mechanics:**
- Guards move at 85% of player sprint speed (always catchable by skilled players)
- Tagging a player doesn't end the game; it applies a temporary stun (2 seconds) and resets position
- Guards sometimes fail jumps or get stuck on obstacles (intentional, for comedy)
- Final stage has "Elite Guards" with 110% movement speed and better pathing

**Multiplayer Dynamics:**
- Guards target the player furthest ahead (to catch leaders and bunch the group)
- When one player is tagged, guards briefly distract to nearby players (1.5 second window to escape)
- Reaching a checkpoint de-aggros all guards briefly (3 second safety window)

### 2.4 Multiplayer Synchronization

**Network Architecture:**
- Server authority for obstacle state and timing (lasers, platforms, boulder spawns)
- Client-side prediction for player movement (with server validation)
- Guard positions replicated from server every 0.1 seconds

**Cooperative Mechanics:**
- **Group Spawning:** All players spawn together; no one gets left behind
- **Checkpoint Sync:** Reaching a checkpoint requires at least 1 player to cross the threshold
- **Mutual Hazards:** Some obstacles only open/close when multiple players interact with switches
- **Momentum Passing:** Skilled players can lead weaker players through tight sequences (show-and-learn)

**Lag Tolerance:**
- Client-side position snapshots with server reconciliation
- Slight rewind tolerance (0.5 seconds) for edge cases
- Respawns are server-authoritative to prevent exploitation

---

## 3. Level Design

### 3.1 Stage Structure

**5-7 Stages, Escalating Difficulty**

#### **Stage 1: Lab Hallways (Intro, 2-3 minutes)**
- **Setting:** Clean, brightly lit science facility corridors
- **Obstacles:** Basic platforms, low walls, simple jumps
- **Guards:** 2 slow guards; non-aggressive
- **Goal:** Get players comfortable with parkour controls
- **Checkpoints:** 2 (early, mid-stage)
- **Difficulty:** ⭐ (very easy)

#### **Stage 2: Experiment Chamber (2-3 minutes)**
- **Setting:** Large chamber with chemistry equipment; colorful (silliness rising)
- **Obstacles:** Moving platforms, gaps, rolling boulder (first hazard)
- **Guards:** 3 guards; more persistent
- **New Mechanic:** Wall-running introduced via necessity
- **Checkpoints:** 2
- **Difficulty:** ⭐⭐ (easy-moderate)

#### **Stage 3: The Vent Maze (3-4 minutes)**
- **Setting:** Industrial ventilation system; tight, interconnected
- **Obstacles:** Narrow pipes, spinning bars, conveyor belts pushing toward edges
- **Guards:** 3 guards; some guard positions force clever routing
- **New Mechanic:** Sliding and momentum essential
- **Checkpoints:** 3 (this stage is longer)
- **Difficulty:** ⭐⭐⭐ (moderate)

#### **Stage 4: Electric Garden (3-4 minutes)**
- **Setting:** Bio-lab with luminescent plants; lasers and electric hazards
- **Obstacles:** Laser fields (timed), electric floors, swinging pendulums, pit traps
- **Guards:** 4 guards; smarter pathing
- **New Mechanic:** Timing and dash management crucial
- **Checkpoints:** 3
- **Difficulty:** ⭐⭐⭐⭐ (hard)

#### **Stage 5: Gravity Labs (4-5 minutes, optional advanced stage)**
- **Setting:** Experimental gravity chamber; surreal, shifted architecture
- **Obstacles:** Inverted platforms, gravity-shifted jumps, ice floors, complex timing puzzles
- **Guards:** 3 elite guards with aggressive patterns
- **New Mechanic:** Gravity inversions affect jump physics
- **Checkpoints:** 4
- **Difficulty:** ⭐⭐⭐⭐⭐ (very hard; for dedicated players)

#### **Stage 6: The Lockdown (2-3 minutes, penultimate)**
- **Setting:** Security checkpoint; doors slamming, alarms blaring
- **Obstacles:** Slamming doors (timed), narrow passages, no checkpoints until final push
- **Guards:** Elite guards; aggressive and coordinated
- **Goal:** Tense, no-mistakes stage leading to finale
- **Checkpoints:** 1 (at start)
- **Difficulty:** ⭐⭐⭐⭐ (hard, pressure-based)

#### **Stage 7: The Tim Drive Gauntlet (5 minutes, Final Boss)**
- Detailed in Boss Mechanics section below

### 3.2 Checkpoint System

- **Checkpoint Placement:** Every 60-90 seconds of gameplay
- **Mechanic:** Crossing a glowing platform/zone triggers the checkpoint for all players
- **Effect:** Resets hazard timings, de-aggros guards, fully heals all players, resets dash charges
- **Checkpoint Count Per Stage:** 2-4, depending on stage length
- **Death Handling:** Respawns player at last checkpoint, other players continue (no full-stage restart)

### 3.3 Progression & Pacing

- **Early Stages (1-2):** Teach mechanics, low stakes, encourage exploration
- **Mid Stages (3-4):** Introduce complexity, raise difficulty smoothly
- **Late Stages (5-6):** Intense, demanding, test accumulated skills
- **Final Boss (7):** Climactic, memorable, silly, rewarding

---

## 4. Boss Mechanics: Tim Drive

### 4.1 Character & Motivation

**Who is Tim Drive?**
- Lab administrator with an inflated sense of importance
- Uses gadgets and office-themed attacks (paperwork explosions, filing cabinets, laser printers)
- Silly, comedic villain who underestimates the players
- Wears a lab coat over a ridiculous suit; speaks in corporate jargon mixed with menacing lab technician speak

### 4.2 Boss Arena

**The Executive Suite Lab Hybrid:**
- Large open chamber (80x80 studs)
- 3 destructible office desks positioned strategically
- A raised platform (Tim's throne) in the center; becomes accessible in phases 2 & 3
- Hazardous edges (electric, not insta-kill)
- Moving platforms in corners (escape routes)

### 4.3 Boss Phases (3 total, 6-7 minutes)

#### **Phase 1: The Bureaucrat (2 minutes)**
- **Tim's Position:** Stationary on throne, shielded by paperwork tornado
- **Attack Pattern:**
  - Spawns *projectile filing cabinets* (slow, telegraphed, knockback hazard)
  - Launches *sheets of paper* that form temporary walls (block movement)
  - Calls in 2 helper guards (weaker than stage guards)
- **Weakness:** Destroy 3 office desks by navigating to them
- **Mechanic:** Desks are spread around arena; destroying one reduces Tim's shield
- **Player Goal:** Avoid attacks while desk-hunting

#### **Phase 2: The Adversary (2-2.5 minutes)**
- **Trigger:** 3 desks destroyed; Tim descends from throne
- **Tim's Position:** Mobile on arena; more aggressive
- **Attack Pattern:**
  - *Laser Printer Attack:* Fires slow-moving laser blasts in cone pattern
  - *Conveyor Belt Trap:* Creates moving belt sections that push players toward edges
  - *Desk Slam:* Grabs a desk and slams it down; players must dodge or jump over
- **Weakness:** Tim briefly stumbles after each slam; window to attack with parkour hits
- **Mechanic:** Parkour skill matters—reaching elevated platforms allows "hit" melee attack
- **Player Goal:** Land 5 parkour hits while dodging attacks

#### **Phase 3: The Desperate Final Stand (1.5-2 minutes)**
- **Trigger:** 5 parkour hits landed; Tim becomes enraged
- **Attack Pattern:**
  - *Combines all previous attacks* in rapid succession
  - *Unstable Gravity Spikes:* Arena becomes increasingly hazardous
  - *Spawns waves of weak guards* (3 per wave, 2 waves)
- **Weakness:** Tim loses shield; players can land direct parkour hits
- **Finish:** Land 3 final hits to end the encounter
- **Player Goal:** Survive chaos and finish Tim

### 4.4 Victory Condition

- After final hit, Tim is launched across arena (comical ragdoll)
- Boss arena destabilizes (comedic collapse)
- Players auto-moved to exit platform; victory animation and results screen

### 4.5 Difficulty Scaling

- Tim's attack speed increases on repeat attempts
- Helper guards in Phase 1 gain +10% movement speed per retry
- Phase 3 triggers with slightly more health after 1st attempt

---

## 5. Art Direction

### 5.1 Visual Style

**Overall Aesthetic:** Cartoony, exaggerated, science-themed

**Color Palette:**
- **Primary:** Bright cyan, neon green, electric purple (lab equipment vibes)
- **Secondary:** Clean white, chrome gray (corporate office meets lab)
- **Accent:** Lime, hot pink, electric blue (hazards and interactive elements)
- **Background:** Soft blues and purples (gives depth without distraction)

**Character Design:**
- Players: Simple humanoid shapes with exaggerated proportions (big heads, small bodies)
- Customization: Hat and torso color swaps (free cosmetics)
- Guards: Slightly menacing but goofy; oversized helmets, comically small eyes
- Tim Drive: Tall, thin, greasy-haired admin with an oversized tie and lab coat

### 5.2 Environmental Design

**Materials & Textures:**
- **Lab Equipment:** Metallic, glowing, intricate (but not detailed enough to break performance)
- **Floors:** Sleek tile, with grid patterns to show scale
- **Hazards:** Exaggerated, obvious (spikes glow, lasers are neon, electricity arcs visibly)
- **Obstacles:** Bright, fun shapes (rolling boulders are cartoonishly round, platforms are block-like)

**Lighting:**
- Bright ambient lighting (no dark corners that hide obstacles)
- Volumetric fog for atmosphere (optional, performance-gated)
- Dynamic lighting on hazards (lasers glow, electricity pulses)

### 5.3 UI & Readability

- **HUD Elements:** Health bar (top left), team status (top center), dash charges (top right)
- **Clarity:** Clear, bold fonts; color-coded elements (red = danger, green = safe, blue = interactive)
- **Feedback:** Screen shake on boss attacks, visual/audio cue on hazard collision, confetti on checkpoint
- **Accessibility:** High-contrast options; subtitles for audio cues

---

## 6. Monetization

### 6.1 Revenue Model

**Free-to-Play with Cosmetics & Passes**

### 6.2 Cosmetics (Non-Pay-to-Win)

**Character Customization:**
- Hat packs (scientific, silly, themed) — 150 Robux each
- Torso color packs — 75 Robux each
- Trail effects (glow, sparkle) — 200 Robux each

**Expected Price:** Most players buy 2-3 cosmetics for ~$5-10 lifetime investment

### 6.3 Battle Pass (Seasonal)

- **Cost:** 400 Robux (~$5) per season (30 days)
- **Rewards:** 15 tier progression with cosmetics, emotes, badges
- **Frequency:** New season every 4 weeks
- **Estimated Revenue:** Mid-core players average 1-2 passes per month

### 6.4 Optional Boosters (Cosmetic/Social)

- **XP Boosters:** +50% XP for 1 week — 200 Robux (cosmetic stat only, no gameplay advantage)
- **Squad Tags:** Display custom team name — 300 Robux (cosmetic, shared across squad)

### 6.5 Monetization Notes

- **No Pay-to-Win:** All cosmetics are aesthetic only
- **No Ads (Initial):** Avoid ads in free tier; consider ad-opt-ins for bonus cosmetics later
- **Fair Pricing:** Aligned with Roblox standards; not exploitative

**Estimated Revenue (at 500 active concurrent players):**
- Cosmetic sales: ~$200-500/week
- Battle Pass (50% attachment): ~$400-700/week
- **Total:** ~$600-1200/week or ~$30-50k/month at scale

---

## 7. Technical Requirements

### 7.1 Platform Specifications

**Minimum:**
- Roblox Studio + Lua scripting
- Physics engine: Roblox default (Human Rig + Humanoid)
- Server capacity: 8-12 players per server instance
- Network latency: <200ms acceptable

**Recommended:**
- Modern GPU for client (volumetric fog, particle effects)
- Stable 30+ FPS on mid-range devices

### 7.2 Key Systems

- **Movement:** Custom character controller with momentum-based physics
- **AI Pathfinding:** Roblox pathfinding service with simplified logic
- **Synchronization:** Server-authoritative with client-side prediction
- **Hazard Timing:** Server-side master clock for deterministic obstacle timing

### 7.3 Performance Targets

- Load time: <10 seconds
- Target 60 FPS on high-end, 30 FPS on mid-range devices
- Network update rate: 30 Hz (guard positions, obstacle state)

---

## 8. Success Metrics & KPIs

### 8.1 Engagement Metrics

- **DAU/MAU:** Track daily and monthly active users
- **Retention:** Day 1, Day 7, Day 30 retention rates (target: 40%, 15%, 8%)
- **Session Length:** Average session duration (target: 15-20 minutes)
- **Completion Rate:** % of players reaching the boss (target: 60%+)

### 8.2 Monetization Metrics

- **ARPPU:** Average Revenue Per Paying User (target: $3-5)
- **Conversion Rate:** % of players who spend (target: 8-12%)
- **Repeat Purchase:** % of spenders who buy cosmetics twice (target: 40%+)

### 8.3 Quality Metrics

- **Crash Rate:** <1% of sessions end in crash
- **Complaint Rate:** Track forum/feedback for major issues
- **Speedrun Leaderboards:** Top completion times (engagement driver)

---

## 9. Future Roadmap (Post-Launch)

### Phase 1 (Weeks 1-4, Post-Launch)
- Bug fixes and balance patches based on player feedback
- Cosmetic cosmetics releases (themed seasonal packs)
- Leaderboard implementation (global and local)

### Phase 2 (Months 2-3)
- New boss encounter (harder variant of Tim Drive)
- Additional stage (Gravity Labs or expansion)
- Squad system (form teams, squad cosmetics)

### Phase 3 (Months 4+)
- PvP mode (competitive parkour races)
- Limited-time events (seasonal themes)
- Community cosmetics (player-designed skins)

---

## 10. Conclusion

**Scientist Run** is a fast-paced, silly multiplayer parkour game that prioritizes fun and accessibility while rewarding skilled play. The core loop is tight: escape, navigate, survive, and face the final boss. By blending cooperative mechanics with individual skill expression, the game encourages both casual play and dedicated speedrunning.

The monetization model is fair and cosmetic-focused, ensuring players feel empowered to engage without pressure to spend. With a strong launch and responsive post-launch updates, **Scientist Run** has the potential to become a beloved Roblox title with a loyal, engaged community.

---

**Document Version:** 1.0 | **Last Updated:** May 5, 2026 | **Status:** Ready for Development
