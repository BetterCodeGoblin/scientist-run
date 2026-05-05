# SCIENTIST RUN - Character & Environment Design Doc

**Game Concept:** A cartoony, silly obstacle course runner set in a malfunctioning research facility. Players dodge security, avoid hazards, and face off against the chaotic Dr. Tim Drive to save the lab.

**Art Direction:** Bright, comic book style. Exaggerated proportions. Colorful lab equipment. Comedic physics.

---

## PART 1: PLAYER CHARACTERS (Scientist Archetypes)

### Character 1: Dr. Penny Bunsen (The Classic Lab Coat)

```
        ___
       [___]  <- safety goggles
       (o_o)
        | |   <- lab coat (white, buttoned)
       /| |\
        | |
       _| |_
```

**Description:**
- Long white lab coat with pockets full of beakers
- Safety goggles perpetually pushed up on forehead
- Messy hair sticking out everywhere
- Color palette: White coat, orange/red hair, blue goggles
- Personality: Cautious but clumsy
- Special trait: Slightly slower but better at dodging obstacles
- Animation note: Trips occasionally on own coat tails (comedy beat)

---

### Character 2: Dr. Magnus Flux (The Dangerous Dude)

```
      |~===~|
      | o_o |
     /| /|\ |
    / |   |  \
      |_   _|
        |_|
```

**Description:**
- Sleeveless lab coat (looks like a denim vest)
- Neon goggles glowing on face
- Shaved head with lightning bolt scar
- Heavy boots
- Color palette: Black/purple coat, neon green goggles, chrome details
- Personality: Overconfident speed demon
- Special trait: Faster base speed but harder to control
- Animation note: Slides dramatically around corners

---

### Character 3: Dr. Beatrice "Beaker" Hartwell (The Eccentric)

```
       |\___/|
       (= o.=)
        > ^ <
       /|   |\
        |   |
       /     \
```

**Description:**
- Oversized polka-dot lab coat (colorful: yellow/purple/pink)
- Crazy cat-eye goggles with spiraling lenses
- Hair in wild buns on both sides
- Mismatched gloves (one blue, one orange)
- Color palette: Pastel rainbow, rainbow goggles
- Personality: Unhinged genius, speaks in tech jargon no one understands
- Special trait: Can jump slightly higher
- Animation note: Hums nonsensical tunes while running

---

## PART 2: ENEMY - SECURITY GUARD

### Generic Security Guard: "Officer Brent"

```
      [|_|]  <- officer cap
      (>_<)
       | |   <- security vest (dark blue)
      /| |\
      / \ / \
```

**Description:**
- Navy blue security vest with neon yellow stripes
- Oversized officer cap (slightly too big, keeps slipping)
- Sunglasses permanently on in indoor facility (clueless vibe)
- Walkie-talkie clipped to chest
- Color palette: Navy blue, yellow, chrome silver
- Behavior pattern:
  - Patrols in fixed routes until player is spotted
  - Once spotted: runs towards player in straight lines (dumb AI)
  - Makes radio squeaks: "Uh, we got a runner in sector 7..." (comedic voice lines)
  - Gets distracted by donuts and coffee cups scattered around
  - Occasionally bumps into walls/obstacles while chasing
- Health: 1 hit eliminates (runs away scared)

---

## PART 3: BOSS - Dr. Tim Drive (Final Boss)

### Dr. Tim "The Experiment" Drive

```
        /¯¯¯\
       |  o  |
       | o_o |  <- wild eyes with laser pupils
       |--V--|
      /| [X] |\   <- chest plate with Tesla coils
     / |  |  | \
    |  |/-\|  |  <- mechanical legs
    |_||   |_|
     / \   / \
      | | | |
      | | | |
```

**Description:**
- **Upper body:** Humanoid but wrong (too-long arms, backwards elbows)
- **Aesthetic:** Half-scientist, half-machine
- **Notable Features:**
  - Tesla coil array on chest (sparks constantly)
  - Eyes glow with laser targeting reticles
  - Mismatched mechanical limbs
  - Labcoat barely containing strange mechanisms underneath
  - Name origin: "Drive" because he was plugged into the mainframe and became obsessed with "driving progress"
