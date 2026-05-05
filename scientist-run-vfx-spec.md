# Scientist Run — VFX & Particle Effects Specification

**Document Purpose:** Define visual feedback systems, particle effects, and polish for Scientist Run (Roblox)  
**Version:** 1.0  
**Date:** May 5, 2026  
**Status:** Ready for Implementation

---

## Overview

VFX in Scientist Run serve three critical functions:
1. **Player Feedback** — communicate game state and actions clearly
2. **Visual Polish** — establish tone (cartoony, silly, energetic)
3. **Hazard Communication** — make dangers obvious and readable at a glance

This document specifies all particle systems, trails, explosions, and UI effects needed for a complete, polished experience.

---

## 1. PLAYER MOVEMENT EFFECTS

These effects play when the player performs parkour actions. They enhance the sense of speed and momentum.

### 1.1 Jump Trail

**Description:** Colorful arc of particles trailing behind the player during jump ascent  
**Trigger:** Player jumps (any context: ground jump, wall jump, dash jump)  
**Duration:** 0.3 seconds after jump input  
**Visual:** 
- Particle type: Small spheres (0.1–0.3 studs diameter)
- Color: Character's signature color (Penny=blue, Magnus=purple, Beatrice=pink)
- Alpha fade: 1.0 → 0.0 over lifetime
- Spread pattern: Arc from player's feet upward and backward
- Velocity: Inherits 50% of player velocity + slight upward bias
- Count: 8–12 particles per jump

**Technical Requirements:**
- Emit particles in a 45° cone behind player
- Particle lifetime: 0.5 seconds
- Emit from HRP (humanoid root part) or feet
- Layer: Behind player geometry
- Performance: <0.5ms per jump effect

### 1.2 Slide Dust Cloud

**Description:** Low, spreading dust plume when player slides under obstacles  
**Trigger:** Player activates slide (crouch mid-run)  
**Duration:** 0.6 seconds  
**Visual:**
- Particle type: Smoky wisps (0.4–0.8 studs diameter)
- Color: Dust gray (200, 190, 180) with slight dirt tint
- Alpha fade: Rapid fade after 0.3s lifetime
- Spread pattern: Horizontal plane beneath player, spreads outward
- Velocity: Low horizontal spread (±1–2 studs/s)
- Count: 20–30 particles per slide

**Technical Requirements:**
- Emit from player's torso at ground contact
- Particle lifetime: 0.8 seconds
- Gravity effect: 0.3× normal gravity (slow fall)
- Texture: 2D noise or simple gradient
- Performance: <0.5ms per slide

### 1.3 Wall-Run Spark Streaks

**Description:** Bright sparks streaming down the wall as player runs vertically  
**Trigger:** Player is wall-running (on vertical surface for >0.2s)  
**Duration:** Continuous while wall-running  
**Visual:**
- Particle type: Streaking sparks (0.05–0.15 studs)
- Color: Cyan (100, 200, 255) or yellow (255, 200, 50)
- Alpha fade: 1.0 → 0.0 over 0.3s lifetime
- Spread pattern: Downward streaks from contact point
- Velocity: 2–4 studs/s downward
- Count: 15–20 particles per second (continuous emission)

**Technical Requirements:**
- Emit from wall contact surface
- Particle lifetime: 0.3 seconds
- Emit rate: 15–20 per second (scale with Humanoid.StateChanged)
- Texture: Simple spark or star shape
- Performance: <0.3ms while wall-running

### 1.4 Wall-Impact Spark Burst

**Description:** Explosive spark shower when player hits a wall hard  
**Trigger:** Player collides with wall at velocity >20 studs/s  
**Duration:** 0.4 seconds (one-shot burst)  
**Visual:**
- Particle type: Bright sparks (0.1–0.3 studs)
- Color: Electric blue (0, 150, 255) with white core
- Alpha fade: 1.0 → 0.0
- Spread pattern: Radial explosion from impact point
- Velocity: 8–16 studs/s outward (random directions)
- Count: 30–50 particles per impact

**Technical Requirements:**
- Spawn on collision detection (Humanoid touched signal)
- Particle lifetime: 0.4–0.6 seconds
- Gravity effect: 0.5× normal
- Randomize velocity ±40% from base direction
- Performance: <1ms per impact

---

## 2. OBSTACLE & HAZARD EFFECTS

These effects communicate danger and make hazard interactions satisfying.

