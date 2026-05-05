# SCIENTIST RUN - Backend Infrastructure & Systems Design

**Document:** Technical Specification for Backend Development
**Game:** Scientist Run (Cartoony Runner)
**Last Updated:** 2026-05-05
**Status:** Ready for Implementation

---

## EXECUTIVE SUMMARY

Scientist Run is a mobile/casual cartoony runner with multiplayer social features. This spec defines:
- **Leaderboards** (global, friend-based, stage-specific)
- **Social systems** (friend invites, party lobbies, play with friends)
- **Progression** (save states, checkpoints, cosmetics, battle pass)
- **Anti-cheat** (client-server validation, exploit detection, statistical anomalies)
- **Database architecture** (scalable, GDPR-compliant)

**Stack Recommendations:**
- Backend: Node.js (Express) or Python (FastAPI) with async support
- Database: PostgreSQL (relational core) + Redis (leaderboards, sessions)
- Queue: Bull/RabbitMQ (async jobs: cosmetics, stat validation)
- Auth: JWT + refresh tokens, optional OAuth (Google, Apple)
- Hosting: AWS/GCP with CloudSQL + ElastiCache

---

## 1. LEADERBOARD SYSTEM

### 1.1 Leaderboard Types

| Type | Scope | Refresh | Use Case |
|------|-------|---------|----------|
| **Global** | All players | Hourly | Compete with everyone |
| **Friend** | Only friends | Real-time | Social competition |
| **Stage** | Per-stage (7 stages) | Hourly | Master individual levels |
| **Weekly** | Rolling 7-day window | Daily | Seasonal competition |
| **Battle Pass** | Earned cosmetics/xp | Real-time | Long-term progression |

### 1.2 Leaderboard Schema (PostgreSQL)

```sql
-- Main leaderboard entries (optimized for reads)
CREATE TABLE leaderboard_entries (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    leaderboard_type VARCHAR(32) NOT NULL, -- 'global', 'friend', 'stage_X', 'weekly'
    stage_id INT NULL, -- NULL for global, 1-7 for stage-specific
    rank INT NOT NULL,
    score INT NOT NULL,
    completion_time_ms BIGINT NOT NULL,
    character_used VARCHAR(64), -- 'penny_bunsen', 'magnus_flux', 'beatrice_hartwell'
    completed_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    UNIQUE(leaderboard_type, stage_id, user_id), -- One entry per player per leaderboard
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE INDEX idx_leaderboard_rank ON leaderboard_entries(leaderboard_type, stage_id, rank);
CREATE INDEX idx_leaderboard_user ON leaderboard_entries(user_id, leaderboard_type);
CREATE INDEX idx_leaderboard_stage ON leaderboard_entries(stage_id, rank);

-- Redis caching for top-1000 (fast reads, periodic sync)
-- Key: leaderboard:{type}:{stage_id}
-- Zset members: {user_id}, Score: {score}
```

### 1.3 Leaderboard Update Logic

**Real-Time Updates (Friend/Weekly):**
- After stage completion, immediately fetch user's friends
- Update Redis sorted set: `leaderboard:friend:{user_id}`
- Trigger friend notifications (friend just beat you!)

**Batch Updates (Global/Stage):**
- Every hour: aggregate top-1000 scores from PostgreSQL
- Sync to Redis for fast retrieval
- Compute rank deltas for rank-change notifications

**API Endpoints:**

```
GET /leaderboards/{type}?stage_id={id}&limit=100&offset=0
  Returns: [{ rank, user, score, time, character }, ...]
  Cached: Redis, 5-minute TTL

GET /leaderboards/friend?friend_id={id}&limit=50
  Returns: Friend's rank + your rank relative to them

GET /leaderboards/me?stage_id={id}
  Returns: Your global rank, stage rank, friend rank

PUT /leaderboards/{type}/score  [AUTH REQUIRED]
  Body: { stage_id, score, completion_time_ms, character_used }
  Returns: Updated rank, rank_change, notifications
```

### 1.4 Leaderboard Integrity (Anti-Cheat)

**Validation on Score Submission:**
1. **Time Check:** `completion_time_ms` must be ≥ stage's minimum possible time
2. **Stage Bounds:** Score cannot exceed max (e.g., time-based scoring caps)
3. **Replay Validation:** Optional: store replay data (inputs) for disputed scores
4. **Rate Limiting:** Max 5 submissions per user per stage per day (prevent farming)
5. **Outlier Detection:** Flag scores >5σ from user's historical mean for review

**Suspicious Score Flags:**
- Sudden jump from 200th place to top-10
- Sub-20-second clear on 7-stage (impossible on 7 min+ standard)
- Score improvement >2x user's avg within 24h
- Multiple submissions from same IP in <1min

---

## 2. FRIEND INVITE & PARTY SYSTEM

### 2.1 Invite Code System