- **Color palette:** Electric blue, purple lightning effects, hot pink accents, sickly green glow
- **Personality:** Completely unhinged. Laughs maniacally. Speaks in scientific non-sequiturs. Convinced he's uploading himself to the cloud.
- **Visual quirk:** Head tilts at weird angles; occasionally sparks fly from joints

**Boss Behavior (3-Phase Fight):**
1. **Phase 1 (Arrival):** Charges straight at player, trips over own mechanical legs comedically, gets back up angrier
2. **Phase 2 (Escalation):** Summons Tesla coil barriers in arena, shoots slow electrical orbs player must dodge
3. **Phase 3 (Desperation):** Spins around wildly, tries to grab player, gets tangled in own equipment, falls apart piece by piece

**Defeat Animation:** Explodes in a shower of sparks, lab equipment, and confetti. Last words: "I AM THE CLOUD... I AM... I AM—" *fzzzzzt*

---

## PART 4: ENVIRONMENT CONCEPTS

### Stage 1: The Entrance Hall - "Welcome to Chaos Labs"

```
[DOORS]
  |  |
  |  |  __    __
  |  | |__|  |__|  <- broken automated doors
  |  |
[===]======[===]
  |          |
  |  LOBBY   |
  |          |
[===========]

HAZARDS:
- Sliding tile floor (frictionless)
- Malfunctioning revolving doors that spin too fast
- Falling ceiling tiles
- Scattered office chairs on wheels
```

**Description:**
- Bright white and sterile walls with broken LED panels (flickering)
- Colorful "WELCOME TO CHAOS LABS" banner half-fallen
- Potted plants knocked over, dirt everywhere
- Motivational posters (all tilted) saying things like "SCIENCE RULES!" and "NO RUNNING IN THE HALLWAY"

---

### Stage 2: Chemical Storage - "The Spill Zone"

```
     [🟥][🟥][🟥]
     [BARRELS]
   
    [~~~~~~~] <- puddles
     [   ]
   [~][~][~]
     [   ]
```

**Description:**
- Neon green and purple chemical puddles (glowing)
- Large metal barrels stacked precariously (topple if touched)
- Wooden shipping pallets arranged as jumping platforms
- Steam vents that periodically blast upward
- Color palette: Toxic greens, neon pinks, industrial gray metal
- Hazards:
  - Slippery puddle zones (slow movement)
  - Toppling barrels (must jump over)
  - Steam jets knock player sideways
  - Splashing creates temporary vision blur

---

### Stage 3: The Machine Room - "Gear Grinder"

```
     [====O====]  <- spinning gears
     |    |    |
   [O]    |    [O]
     |    |    |
     [====O====]
     
       [===]  <- spinning saw blade
        / \
```

**Description:**
- Massive interlocking gears overhead (constantly moving)
- Spinning saw blades at various heights
- Conveyor belts moving in random directions
- Hydraulic presses periodically crushing downward
- Color palette: Industrial orange, rust browns, chrome silver
- Hazards:
  - Moving gears that crush (timing based)
  - Conveyor belts push player in wrong direction
  - Saw blades require precise ducking
  - Random steam explosions

---

### Stage 4: The Biology Lab - "Creature Feature"

```
     [======]  <- glass aquarium
     |      |
     | o o  |  <- alien blob creature (harmless)
     | _-_  |
     [======]
     
   [      ]  <- more tanks
   | > < |
   [ -- ]
```

**Description:**
- Tall glass aquariums with silly blob creatures inside (harmless but creepy looking)
- Fluorescent green and blue liquid in tanks
- Petri dishes and microscope slides scattered everywhere
- Colorful gel-like creatures (gelatinous, jiggling)
- Color palette: Bright aqua, lime green, hot pink, translucent blues
- Hazards:
  - Aquarium glass falls and shatters (harmless)
  - Slippery gel spills
  - Creatures make alarming sounds (no actual threat)
  - Lab tables to jump over

---

### Stage 5: The Server Farm - "Data Dump"

```
  [█][█][█]
  [█][█][█]  <- server towers
  [█][█][█]
  
   ═══════   <- laser grids
   ═══════
```