### 2.1 Trap Activation Pulse

**Description:** Bright flash and particle burst when a spike trap or hazard activates  
**Trigger:** Trap enters activation state (spikes extend, laser turns on, etc.)  
**Duration:** 0.3 seconds  
**Visual:**
- Particle type: Energy bursts (0.2–0.5 studs)
- Color: Neon red (255, 50, 100) for damage traps; electric blue (0, 200, 255) for lasers
- Alpha fade: 1.0 → 0.0
- Spread pattern: Radial burst from trap center
- Velocity: 6–12 studs/s outward
- Count: 25–40 particles per activation

**Technical Requirements:**
- Emit from trap's central position
- Particle lifetime: 0.4 seconds
- Randomize direction in 360° (or along trap axis for linear hazards)
- Pair with screen shake (0.05 magnitude, 0.3s duration)
- Performance: <0.5ms per trap

### 2.2 Spike Protrusion Trails

**Description:** Metallic shrapnel trails as spikes extend from floor/walls  
**Trigger:** Spike trap begins extending  
**Duration:** 0.4 seconds (over extension animation)  
**Visual:**
- Particle type: Small metal flakes (0.05–0.15 studs)
- Color: Gray (150, 150, 150) with metallic sheen
- Alpha fade: Quick fade after 0.2s
- Spread pattern: Along spike protrusion path
- Velocity: 2–4 studs/s upward (if floor spikes) or outward (if wall)
- Count: 10–15 particles per spike

**Technical Requirements:**
- Emit along spike path during extension animation
- Particle lifetime: 0.3 seconds
- Gravity effect: 1.0× normal
- Synchronize with trap animation (not just timed)
- Performance: <0.3ms per trap type

### 2.3 Electrified Surface Arc Effects

**Description:** Crackling arcs of electricity dancing across electrified floors/hazards  
**Trigger:** Continuous on electrified surfaces (active)  
**Duration:** Continuous loop  
**Visual:**
- Particle type: Electric arcs (0.1–0.3 studs)
- Color: Bright cyan (0, 200, 255) with purple core (150, 0, 255)
- Alpha fade: Flickering (0.7–1.0 → quick 0.0)
- Spread pattern: Random arcs across hazard surface
- Velocity: Very low (0.5–1 studs/s)
- Count: 3–5 arcs per hazard surface (example: 80-stud platform = 10–15 arcs)

**Technical Requirements:**
- Emit rate: 2–4 arc starts per second per hazard unit
- Particle lifetime: 0.15–0.3 seconds (fast flicker)
- Texture: 2D noise or linear arc shape
- Synchronize with audio (electric hum/crackle)
- Randomize emission points across hazard surface
- Performance: <0.5ms for a large electrified platform

### 2.4 Fire Spread & Flame Trails

**Description:** Creeping flames and embers spreading across fire hazard zones  
**Trigger:** Fire trap is active; continues during spread animation  
**Duration:** Continuous while fire is active  
**Visual:**
- Particle type: Flame wisps (0.3–0.8 studs), embers (0.1–0.2 studs)
- Color: Flame wisps = red-orange gradient (255, 100, 50) → orange (255, 150, 0)
- Embers: yellow (255, 200, 0) → dark gray (100, 100, 100)
- Alpha fade: Rapid fade (flicker effect)
- Spread pattern: Upward spiraling from fire source; embers fall
- Velocity: Wisps = 1–3 studs/s upward; embers = 2–4 studs/s downward
- Count: Wisps = 20–30/s; embers = 10–15/s

**Technical Requirements:**
- Emit from fire source location(s)
- Particle lifetime: Wisps = 0.6–0.8s; embers = 1.0–1.5s
- Gravity: Wisps = 0.2× normal; embers = 1.0× normal
- Randomize direction ±30° from vertical (wisps)
- Layer: Rendered above floors, below players
- Performance: <1ms for active fire hazard

---

## 3. GUARD & ENEMY EFFECTS

These effects telegraph guard presence, detection, and chase states.

### 3.1 Footstep Particle Puffs

**Description:** Small dust puffs at guard footsteps, visible every 1.5 steps  
**Trigger:** Guard footstep sound/animation  
**Duration:** 0.4 seconds per step  
**Visual:**
- Particle type: Dust puffs (0.15–0.4 studs)
- Color: Gray (180, 180, 180) with slight brown tint
- Alpha fade: 1.0 → 0.0
- Spread pattern: Upward puff, spreads horizontally
- Velocity: 0.5–1.5 studs/s outward + 0.5 studs/s upward
- Count: 5–8 particles per footstep