```sql
-- Invite codes (short-lived, reusable)
CREATE TABLE invite_codes (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(8) UNIQUE NOT NULL, -- e.g., "ABC123XY"
    created_by UUID NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMP NOT NULL, -- 30 days from creation
    max_uses INT DEFAULT -1, -- -1 = unlimited
    current_uses INT DEFAULT 0,
    
    FOREIGN KEY (created_by) REFERENCES users(id)
);

-- Track who joined via which code (analytics)
CREATE TABLE invite_uses (
    id BIGSERIAL PRIMARY KEY,
    code_id BIGINT NOT NULL,
    invited_user_id UUID NOT NULL,
    accepted_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (code_id) REFERENCES invite_codes(id),
    FOREIGN KEY (invited_user_id) REFERENCES users(id),
    UNIQUE(code_id, invited_user_id)
);
```

**Invite Code Format:**
- 8 alphanumeric characters (case-insensitive)
- No vowels except 'A', 'E' to avoid typos (BCDFGHJKMNPQRSTVWXYZ + AEIOU)
- Auto-generated on first share request
- 30-day expiration, shareable unlimited

**API Endpoints:**

```
POST /invites/generate
  Returns: { code: "ABC123XY", expires_at: ISO8601 }

POST /invites/{code}/accept  [AUTH REQUIRED]
  Returns: { success: true, inviter_name: "Dr. Penny" }
  Auto-adds inviter to friends + notification

GET /invites/my-code
  Returns: { code, uses, max_uses, expires_at }

POST /invites/refresh
  Creates new code, invalidates old one (once/week)
```

### 2.2 Friend System

```sql
CREATE TABLE friendships (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    friend_id UUID NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'pending', -- 'pending', 'accepted', 'blocked'
    requested_at TIMESTAMP NOT NULL DEFAULT NOW(),
    accepted_at TIMESTAMP NULL,
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (friend_id) REFERENCES users(id),
    UNIQUE(user_id, friend_id), -- Prevent duplicate requests
    CHECK (user_id != friend_id)
);

CREATE INDEX idx_friendships_status ON friendships(user_id, status);
```

**Friend Operations:**

```
POST /friends/request?user_id={id}
  Sends pending friend request

POST /friends/{user_id}/accept  [AUTH]
  Accepts request, creates bidirectional link

DELETE /friends/{user_id}
  Removes friend (soft delete: mark as 'deleted')

GET /friends?status=accepted
  Returns: [{ user_id, username, character_main, last_seen }, ...]

GET /friends/suggestions?limit=10
  Returns: Players you might know (mutual friends, same stage rank)
```

### 2.3 Party Lobby System

```sql
CREATE TABLE party_lobbies (
    id UUID PRIMARY KEY,
    owner_id UUID NOT NULL,
    party_code VARCHAR(6) UNIQUE NOT NULL,
    stage_id INT NOT NULL, -- Which stage to play
    max_players INT NOT NULL DEFAULT 4,
    is_private BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    starts_at TIMESTAMP NULL, -- Countdown to match start
    state VARCHAR(16) DEFAULT 'waiting', -- 'waiting', 'in_progress', 'finished'
    
    FOREIGN KEY (owner_id) REFERENCES users(id)
);

CREATE TABLE party_members (
    id BIGSERIAL PRIMARY KEY,
    party_id UUID NOT NULL,
    user_id UUID NOT NULL,
    character_selected VARCHAR(64),
    joined_at TIMESTAMP NOT NULL DEFAULT NOW(),
    ready BOOLEAN DEFAULT FALSE,
    
    FOREIGN KEY (party_id) REFERENCES party_lobbies(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    UNIQUE(party_id, user_id)
);

CREATE TABLE party_results (
    id BIGSERIAL PRIMARY KEY,
    party_id UUID NOT NULL,
    user_id UUID NOT NULL,
    stage_id INT NOT NULL,
    placement INT NOT NULL, -- 1st, 2nd, etc.
    completion_time_ms BIGINT,
    score INT,
    character_used VARCHAR(64),
    completed_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (party_id) REFERENCES party_lobbies(id),
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

**Party Endpoints:**

```
POST /parties/create?stage_id={id}&max_players={n}&private={bool}
  Returns: { party_id, party_code: "ABC123" }

POST /parties/{party_code}/join  [AUTH]
  Auto-adds player to party, returns updated roster

POST /parties/{party_id}/ready  [AUTH]
  Mark player as ready; start countdown when all ready

POST /parties/{party_id}/start
  Owner-only: Force start match countdown (10 sec)

GET /parties/{party_id}
  Returns: { members, stage, owner, state, countdown_remaining_s }

POST /parties/{party_id}/leave  [AUTH]
  Remove self; if owner leaves, promote next player or disband

POST /parties/{party_id}/results  [AUTH]
  Submit individual results after completing stage