**Description:**
- Tall server towers with blinking lights
- Laser grids crisscrossing the room (must thread through)
- Sparking electrical conduits overhead
- Overheat vents shooting hot air
- Color palette: Black towers, neon blue lasers, orange glow
- Hazards:
  - Laser grids (instant hit = reset)
  - Hot air vents (knock player around)
  - Servers topple if bumped
  - Electrical bursts from damaged conduits

---

### Stage 6: The Testing Chamber - "Experiment Gone Wrong"

```
    [CANNON]
        |
        o  <- projectiles
        
    [WALL]  [WALL]
      |       |
    
    [_____FLOOR_____]
    
```

**Description:**
- Automated test cannons firing foam balls/projectiles
- Retractable walls that block and open paths
- Bouncy foam pads (cartoony)
- Observation window (shows Dr. Tim watching)
- Color palette: Lab white with neon orange safety stripes
- Hazards:
  - Slow-moving foam projectiles (dodgeable)
  - Walls block and open on timers
  - Bouncy pads launch player high (lose control)
  - Sloped floor (gravity effect)

---

### Stage 7: Dr. Tim's Lair - "The Mainframe"

```
        ╔══════╗
        ║      ║
      ╔═╣ CPU ╠═╗  <- central computer
      ║ ║      ║ ║
      ║ ╚══════╝ ║
      ╚══════════╝
      
     [FLOOR TILES]
      /  /  /  /
     /  /  /  /
```

**Description:**
- Massive central computer tower (pulses with energy)
- Scattered computer equipment and cables everywhere
- Floor made of glowing circuit board tiles
- Walls covered in monitors showing random code/faces
- Color palette: Deep purple, electric blue, neon cyan, sickly green
- Final platform for boss battle
- Hazards:
  - Unstable floor tiles that electrocute
  - Cable traps
  - Random computer explosions
  - Sparking equipment everywhere

---

## VISUAL STYLE SUMMARY

**Overall Aesthetic:**
- Cartoony exaggeration (Dexter's Laboratory meets Lab Rats)
- Comic book shading (thick outlines, bold colors)
- Physics are silly and forgiving
- Equipment is oversized and ridiculous
- Color-coded hazards (bright = dangerous)

**Character Design Principles:**
- Large expressive eyes
- Simple geometric base shapes
- Exaggerated features (huge goggles, long coats)
- Visible personality in idle animations

**Environment Design Principles:**
- Bright, saturated colors
- Clear hazard signaling (bright = bad)
- Vertical and horizontal variety
- Comedy in execution (toppling barrels, clumsy guards)
- Industrial sci-fi mixed with slapstick

---

## ANIMATION NOTES

**Dr. Penny Bunsen:**
- Idle: Adjusts goggles every few seconds
- Run: Coat tails flapping behind
- Jump: Stumbles on landing (funny)
- Hit: Spins like a top

**Dr. Magnus Flux:**
- Idle: Flexes arms confidently
- Run: Slides around corners
- Jump: Does a flip
- Hit: Recovers quickly, growls

**Dr. Beatrice Hartwell:**
- Idle: Twirls around, hums
- Run: Bouncy, exaggerated stride
- Jump: Extra-high jump arc
- Hit: Cackles maniacally

**Officer Brent:**
- Patrol: Slow, bored walk
- Spotted: Panic run (always slightly off-balance)
- Chasing: Straight line, no dodging (stupid AI)
- Defeated: Runs away screaming, leaves behind donuts

**Dr. Tim Drive:**
- Idle: Twitches, sparks fly
- Attack: Lunge with extended mechanical arms
- Phase transitions: Equipment falls off, reassembles wrong
- Defeat: Explodes in slow-motion shower of parts

---

## DELIVERABLES CHECKLIST

✅ Player character archetypes (3): Penny Bunsen, Magnus Flux, Beatrice Hartwell
✅ Security guard design: Officer Brent (clueless, comedic)
✅ Boss character: Dr. Tim Drive (unhinged, machine-hybrid, funny)
✅ Environment concepts (7 stages): Entrance → Storage → Machines → Biology → Servers → Testing → Lair
✅ ASCII/geometric sketches for all
✅ Tone: Cartoony, silly, colorful
✅ Visual guidance and descriptions

---

**READY FOR IMPLEMENTATION** 🚀