**Technical Requirements:**
- Emit from guard's foot during animation keyframe
- Particle lifetime: 0.4 seconds
- Randomize position slightly (±0.2 studs left/right)
- Performance: <0.2ms per footstep

### 3.2 Alert Detection Shine/Flash

**Description:** Bright flash around guard's head when player is detected  
**Trigger:** Guard transitions to "Aware" state (player enters detection range)  
**Duration:** 0.5 seconds  
**Visual:**
- Particle type: Small star/shine particles (0.1–0.25 studs)
- Color: Bright yellow (255, 255, 100) with white core
- Alpha fade: 1.0 → 0.0
- Spread pattern: Radial burst from guard's head
- Velocity: 4–8 studs/s outward
- Count: 20–30 particles per detection

**Technical Requirements:**
- Emit from guard's head position (check distance to HRP)
- Particle lifetime: 0.5 seconds
- Randomize direction 360° around guard
- Pair with screen shake (0.03 magnitude, 0.2s) for player feedback
- Also play detection sound (beep/alert tone)
- Performance: <0.5ms per detection

### 3.3 Chase Indicator Aura

**Description:** Pulsing aura around guards during active chase state  
**Trigger:** Guard is chasing player (Humanoid target detected)  
**Duration:** Continuous while chasing  
**Visual:**
- Particle type: Energy aura (0.3–0.6 studs)
- Color: Red-orange (255, 100, 50) pulsing to red (255, 0, 0)
- Alpha fade: Pulse 0.5 → 1.0 → 0.5 (0.8s cycle)
- Spread pattern: Halo around guard's body
- Velocity: Mostly static, slight rotation
- Count: 8–12 aura particles in orbit

**Technical Requirements:**
- Emit in circular orbit around guard (radius ~1.5 studs)
- Particle lifetime: 1.0–1.2 seconds (cycle-based)
- Randomize orbit phase per guard
- Synchronize pulse with audio (breathing/alert sound)
- Performance: <0.3ms per chasing guard

---

## 4. BOSS FIGHT EFFECTS (Tim Drive)

### 4.1 Phase 1: Paperwork Tornado Projectiles

**Description:** Spinning paper sheets and filing cabinets emerge from Tim's shield with visual trails  
**Trigger:** Tim launches paperwork attack  
**Duration:** 0.5 seconds (projectile flight)  
**Visual:**
- Particle type: Paper flakes (0.1–0.3 studs), cabinet aura (0.4–0.8 studs)
- Color: White/cream paper (240, 240, 230); gray cabinet (120, 120, 120)
- Alpha fade: Paper fades quickly; cabinet has persistent glow (100, 150, 200)
- Spread pattern: Spiral trail behind each projectile
- Velocity: Trails follow projectile velocity
- Count: 8–12 paper flakes per cabinet; 15–20 flakes per paper spray attack

**Technical Requirements:**
- Attach particle emitter to projectile model
- Particle lifetime: 0.6 seconds
- Emit rate: 15–20 per second while projectile is in flight
- Glow intensity: Ramp up with approach (proximity-based)
- Performance: <0.8ms for 2–3 simultaneous projectiles

### 4.2 Laser Printer Blast Effects

**Description:** Bright flash and particle spray when laser fires  
**Trigger:** Tim executes laser attack  
**Duration:** 0.4 seconds (muzzle flash) + 0.3s (trail)  
**Visual:**
- Muzzle flash:
  - Particle type: Energy burst (0.2–0.4 studs)
  - Color: Bright yellow (255, 255, 100) → orange (255, 150, 0)
  - Count: 30–40 particles
  - Velocity: 8–16 studs/s radial burst
- Laser trail:
  - Particle type: Energy streak (0.15–0.3 studs)
  - Color: Cyan (0, 200, 255) with white glow
  - Velocity: Follows laser beam path
  - Count: 10–15 per beam

**Technical Requirements:**
- Muzzle emit from Tim's "printer" body part
- Laser trail emit from beam origin, scale with beam length
- Particle lifetime: Muzzle = 0.4s; trail = 0.5s
- Laser glow: Additive blend for bright appearance
- Pair with bright screen flash (0.5s duration, white overlay)
- Performance: <1.5ms per laser attack