```

---

## 3. SAVE STATE & PROGRESSION SYSTEM

### 3.1 Save State Schema

```sql
CREATE TABLE user_save_state (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL UNIQUE,
    -- Current progress
    current_stage INT DEFAULT 1, -- 1-7
    stage_progress_pct JSONB, -- { "1": 100, "2": 75, "3": 0, ... }
    last_played_character VARCHAR(64),
    
    -- Cosmetics owned
    cosmetics_owned JSONB, -- ["skin_penny_red", "suit_magnus_gold", ...]
    cosmetics_equipped JSONB, -- { "character": "costume_id", "emote": "emote_id" }
    
    -- Battle pass
    battle_pass_level INT DEFAULT 1,
    battle_pass_xp INT DEFAULT 0,
    battle_pass_season INT DEFAULT 1,
    premium_pass_active BOOLEAN DEFAULT FALSE,
    premium_pass_expires_at TIMESTAMP NULL,
    
    -- Checkpoints (for resuming runs)
    checkpoints JSONB, -- { "stage_1": { time_elapsed_ms, hazards_hit, ... } }
    
    -- Settings
    settings JSONB, -- { "sfx_volume": 0.8, "music_muted": false, "colorblind_mode": false }
    
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Checkpoint snapshots (for rollback on cheat detect)
CREATE TABLE checkpoint_history (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    save_state_id UUID NOT NULL,
    saved_at TIMESTAMP NOT NULL DEFAULT NOW(),
    data JSONB NOT NULL, -- Full snapshot for recovery
    reason VARCHAR(64), -- 'manual_save', 'auto_checkpoint', 'sync'
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (save_state_id) REFERENCES user_save_state(id)
);
```

### 3.2 Cosmetics System

```sql
CREATE TABLE cosmetic_items (
    id VARCHAR(64) PRIMARY KEY, -- e.g., "skin_penny_red"
    name VARCHAR(255) NOT NULL,
    category VARCHAR(32) NOT NULL, -- 'outfit', 'emote', 'run_effect', 'character_alt'
    character_id VARCHAR(64) NOT NULL, -- 'penny', 'magnus', 'beatrice'
    rarity VARCHAR(16) NOT NULL, -- 'common', 'rare', 'epic', 'legendary'
    acquisition_type VARCHAR(32) NOT NULL, -- 'free', 'battle_pass', 'shop', 'event'
    icon_url VARCHAR(512),
    model_url VARCHAR(512),
    
    release_date DATE,
    retired_at DATE NULL, -- Limited-time items
    
    UNIQUE(character_id, name)
);

CREATE TABLE user_cosmetics_inventory (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    cosmetic_id VARCHAR(64) NOT NULL,
    acquired_at TIMESTAMP NOT NULL DEFAULT NOW(),
    equipped_on_character VARCHAR(64) DEFAULT NULL,
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (cosmetic_id) REFERENCES cosmetic_items(id),
    UNIQUE(user_id, cosmetic_id)
);
```

**Cosmetics Tiers:**
- **Free:** Unlock by completing stages
- **Battle Pass:** Unlock via XP (free track + premium track)
- **Shop:** Purchase with in-game currency (earned or premium)
- **Event:** Limited-time cosmetics (e.g., holiday skins)

### 3.3 Battle Pass System

```sql
CREATE TABLE battle_pass_tiers (
    id BIGSERIAL PRIMARY KEY,
    season INT NOT NULL,
    tier INT NOT NULL, -- 1-100
    xp_required INT NOT NULL, -- Cumulative to reach tier
    free_reward VARCHAR(64) NULL, -- Cosmetic ID or currency amount
    premium_reward VARCHAR(64) NULL,
    
    UNIQUE(season, tier)
);

CREATE TABLE battle_pass_progress (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL UNIQUE,
    season INT NOT NULL,
    current_tier INT DEFAULT 1,
    current_xp INT DEFAULT 0,
    premium_unlocked BOOLEAN DEFAULT FALSE,
    premium_expires_at TIMESTAMP NULL,
    
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

**XP Gains:**
- Stage completion: 10-50 XP (based on time/difficulty)
- Challenge completion: 25 XP (daily/weekly)
- Friend play: +5 bonus XP
- Cosmetic unlock: 100 XP milestone

**Battle Pass Lifecycle:**
- 10-week seasons
- Free track: 50 tiers (cosmetics + currency)
- Premium track: 50 additional tiers
- Premium cost: $9.99/season or earned via next season's premium track (rare)

### 3.4 Checkpoint & Resume Logic

**Auto-Save Checkpoint:**
- Every stage start (initial state)
- Every 30 seconds during run
- On hazard hit (for recovery)

**Resume Mechanics:**
```
If app crashes mid-run:
  1. Check last checkpoint timestamp
  2. Verify checkpoint is <5 min old
  3. Show "Resume last run?" prompt
  4. If yes: restore hazard count, elapsed time, last position
  5. If no: restart from stage beginning

Checkpoint is valid if:
  - Timestamp < 5 minutes old
  - User hasn't completed the stage since checkpoint
  - No other player has stolen the session (session token check)
```

**API Endpoints:**

```
GET /savestate  [AUTH]
  Returns: Full user_save_state + current_battle_pass_tier

PUT /savestate/checkpoint  [AUTH]
  Body: { stage_id, time_elapsed_ms, hazards_hit, position_x/y/z }
  Stores checkpoint, returns checkpoint_id

PUT /savestate/cosmetics  [AUTH]
  Body: { cosmetics_equipped: { character: cosmetic_id } }

PUT /savestate/settings  [AUTH]
  Body: { sfx_volume, music_muted, colorblind_mode, ... }

POST /savestate/sync  [AUTH]
  Cloud sync (mobile ↔ web): Merges local + server state
```

---

## 4. ANTI-CHEAT STRATEGY

### 4.1 Client-Server Validation

**Core Principle:** Never trust client-submitted scores. Always re-validate server-side.

**Score Submission Validation:**

```
1. RATE LIMIT
   - Max 5 submissions per user per stage per day
   - Flag account if >10 attempts/hour

2. TIME VALIDATION
   - Stage 1 (Entrance): Min 20s, Max 5 min
   - Stage 7 (Lair + Boss): Min 60s, Max 10 min
   - Lookup stage config server-side; reject if outside range

3. STAGE-SPECIFIC BOUNDS
   - Stage-dependent hazard counts
     * Stage 1 (Entrance): 3-8 obstacles
     * Stage 3 (Machines): 5-12 hazards
   - Hazard counts must be within expected range
   - Flag if hazards_hit = 0 on first clear (impossible)

4. CHARACTER VALIDATION
   - Must be owned by user
   - Must be unlocked (check cosmetics_inventory)

5. SESSION REPLAY VALIDATION (Optional, for disputed scores)
   - Optional: Stream input events (button presses) to server
   - Match replay timing to elapsed_time
   - Store hash of input sequence for verification
   - Replay analysis done async (off-peak)
```

**Validation Algorithm:**

```typescript
async function validateScore(userId, submission) {
  const user = await db.users.findById(userId);
  const stageConfig = stages[submission.stage_id];
  const userStats = await db.userStats.getUserAverageTime(userId, submission.stage_id);

  // 1. Basic bounds
  if (submission.time_ms < stageConfig.minTime || submission.time_ms > stageConfig.maxTime) {
    return { valid: false, reason: 'time_out_of_bounds' };
  }

  // 2. Hazard bounds
  if (submission.hazards_hit < stageConfig.minHazards || submission.hazards_hit > stageConfig.maxHazards) {
    return { valid: false, reason: 'hazards_out_of_bounds' };
  }

  // 3. Rate limit
  const recentSubmissions = await db.submissions.countRecent(userId, submission.stage_id, '24h');
  if (recentSubmissions > 5) {
    return { valid: false, reason: 'rate_limit_exceeded', flag_for_review: true };
  }

  // 4. Statistical anomaly (flag, not reject)
  const zScore = (submission.time_ms - userStats.mean) / userStats.stdDev;
  if (Math.abs(zScore) > 5) {
    flagSuspiciousScore(userId, submission, zScore);
  }

  // 5. Outlier jump detection
  if (userStats.bestTime && submission.time_ms < userStats.bestTime * 0.5) {
    flagSuspiciousScore(userId, submission, 'time_jumped_2x');
  }

  return { valid: true };
}
```

### 4.2 Suspicious Activity Detection

**Automated Flags & Escalation:**

| Condition | Action |
|-----------|--------|
| Score improvement >2x within 24h | Flag for review, continue allowing submissions |
| Sudden top-10 after being rank 500+ | Flag profile, monitor next 5 submissions |
| Multiple accounts from same IP in leaderboard top-100 | Account review + IP ban consideration |
| 10+ rate-limit violations in 1 week | Temporary account suspension + review |
| Impossible hazard patterns (e.g., 0 hits on final stage) | Reject score, +1 strike |
| Replay mismatch (inputs don't match elapsed time) | Reject score, +2 strikes |

**Strike System:**
- 3 strikes → Account review
- 5 strikes → 7-day suspension
- 10 strikes → Permanent ban

### 4.3 Exploit Detection Patterns

**Common Exploits to Monitor:**

| Exploit | Detection Method |
|---------|------------------|
| Speedhack (time manipulation) | Compare submitted time vs. timestamp delta |
| Score boost (infinite coins/cosmetics) | Anomaly detection on cosmetic acquisition rate |
| Infinite checkpoints | Track checkpoint count per session; flag if >20 |
| Session hijacking | Validate device fingerprint + IP consistency |
| Replay fakery | Input sequence validation (if streaming enabled) |

**Device Fingerprinting (Optional):**
```
Combine:
- Device ID (UUID from OS)
- IP address + ISP
- User-Agent string
- Screen resolution + DPI
- Timezone + locale

Hash these → device_fingerprint
Track in submissions table; flag if fingerprint changes frequently
```

### 4.4 Server-Side Enforcement

**Immutable Rules (Hardcoded):**
- Stage min/max times never change without version bump
- Cosmetics locked to characters (can't wear Penny outfit on Magnus)
- Battle pass XP gains follow fixed formula, no exceptions
- Leaderboard entries immutable once posted (only allow deletion on dispute)

**Regular Audits:**
- Weekly: Review all flagged scores
- Daily: Check for coordinated botting (same input sequences from different accounts)
- Monthly: Statistical analysis of rank distribution; flag impossible curves

---

## 5. DATABASE SCHEMA

### 5.1 Core Tables

```sql
-- Users table (single source of truth for identity)
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(32) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    last_login TIMESTAMP,
    deleted_at TIMESTAMP NULL, -- Soft delete for GDPR
    
    -- OAuth optional
    google_id VARCHAR(255) UNIQUE NULL,
    apple_id VARCHAR(255) UNIQUE NULL,
    
    -- Account status
    email_verified BOOLEAN DEFAULT FALSE,
    account_status VARCHAR(16) DEFAULT 'active', -- 'active', 'suspended', 'banned', 'deleted'
    
    -- Metadata
    preferred_character VARCHAR(64),
    onboarding_completed BOOLEAN DEFAULT FALSE
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_account_status ON users(account_status);

-- User profile (separate for flexibility)
CREATE TABLE user_profiles (
    id UUID PRIMARY KEY,
    user_id UUID UNIQUE NOT NULL,
    display_name VARCHAR(255),
    avatar_url VARCHAR(512),
    bio VARCHAR(500),
    favorite_character VARCHAR(64),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- User statistics (for leaderboards, achievements)
CREATE TABLE user_stats (
    id UUID PRIMARY KEY,
    user_id UUID UNIQUE NOT NULL,
    
    -- Aggregate stats
    total_runs INT DEFAULT 0,
    total_completions INT DEFAULT 0,
    total_time_played_ms BIGINT DEFAULT 0,
    
    -- Per-stage stats
    stage_stats JSONB, -- { "1": { best_time, avg_time, completions, hazards_hit }, ... }
    
    -- Character usage
    character_stats JSONB, -- { "penny": { runs, wins }, "magnus": { runs, wins }, ... }
    
    -- Achievements/milestones
    first_completion_at TIMESTAMP NULL,
    all_stages_completed_at TIMESTAMP NULL,
    
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Session management
CREATE TABLE sessions (
    id VARCHAR(255) PRIMARY KEY,
    user_id UUID NOT NULL,
    device_fingerprint VARCHAR(255),
    access_token VARCHAR(1024) NOT NULL,
    refresh_token VARCHAR(1024) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    ip_address INET,
    user_agent TEXT,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE INDEX idx_sessions_user_id ON sessions(user_id);
CREATE INDEX idx_sessions_expires_at ON sessions(expires_at);
```

### 5.2 Submissions & Anti-Cheat Tables

```sql
-- Stage submissions (immutable once recorded)
CREATE TABLE stage_submissions (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    stage_id INT NOT NULL,
    
    -- Performance data
    completion_time_ms BIGINT NOT NULL,
    hazards_hit INT NOT NULL,
    score INT NOT NULL,
    character_used VARCHAR(64) NOT NULL,
    
    -- Validation
    validated BOOLEAN DEFAULT FALSE,
    validation_reason VARCHAR(255),
    flagged_for_review BOOLEAN DEFAULT FALSE,
    
    -- Metadata
    platform VARCHAR(32), -- 'ios', 'android', 'web'
    game_version VARCHAR(16),
    submitted_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    
    INDEX idx_submissions_user_stage (user_id, stage_id),
    INDEX idx_submissions_flagged (flagged_for_review),
    INDEX idx_submissions_submitted (submitted_at)
);

-- Suspicious activity log
CREATE TABLE cheat_flags (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    submission_id BIGINT NULL,
    
    -- Flag details
    flag_type VARCHAR(64) NOT NULL, -- 'time_anomaly', 'rate_limit', 'impossible_hazards', etc.
    severity VARCHAR(16) DEFAULT 'medium', -- 'low', 'medium', 'high'
    z_score FLOAT,
    details JSONB,
    
    -- Action taken
    action_taken VARCHAR(32), -- 'flagged', 'rejected', 'account_review', 'suspended'
    reviewed_at TIMESTAMP NULL,
    reviewed_by VARCHAR(128) NULL, -- admin username or 'auto'
    resolution VARCHAR(255),
    
    flagged_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (submission_id) REFERENCES stage_submissions(id),
    
    INDEX idx_cheat_flags_user (user_id),
    INDEX idx_cheat_flags_severity (severity)
);

-- IP reputation (for botting detection)
CREATE TABLE ip_reputation (
    ip_address INET PRIMARY KEY,
    first_seen TIMESTAMP NOT NULL DEFAULT NOW(),
    last_seen TIMESTAMP NOT NULL DEFAULT NOW(),
    
    -- Reputation
    score INT DEFAULT 0, -- -100 (trusted) to +100 (suspicious)
    unique_users INT DEFAULT 0,
    total_flags INT DEFAULT 0,
    
    -- Status
    is_vpn_proxy BOOLEAN DEFAULT FALSE,
    is_datacenter BOOLEAN DEFAULT FALSE,
    is_blocklisted BOOLEAN DEFAULT FALSE,
    
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);
```

### 5.3 Cosmetics & Shop Tables

```sql
-- See section 3.2 above, includes:
-- - cosmetic_items
-- - user_cosmetics_inventory

-- Shop transactions
CREATE TABLE shop_transactions (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    cosmetic_id VARCHAR(64) NOT NULL,
    
    -- Payment
    currency VARCHAR(16) NOT NULL DEFAULT 'in_game', -- 'in_game', 'usd', 'eur'
    price_amount INT NOT NULL, -- In cents or in-game units
    
    -- Status
    status VARCHAR(16) DEFAULT 'completed', -- 'pending', 'completed', 'refunded'
    refunded_at TIMESTAMP NULL,
    
    purchased_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (cosmetic_id) REFERENCES cosmetic_items(id)
);

-- In-game currency
CREATE TABLE user_currency (
    id UUID PRIMARY KEY,
    user_id UUID UNIQUE NOT NULL,
    
    free_coins INT DEFAULT 0, -- Earned through gameplay
    premium_coins INT DEFAULT 0, -- Purchased with real money
    earned_total INT DEFAULT 0, -- Lifetime earned
    spent_total INT DEFAULT 0, -- Lifetime spent
    
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

### 5.4 Notifications & Messaging

```sql
-- Notifications (for friend requests, rank changes, etc.)
CREATE TABLE notifications (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    
    -- Notification details
    type VARCHAR(32) NOT NULL, -- 'friend_request', 'rank_change', 'friend_beat_score', 'cosmetic_acquired'
    title VARCHAR(255),
    body TEXT,
    data JSONB, -- Extra context (who, what, etc.)
    
    -- Status
    read_at TIMESTAMP NULL,
    dismissed_at TIMESTAMP NULL,
    action_url VARCHAR(512), -- Deep link if applicable
    
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    
    INDEX idx_notifications_user_read (user_id, read_at),
    INDEX idx_notifications_created (created_at)
);
```

### 5.5 Analytics & Events

```sql
-- Event logging (for analytics, debugging)
CREATE TABLE events (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID,
    event_type VARCHAR(64) NOT NULL, -- 'stage_started', 'stage_completed', 'cosmetic_equipped', etc.
    
    -- Event context
    properties JSONB, -- Custom data per event type
    timestamp TIMESTAMP NOT NULL DEFAULT NOW(),
    
    -- Client info
    platform VARCHAR(32),
    game_version VARCHAR(16),
    
    INDEX idx_events_user_timestamp (user_id, timestamp),
    INDEX idx_events_type (event_type)
);
```

---

## 6. API AUTHENTICATION & SECURITY

### 6.1 Authentication Flow

```
1. REGISTRATION
   POST /auth/register
   Body: { username, email, password }
   Returns: { user_id, access_token (15 min), refresh_token (30 days) }

2. LOGIN
   POST /auth/login
   Body: { email, password }
   Returns: { user_id, access_token, refresh_token, expires_in_s }

3. TOKEN REFRESH
   POST /auth/refresh
   Body: { refresh_token }
   Returns: New access_token (extends session)

4. LOGOUT
   POST /auth/logout
   Invalidates refresh_token, clears session

5. OAUTH (Optional)
   GET /auth/google/callback?code={code}
   GET /auth/apple/callback?code={code}
```

**Token Strategy:**
- Access tokens: JWT, 15-minute expiry
- Refresh tokens: Stored in secure HTTP-only cookies
- Device fingerprinting: Hash of device info + IP in token claims
- Revocation: Maintain blacklist for revoked tokens (Redis TTL)

### 6.2 Authorization

**Scope-Based Access:**
```
- `read:profile` — View own profile
- `write:profile` — Edit own profile
- `read:leaderboard` — View leaderboards
- `submit:score` — Submit stage completions
- `write:cosmetics` — Equip/unequip cosmetics
- `write:friends` — Manage friendships
- `admin:review` — Review flagged content (staff only)
```

**Rate Limiting:**
- 100 requests/min per user (global)
- 10 score submissions/min (anti-spam)
- 5 login attempts/5min per IP (brute-force protection)

### 6.3 Data Privacy (GDPR/CCPA)

**Data Retention:**
- Active accounts: Keep indefinitely
- Deleted accounts: Anonymize after 30 days
- Event logs: Retain 6 months
- Cheat flags: Retain 1 year

**GDPR Endpoints:**
```
GET /gdpr/export  [AUTH]
  Returns: ZIP with all user data (JSON)

DELETE /gdpr/erase  [AUTH]
  Anonymizes user record, deletes PII
  Retains: Anonymized leaderboard scores (for statistical integrity)

POST /gdpr/restrict-processing
  Flag account for restricted processing (no marketing, minimal tracking)
```

---

## 7. INFRASTRUCTURE & DEPLOYMENT

### 7.1 Recommended Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    CLIENT LAYER                         │
│         (Unity/Unreal Client + Web Dashboard)           │
└────────────────────────┬────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────┐
│                  CDN + API GATEWAY                       │
│              (CloudFlare / AWS API Gateway)              │
└────────────────────────┬────────────────────────────────┘
                         │
        ┌────────────────┼────────────────┐
        ↓                ↓                ↓
    ┌────────┐     ┌──────────┐    ┌─────────────┐
    │ Node.js│     │ Node.js  │    │  Monitoring │
    │Replica1│     │Replica2  │    │  (DataDog)  │
    └─┬──────┘     └──┬───────┘    └─────────────┘
      │               │
      └───────┬───────┘
              ↓
        ┌─────────────────────────────────────────┐
        │     PostgreSQL (Primary + Replicas)     │
        │ (CloudSQL / RDS Multi-AZ, daily backup) │
        └─────────────────────────────────────────┘
              ↓
        ┌─────────────────────────────────────────┐
        │  Redis (ElastiCache / MemoryStore)      │
        │  - Leaderboards (sorted sets)           │
        │  - Sessions (key-value)                 │
        │  - Rate limits (counters)               │
        │  - Cache (5-10 min TTL)                 │
        └─────────────────────────────────────────┘
              ↓
        ┌─────────────────────────────────────────┐
        │  Message Queue (Bull/RabbitMQ)          │
        │  - Async: Score validation              │
        │  - Notifications                        │
        │  - Analytics batch processing           │
        └─────────────────────────────────────────┘
```

### 7.2 Deployment Targets

| Environment | Specs | Use Case |
|-------------|-------|----------|
| **Development** | Single node, SQLite | Local testing |
| **Staging** | 2 replicas, PostgreSQL, Redis | Pre-release validation |
| **Production** | 3+ replicas, CloudSQL HA, ElastiCache, CDN | Live game |

**Deployment Pipeline:**
```
1. Developer pushes to main branch
2. CI/CD runs tests + security scan
3. Auto-deploy to staging (canary: 5% traffic)
4. Manual promotion to production (blue-green)
5. Gradual rollout: 10% → 50% → 100%
```

### 7.3 Monitoring & Alerting

**Key Metrics:**
- API response time (p50, p95, p99)
- Database query time (slow query log)
- Leaderboard update latency
- Error rates (4xx, 5xx)
- Cheat flag detection rate
- Active users / concurrent sessions

**Alerts (PagerDuty):**
- API error rate >1% for 5 min
- Database CPU >80% for 10 min
- Score validation failing >10% of submissions
- Redis memory >90%

---

## 8. IMPLEMENTATION ROADMAP

### Phase 1 (Weeks 1-2): Core Foundation
- [ ] Database schema + migrations
- [ ] User auth + sessions
- [ ] Basic API scaffold (Express/FastAPI)
- [ ] JWT middleware

### Phase 2 (Weeks 3-4): Leaderboards & Storage
- [ ] Leaderboard schema + Redis integration
- [ ] Save state schema + checkpoint system
- [ ] Score submission endpoint + basic validation
- [ ] Cosmetics inventory system

### Phase 3 (Weeks 5-6): Social Features
- [ ] Friend system + invite codes
- [ ] Party lobbies + matchmaking
- [ ] Notifications + real-time updates (WebSocket)

### Phase 4 (Weeks 7-8): Anti-Cheat & Monitoring
- [ ] Score validation pipeline
- [ ] Anomaly detection (statistical)
- [ ] Logging + analytics infrastructure
- [ ] Admin review dashboard

### Phase 5 (Weeks 9+): Polish & Scale
- [ ] Battle pass implementation
- [ ] Shop + in-game currency
- [ ] Mobile push notifications
- [ ] Performance optimization + load testing

---

## 9. TESTING STRATEGY

### 9.1 Unit Tests
- Score validation logic (edge cases)
- Cosmetics acquisition rules
- Friend request logic (cycles, blocks)

### 9.2 Integration Tests
- Full score submission → leaderboard update flow
- Party creation → completion → results persistence
- Save state sync across devices

### 9.3 Load Tests
- Leaderboard queries: 100k concurrent reads
- Score submissions: 1000 QPS
- Notification delivery: 50k/sec

### 9.4 Security Tests
- SQLi injection (ORM + parameterized queries)
- JWT token tampering
- Rate limit bypass
- GDPR data export completeness

---

## 10. SUCCESS METRICS

| Metric | Target | Notes |
|--------|--------|-------|
| **API Availability** | 99.9% | 4-hour SLA on incidents |
| **Score Validation Latency** | <500ms | P95 |
| **Leaderboard Load Time** | <300ms | Top 100, cached |
| **Cheat Detection Rate** | >95% | Precision on manual review |
| **User Retention Day 1** | >40% | Return rate |
| **Friend System Adoption** | >60% | Of active users |
| **Battle Pass Completion** | >30% | Of purchasers |

---

## APPENDIX A: Code Examples

### Example: Score Validation (TypeScript)

```typescript
import { FastifyRequest, FastifyReply } from 'fastify';
import { pool } from './db';
import { redis } from './cache';

interface ScoreSubmission {
  stage_id: number;
  completion_time_ms: number;
  hazards_hit: number;
  score: number;
  character_used: string;
}

async function validateAndSubmitScore(
  req: FastifyRequest,
  reply: FastifyReply,
  submission: ScoreSubmission
) {
  const userId = req.user.id;

  // 1. Load stage config
  const stageConfig = stages[submission.stage_id];
  if (!stageConfig) {
    return reply.badRequest('Invalid stage_id');
  }

  // 2. Rate limit check
  const recentCount = await redis.get(`score_submit:${userId}:${submission.stage_id}`);
  if (recentCount && recentCount >= 5) {
    return reply.status(429).send({ error: 'Rate limit exceeded' });
  }

  // 3. Basic bounds validation
  if (
    submission.completion_time_ms < stageConfig.minTime ||
    submission.completion_time_ms > stageConfig.maxTime
  ) {
    return reply.badRequest('Time out of bounds');
  }

  if (
    submission.hazards_hit < stageConfig.minHazards ||
    submission.hazards_hit > stageConfig.maxHazards
  ) {
    return reply.badRequest('Hazard count out of bounds');
  }

  // 4. Check cosmetic ownership
  const cosmetic = await pool.query(
    `SELECT 1 FROM user_cosmetics_inventory
     WHERE user_id = $1 AND cosmetic_id = (
       SELECT id FROM cosmetic_items WHERE character_id = $2
     )`,
    [userId, submission.character_used.split('_')[0]]
  );

  if (cosmetic.rows.length === 0) {
    return reply.forbidden('Character not owned');
  }

  // 5. Submit and validate
  const result = await pool.query(
    `INSERT INTO stage_submissions
     (user_id, stage_id, completion_time_ms, hazards_hit, score, character_used, validated)
     VALUES ($1, $2, $3, $4, $5, $6, true)
     RETURNING id`,
    [userId, submission.stage_id, submission.completion_time_ms, submission.hazards_hit, submission.score, submission.character_used]
  );

  // 6. Check for anomalies (async)
  checkForAnomalies(userId, submission).catch(console.error);

  // 7. Update leaderboards
  await updateLeaderboards(userId, submission);

  reply.send({ success: true, submission_id: result.rows[0].id });
}

async function checkForAnomalies(userId: string, submission: ScoreSubmission) {
  const stats = await pool.query(
    `SELECT AVG(completion_time_ms) as mean, STDDEV(completion_time_ms) as stddev
     FROM stage_submissions
     WHERE user_id = $1 AND stage_id = $2`,
    [userId, submission.stage_id]
  );

  const { mean, stddev } = stats.rows[0];
  if (!mean || !stddev) return; // Not enough history

  const zScore = Math.abs((submission.completion_time_ms - mean) / stddev);
  if (zScore > 5) {
    await pool.query(
      `INSERT INTO cheat_flags (user_id, flag_type, severity, z_score, details)
       VALUES ($1, 'time_anomaly', 'medium', $2, $3)`,
      [userId, zScore, JSON.stringify({ threshold: 5, submission })]
    );
  }
}

async function updateLeaderboards(userId: string, submission: ScoreSubmission) {
  // Update global leaderboard in Redis
  await redis.zadd(
    `leaderboard:global:${submission.stage_id}`,
    submission.score,
    userId
  );

  // Trim to top 1000
  await redis.zremrangebyrank(
    `leaderboard:global:${submission.stage_id}`,
    0,
    -1001
  );

  // Update friend leaderboards (async)
  const friends = await getFriendsOfUser(userId);
  for (const friendId of friends) {
    await redis.zadd(
      `leaderboard:friend:${friendId}`,
      submission.score,
      userId
    );
  }
}
```

---

## APPENDIX B: Database Migration Example

```sql
-- Migration: 001_initial_schema.sql

BEGIN;

-- Users
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(32) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    account_status VARCHAR(16) DEFAULT 'active',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_users_email ON users(email);

-- User save state
CREATE TABLE user_save_state (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    current_stage INT DEFAULT 1,
    battle_pass_level INT DEFAULT 1,
    cosmetics_equipped JSONB DEFAULT '{}',
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Cosmetics
CREATE TABLE cosmetic_items (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    character_id VARCHAR(64) NOT NULL,
    rarity VARCHAR(16) NOT NULL
);

CREATE TABLE user_cosmetics_inventory (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    cosmetic_id VARCHAR(64) NOT NULL REFERENCES cosmetic_items(id),
    acquired_at TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, cosmetic_id)
);

-- Leaderboards
CREATE TABLE leaderboard_entries (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    stage_id INT NOT NULL,
    rank INT NOT NULL,
    score INT NOT NULL,
    completion_time_ms BIGINT NOT NULL,
    completed_at TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE(stage_id, user_id)
);

CREATE INDEX idx_leaderboard_rank ON leaderboard_entries(stage_id, rank);

COMMIT;
```

---

## CONCLUSION

This specification provides a complete backend architecture for Scientist Run with:

✅ **Scalable leaderboards** (global, friend, stage-specific)
✅ **Social systems** (invites, friends, party lobbies)
✅ **Robust progression** (save states, cosmetics, battle pass)
✅ **Anti-cheat framework** (validation, anomaly detection, enforcement)
✅ **GDPR-compliant database** (data privacy, retention policies)

**Next Steps:**
1. Assign backend lead
2. Set up development environment (PostgreSQL, Redis, Node.js)
3. Begin Phase 1 (schema + auth)
4. Weekly sync with design/gameplay teams for spec clarifications

---

**Document Owner:** Backend Engineering Team
**Last Review:** 2026-05-05
**Next Review:** After Phase 2 completion