### 4.3 Tesla Coil Burst Effects

**Description:** Cascading electrical arcs and sparks from Tim's chest coils  
**Trigger:** Tim charges/attacks using Tesla coils  
**Duration:** 0.6–1.0 seconds  
**Visual:**
- Particle type: Electric arcs (0.1–0.3 studs), energy nodes (0.2–0.4 studs)
- Color: Cyan (0, 150, 255) with purple accent (180, 0, 255)
- Alpha fade: Flickering on/off (electric effect)
- Spread pattern: Arcs radiate from chest coils in all directions
- Velocity: 4–8 studs/s outward for arcs; slow orbit for nodes
- Count: 40–60 arc particles per burst; 8–12 energy nodes

**Technical Requirements:**
- Emit from Tim's chest coil position
- Particle lifetime: 0.3–0.4 seconds (short flicker)
- Randomize arc direction 360° every frame
- Render with bloom/glow (post-process)
- Audio sync: Crackling/electrical hum
- Performance: <1.5ms per burst

### 4.4 Phase Transition Explosions

**Description:** Large, comedic explosion when Tim transitions between phases  
**Trigger:** Phase transition cutpoint (25% health, 50% health)  
**Duration:** 1.0 seconds  
**Visual:**
- Primary explosion (center):
  - Particle type: Debris/shrapnel (0.3–0.8 studs)
  - Color: Gray metal (150, 150, 150); sparks yellow/orange
  - Velocity: 15–25 studs/s radial
  - Count: 50–80 particles
  - Lifetime: 0.8–1.0 seconds
- Secondary spark burst:
  - Particle type: Electric sparks (0.1–0.2 studs)
  - Color: Yellow (255, 255, 0); cyan (0, 200, 255)
  - Velocity: 8–12 studs/s
  - Count: 30–40 particles
  - Lifetime: 0.5–0.7 seconds
- Smoke plume:
  - Particle type: Smoke wisps (0.5–1.5 studs)
  - Color: Gray (150, 150, 150) → fading
  - Velocity: 1–2 studs/s upward
  - Count: 20–30 particles
  - Lifetime: 1.2–1.5 seconds

**Technical Requirements:**
- Emit from Tim's center (HRP)
- Create 3 emitters for each effect type
- Randomize ±30% on velocity for natural chaos
- Play "explosion" sound (comical, not threatening)
- Screen shake: 0.15 magnitude, 0.5s duration
- Performance: <2.5ms per transition

### 4.5 Defeat Sequence: Ragdoll & Explosion

**Description:** Final comedic explosion as Tim falls apart  
**Trigger:** Tim reaches 0 HP (Phase 3 final hit taken)  
**Duration:** 2.0 seconds (multi-stage)  
**Stages:**
1. **Initial Explosion (0–0.4s):**
   - Particle type: Large debris (0.5–1.5 studs), sparks (0.1–0.3 studs)
   - Color: Debris = gray, sparks = yellow/orange/cyan mix
   - Velocity: 20–35 studs/s radial (very fast)
   - Count: 80–120 debris; 40–60 sparks
   - Lifetime: 0.8–1.2 seconds

2. **Secondary Spark Cascade (0.4–1.0s):**
   - Particle type: Cascading electric arcs (0.1–0.25 studs)
   - Color: Cyan (0, 200, 255) with purple (150, 0, 255)
   - Velocity: 3–6 studs/s (slower, more controlled)
   - Count: 60–90 particles (continuous emission)
   - Lifetime: 0.4–0.6 seconds

3. **Smoke & Confetti (0.6–2.0s):**
   - Smoke: Gray wisps (0.4–1.2 studs), slow upward drift
   - Confetti: Colorful shapes (0.2–0.5 studs), random rotation
   - Confetti colors: Rainbow (red, yellow, cyan, magenta, green)
   - Velocity: Confetti = 2–4 studs/s outward/downward
   - Count: Smoke = 30–40; confetti = 50–70
   - Lifetime: 1.5–2.5 seconds

**Technical Requirements:**
- Trigger all effects simultaneously from Tim's center
- Use multiple emitters for layered effect
- Screen shake: 0.25 magnitude, 0.8s duration (starts at 0.1s)
- Play comical "collapse" sound + victory chime (0.8s delay)
- Render Tim model as ragdoll (physics-enabled) with lingering effects
- Pair with visual flash (white, 0.3s) at impact
- Performance: <3.0ms for 2.0s duration

---

## 5. UI POLISH & FEEDBACK EFFECTS

### 5.1 Checkpoint Glow & Activation

**Description:** Bright glow pulse when checkpoint is crossed  
**Trigger:** Player/team reaches checkpoint zone  
**Duration:** 1.2 seconds  
**Visual:**
- Checkpoint platform glow:
  - Color: Green (0, 255, 100)
  - Glow intensity: 0 → 1.0 → 0.5 (smooth ease)
  - Spread: Radial from platform center (affects ~3-stud radius)
- Particle burst:
  - Particle type: Checkpoint sparkles (0.15–0.3 studs)
  - Color: Bright green (0, 255, 150) with white
  - Velocity: 4–8 studs/s radial
  - Count: 30–40 particles
  - Lifetime: 0.8 seconds

**Technical Requirements:**
- Glow via BrickColor or SurfaceGui with glow script
- Particle emitter on checkpoint platform
- Synchronize glow animation with audio (chime/success sound)
- Emit particles in wave pattern (bottom to top)
- Performance: <0.3ms per checkpoint

### 5.2 Level Transition Wipe Effect

**Description:** Cinematic screen wipe when moving between stages  
**Trigger:** Player progresses to next stage  
**Duration:** 1.5 seconds  
**Visual:**
- Wipe direction: Left-to-right (or top-to-bottom, configurable)
- Wipe color: Neon cyan (0, 255, 255) → stage-color transition
- Wipe speed: 1920 pixels / 1.0 second (adjustable)
- Particle trail on wipe edge:
  - Particle type: Energy streaks (0.2–0.5 studs)
  - Color: Bright cyan (0, 255, 255) → stage color
  - Velocity: Follows wipe direction
  - Count: 20–30 continuous
- Text overlay: "STAGE X" fades in at wipe midpoint

**Technical Requirements:**
- Implement via ScreenGui with Frame animation
- Particle emitter on wipe edge (animated position)
- Easing: Start slow (EaseOut), accelerate (EaseIn) midway
- Audio: Whoosh sound effect (0.5s duration)
- Performance: <1.5ms for wipe duration

### 5.3 Damage Feedback & Hit Flash

**Description:** Red screen flash + knockback visual feedback when player takes damage  
**Trigger:** Player collides with hazard or guard tag  
**Duration:** 0.3 seconds  
**Visual:**
- Screen overlay:
  - Color: Red (255, 0, 0)
  - Alpha: 0.0 → 0.4 → 0.0 (bell curve fade)
  - Covers full screen
- Particle burst (on-character):
  - Particle type: Damage sparks (0.1–0.2 studs)
  - Color: Red (255, 50, 50) with orange (255, 100, 0)
  - Velocity: 5–10 studs/s radial from player
  - Count: 20–25 particles
  - Lifetime: 0.4 seconds
- Screen shake:
  - Magnitude: 0.08 studs
  - Duration: 0.3 seconds
  - Direction: Radial from hit direction

**Technical Requirements:**
- Red overlay via ScreenGui with script fade
- Particle emitter at player center (HRP)
- Screen shake via Camera manipulation (CFrame offset)
- Audio: Damage "hit" sound (short, sharp)
- Knockback handled by Humanoid:SetStateEnabled() (separate from VFX)
- Performance: <0.5ms per damage event

### 5.4 Health Bar UI Indicators

**Description:** Visual indicators on HUD when health changes  
**Trigger:** Player takes damage or picks up health  
**Duration:** 0.5 seconds (animation)  
**Visual:**
- Health bar animation:
  - Color shift: Green (0, 255, 0) → yellow (255, 255, 0) → red (255, 0, 0)
  - Bar smoothly lerps from old to new value over 0.3s
  - Lost health shows as dark overlay (fades out)
- Damage indicator pulse:
  - Bar briefly overshoots (110% width) then returns (bounce easing)
  - Opacity pulse: 0.5 → 1.0 → 0.5
- Heal indicator:
  - Color flash: Green (0, 255, 100)
  - Sparkle particles around bar:
    - Count: 8–12 per heal
    - Color: Green, yellow
    - Lifetime: 0.4s

**Technical Requirements:**
- Health bar: ImageLabel with script-driven size/color
- Damage overlay: Separate Frame with :TweenSize() for visual effect
- Easing: EaseOut for bar movement, EaseInOut for pulse
- Performance: <0.3ms per health change

### 5.5 Boss Health Bar Effects

**Description:** Enhanced HUD element for Tim Drive boss health  
**Trigger:** Boss battle active; updates on damage  
**Duration:** Continuous (updated per hit)  
**Visual:**
- Boss health bar:
  - Background: Dark red (100, 0, 0)
  - Health fill: Red (255, 0, 0) → orange (255, 100, 0) as it depletes
  - Glow: Pulsing red halo around bar (increases with boss aggression)
  - Bar width: Full screen width (~1200 pixels)
  - Height: 30 pixels
- Phase transition indicator:
  - Vertical markers at 25% and 50% health (yellow/white lines)
  - Flash white when phase triggers
- Damage number:
  - Shows "-X" (damage amount) floating up from bar
  - Color: White (255, 255, 255) → red (255, 0, 0)
  - Duration: 0.8 seconds per number
  - Font: Bold, large (20pt+)
  - Multiple damage numbers can stack (combo effect)

**Technical Requirements:**
- Boss bar: ImageLabel sized to full width, positioned at top center
- Health lerp: Smooth transition over 0.2s per hit
- Glow: Via Frame with corner radius and blur effect (if supported)
- Damage numbers: BillboardGui positioned above bar, each fades out
- Audio sync: Damage sound plays when numbers appear
- Performance: <0.5ms per health update + <0.1ms per damage number

---

## 6. TECHNICAL IMPLEMENTATION NOTES

### 6.1 Particle System Requirements

**Roblox Particle Emitter Settings:**
- **Enabled:** Default false, toggled by script on action trigger
- **Texture:** Use custom particle textures or Roblox defaults (star, circle, spark)
- **Emission:** Variable rate based on effect (3–20 per second typical)
- **Lifetime:** 0.3–1.5 seconds depending on effect
- **Speed:** 0.5–25 studs/s (randomized per particle)
- **Acceleration:** 0–1.0 studs/s² (for gravity effects)
- **Transparency:** Animated from 0 to 1 over lifetime
- **Size:** Randomized ±20% around target size
- **Rotation:** Random 0–360° per particle (optional, for variety)
- **Drag:** 0.1–0.5 (affects air resistance)
- **VelocityInheritance:** 0.0–0.5 (inherit movement from parent object)

### 6.2 Performance Budget

**Target:** <15ms total VFX per frame (60 FPS target = ~1ms per effect)

**Budget Allocation:**
- Player movement effects (jump, slide, wall-run): 1.5ms
- Hazard effects (active): 2.0ms
- Guard effects (4 guards max): 1.5ms
- Boss effects (Phase 1–3): 3.0ms
- UI effects (HUD updates): 0.5ms
- **Headroom:** 6.5ms for unexpected effects

**Optimization Strategies:**
1. Disable emitters when off-screen (use Region3 or DistanceFromCharacter)
2. Pool particle instances (reuse emitters, don't create new ones)
3. Use Roblox's ParticleEmitter:Emit() for one-shot bursts (more efficient than continuous)
4. Limit concurrent emitters: Max 20–30 active at once
5. Use lower particle counts on mid-range devices (scale by device tier)

### 6.3 Audio Pairing

Every significant VFX should have paired audio:
- Jump/slide: Whoosh sound
- Trap activation: Beep/alarm tone
- Hazard contact: Sharp "hit" sound
- Guard detection: Alert/alarm sound
- Boss attacks: Impact sound + crackling/energy sound
- Checkpoint: Success chime
- Boss defeat: Victory fanfare

### 6.4 Accessibility Considerations

- **Color blindness:** Avoid red-only or green-only hazard indicators; pair with shape (e.g., spikes for damage, rings for safe zones)
- **Particle density:** Provide low-VFX option for players with motion sensitivity (reduce particle counts by 50%)
- **Screen shake:** Optional toggle in settings (disable for vestibular sensitivity)
- **Flash frequency:** No effects should flash >2 times per second (seizure risk)

---

## 7. IMPLEMENTATION PRIORITY

### Phase 1 (Essential)
- Jump trails
- Slide dust clouds
- Wall-impact sparks
- Trap activation pulse
- Spike trails
- Electrified surface arcs
- Footstep particles
- Alert shine
- Checkpoint glow
- Damage feedback (screen flash + particles)

### Phase 2 (Important)
- Wall-run spark streaks
- Fire spread effects
- Chase indicator aura
- Boss laser effects
- Boss Tesla coil effects
- Level transition wipe
- Health bar animations
- Damage numbers

### Phase 3 (Polish)
- Phase transition explosions
- Defeat sequence (full ragdoll + confetti)
- Boss health bar glow
- Paperwork tornado trails
- Advanced screen shake (directional)

---

## 8. EFFECT PARAMETERS (Quick Reference)

| Effect | Duration | Particle Count | Color | Key Property |
|--------|----------|-----------------|-------|--------------|
| Jump Trail | 0.3s | 8–12 | Character color | Arc pattern |
| Slide Dust | 0.6s | 20–30 | Gray | Horizontal spread |
| Wall Spark | Continuous | 15–20/s | Cyan/yellow | Downward stream |
| Impact Burst | 0.4s | 30–50 | Electric blue | Radial velocity |
| Trap Pulse | 0.3s | 25–40 | Red/blue | Sync with audio |
| Electric Arc | Continuous | Variable | Cyan/purple | Flickering effect |
| Fire Spread | Continuous | 30–45/s | Red-orange | Upward spiral |
| Footstep | 0.4s | 5–8 | Gray | Periodic (1.5s) |
| Alert Flash | 0.5s | 20–30 | Yellow | Radial burst |
| Chase Aura | Continuous | 8–12 | Red-orange | Pulsing halo |
| Laser Blast | 0.4s + trail | 30–40 | Yellow/cyan | Muzzle → beam |
| Tesla Burst | 0.6s | 40–60 | Cyan/purple | Radiating arcs |
| Phase Explode | 1.0s | 150–190 | Mixed | Multi-stage |
| Defeat Boom | 2.0s | 200+ | Rainbow | Comedy ragdoll |
| Checkpoint | 1.2s | 30–40 | Green | Radial sparkle |
| Damage Flash | 0.3s | 20–25 | Red-orange | Full-screen overlay |

---

## 9. DELIVERABLES CHECKLIST

✅ Player movement effects (jump, slide, wall-run, wall-impact)  
✅ Obstacle/hazard effects (trap activation, spikes, electricity, fire)  
✅ Guard effects (footsteps, alert, chase aura)  
✅ Boss effects (Phase 1–3: paperwork, lasers, Tesla coils, transitions, defeat)  
✅ UI polish (checkpoints, level transitions, damage feedback, health HUD, boss HUD)  
✅ Technical specs (particle system requirements, performance budget, optimization)  
✅ Audio pairing notes  
✅ Accessibility guidelines  
✅ Implementation priority (3 phases)  
✅ Quick reference table  

---

## 10. NOTES FOR DEVELOPERS

### Roblox-Specific Tips

1. **Particle Pooling:** Create 5–10 emitter instances at startup and reuse them via :Emit() rather than creating new ParticleEmitters constantly.
2. **Region3 Culling:** Disable particle effects for objects more than 100 studs from camera.
3. **ParticleEmitter.Emit():** Use for one-shot effects (bursts, impacts). More efficient than continuous emission.
4. **Debris Service:** Use `game:GetService("Debris"):AddItem(effectPart, lifetime)` to auto-clean up temporary effect parts.
5. **BillboardGui for Damage Numbers:** Render floating damage text as BillboardGui (world-space), not ScreenGui.
6. **Screen Effects:** Use Camera or ScreenGui overlays for flash/wipe effects. Avoid excessive transparency changes (can cause performance dips).
7. **Audio Volume:** Pair particle effects with sound at 0.5–0.7 volume (not too loud over gameplay audio).

### Iteration & Feedback Loop

- **Test on target devices:** Mid-range PCs, Chromebooks, mobile (iOS/Android)
- **Adjust particle counts:** If FPS drops below 30, reduce counts by 25%
- **A/B test colors:** Show 2–3 color variants to testers; choose highest readability
- **Sound design:** Placeholder SFX first, replace with pro audio later
- **Iterate based on feedback:** Collect data on which effects feel "too much" or "too little"

---

**Document Status:** Ready for Engine Integration  
**Next Step:** Assign to FX/VFX Engineer for Roblox implementation  
**Estimated Implementation Time:** 3–4 weeks (all phases)

