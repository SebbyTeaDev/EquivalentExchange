# Core Game Loop Design - Refined

## Overview

The core game loop revolves around a **daily cadence** of requests, with **quality-based scoring** that rewards players for how closely their solution matches the requested data. The system includes both **main tasks** (primary requests) and **side tasks** (optimization puzzles, money-making opportunities).

## Daily Cadence System

### Daily Request Cycle

**Daily Reset**:
- New requests arrive at the start of each day
- Previous day's requests expire (or can be completed for reduced rewards)
- Player has the full day to complete requests
- Day advances after completing requests or manually ending day

**Request Types Per Day**:
- **Main Requests**: 1-3 primary requests (story-driven, progression-focused)
- **Side Tasks**: 3-5 optional tasks (optimization, puzzles, money-making)
- **Special Requests**: Occasional special/event requests

### Daily Structure

```
Day Start
  ↓
New Requests Arrive
  ↓
Player Works on Requests
  ↓
Complete Requests (Main + Side)
  ↓
Day End / Day Advance
  ↓
Rewards & Progression
  ↓
Next Day
```

## Quality-Based Scoring System

### Core Concept

Instead of simple pass/fail, requests are evaluated on **how closely** the delivered data matches the requested data. This creates a spectrum of success:

- **Perfect Match (100%)**: Exact match, maximum rewards
- **Excellent (80-99%)**: Very close, high rewards
- **Good (60-79%)**: Acceptable, moderate rewards
- **Fair (40-59%)**: Partial completion, low rewards
- **Poor (20-39%)**: Significant differences, minimal rewards
- **Failed (0-19%)**: Doesn't meet requirements, no rewards

### Scoring Factors

#### 1. Data Accuracy
- **Column Matching**: All required columns present? Correct names?
- **Row Count**: Does row count match expected? (within tolerance)
- **Data Values**: Do values match expected? (exact or within range)
- **Data Types**: Correct data types for each column?

#### 2. Format Compliance
- **Column Order**: Columns in requested order?
- **Sorting**: Data sorted as requested?
- **Filtering**: Correct filters applied?
- **Formatting**: Numbers, dates formatted correctly?

#### 3. Completeness
- **Required Fields**: All mandatory fields present?
- **Optional Fields**: Bonus for including helpful optional fields
- **Data Quality**: No nulls where not expected, valid ranges

#### 4. Efficiency Bonus
- **Transformation Steps**: Fewer steps = efficiency bonus
- **Performance**: Fast execution = small bonus
- **Elegance**: Clean, logical flow = style bonus

### Scoring Calculation

```
Base Score = (Accuracy × 0.4) + (Format × 0.3) + (Completeness × 0.3)
Efficiency Bonus = up to +10%
Final Score = Base Score + Efficiency Bonus (capped at 100%)
```

### Example Scoring

**Request**: "Get all common ingredients, sorted by cost, showing name and cost"

**Perfect Solution (100%)**:
- All common ingredients included ✓
- Sorted by cost ✓
- Only name and cost columns ✓
- Correct order ✓
→ **100% score, maximum rewards**

**Good Solution (75%)**:
- All common ingredients included ✓
- Sorted by cost ✓
- Has name, cost, AND category (extra column) ⚠️
- Correct order ✓
→ **75% score (penalty for extra column), good rewards**

**Fair Solution (55%)**:
- Most common ingredients (missing 1) ⚠️
- Sorted by cost ✓
- Has name, cost, category ⚠️
- Correct order ✓
→ **55% score (penalty for missing data + extra column), low rewards**

## Request Types

### Main Requests (Primary Tasks)

**Characteristics**:
- Story-driven or progression-focused
- Required for advancing
- Higher stakes
- Better rewards
- More complex requirements

**Examples**:
- "The town council needs a report on all transactions from last month"
- "The merchant guild requires inventory analysis for restocking decisions"
- "The royal alchemist needs data on rare ingredient availability"

**Completion**:
- Must complete to advance story/progression
- Can be completed at any quality level (but better quality = better rewards)
- Time-sensitive (expire at day end or after X days)

### Side Tasks (Optional)

**Characteristics**:
- Optimization puzzles
- Money-making opportunities
- Skill-building exercises
- Optional challenges
- Can be skipped without penalty

**Types**:

#### 1. Optimization Puzzles
- "Find the most efficient way to combine these 3 tables"
- "Minimize transformation steps while maintaining accuracy"
- "Optimize this query for speed"

**Rewards**: Efficiency bonuses, new runes, optimization techniques

#### 2. Money-Making Tasks
- "Merchant needs quick data analysis - pays 50 gold"
- "Scholar wants research data - pays 100 gold + reputation"
- "Noble needs urgent report - pays 200 gold"

**Rewards**: Gold, reputation, sometimes items

#### 3. Skill Challenges
- "Practice: Join 3 tables correctly"
- "Tutorial: Learn advanced filtering"
- "Challenge: Complete in under 2 minutes"

**Rewards**: Experience, skill points, unlocks

#### 4. Exploration Tasks
- "Discover all ingredients in the 'Essence' category"
- "Find the merchant with highest total sales"
- "Identify patterns in transaction data"

**Rewards**: Discovery bonuses, new data insights, lore

## Request Lifecycle

### Request States

1. **New**: Just arrived, available to work on
2. **In Progress**: Player has started working on it
3. **Submitted**: Player submitted a solution (waiting for evaluation)
4. **Completed**: Evaluated and scored
5. **Expired**: Time limit passed (if applicable)

### Request Generation

**Daily Generation**:
- Generate 1-3 main requests based on:
  - Player level
  - Story progression
  - Unlocked arts
  - Previous completions

- Generate 3-5 side tasks based on:
  - Player preferences (if tracked)
  - Available opportunities
  - Current needs (money, experience, etc.)
  - Random variety

**Request Pooling**:
- Some requests can persist across days
- Main requests typically expire at day end
- Side tasks can have longer time limits
- Special requests have unique timing

## Day Management

### Day Structure

**Day Start**:
- New requests arrive
- Previous day's results evaluated
- Rewards distributed
- Progression updated
- New opportunities unlocked

**During Day**:
- Player works on requests
- Can switch between requests
- Can work on multiple simultaneously
- Time passes (optional: real-time or turn-based)

**Day End**:
- Evaluate all submitted requests
- Calculate rewards
- Show day summary
- Advance to next day

### Day Advancement

**Automatic**:
- After completing all main requests
- After manually ending day
- After time limit (if time-based)

**Manual**:
- Player can end day early
- Player can extend day (if allowed)
- Player can pause day (if time-based)

## Rewards System

### Reward Calculation

**Base Rewards** (per request):
```
Gold = base_gold × quality_score × difficulty_multiplier
Experience = base_xp × quality_score × difficulty_multiplier
Reputation = base_reputation × quality_score
```

**Quality Multipliers**:
- Perfect (100%): 1.5x
- Excellent (80-99%): 1.2x
- Good (60-79%): 1.0x
- Fair (40-59%): 0.7x
- Poor (20-39%): 0.4x
- Failed (0-19%): 0.0x

**Bonus Rewards**:
- Efficiency bonus: +10% gold
- Speed bonus: +5% experience (if time-based)
- Elegance bonus: +reputation
- Discovery bonus: +special items

### Daily Rewards

**Day Completion Bonus**:
- Complete all main requests: +50% bonus
- Complete all side tasks: +25% bonus
- Perfect scores on all: +100% bonus

**Streak Bonuses**:
- Consecutive days with all main requests: +10% per day (max +50%)
- Perfect score streak: +5% per day (max +25%)

## Player Experience Flow

### Typical Day

1. **Day Start**: See new requests, plan approach
2. **Library Nook**: Research schemas, understand requirements
3. **Alchemy Corner**: Build transformations for requests
4. **Submit Solutions**: Submit completed requests
5. **Receive Feedback**: See quality scores, understand improvements
6. **Day End**: See summary, receive rewards, advance

### Learning Curve

**Early Days**:
- Simple requests
- Clear requirements
- Tutorial guidance
- Forgiving scoring

**Mid Game**:
- Complex requests
- Multiple requirements
- Quality matters more
- Optimization opportunities

**Late Game**:
- Very complex requests
- High quality expectations
- Efficiency challenges
- Master-level puzzles

## Quality Feedback System

### Immediate Feedback

**On Submission**:
- Quick quality estimate
- Major issues highlighted
- Success indicators

**Detailed Evaluation**:
- Score breakdown (accuracy, format, completeness)
- Specific issues listed
- Suggestions for improvement
- Comparison view (requested vs delivered)

### Learning from Feedback

**Issue Categories**:
- Missing data
- Extra data
- Wrong format
- Incorrect sorting
- Type mismatches
- Relationship errors

**Improvement Suggestions**:
- "Consider filtering by rarity = 'Common'"
- "Sort by cost column, not name"
- "Include only name and cost columns"
- "Use ASC order, not DESC"

## Implementation Considerations

### Data Comparison Algorithm

**Exact Match**:
- Compare row by row
- Compare column by column
- Check data types
- Check values

**Fuzzy Matching**:
- Allow small numerical differences
- Handle rounding
- Consider equivalent formats
- Accept alternative valid solutions

### Performance

**Scoring Efficiency**:
- Cache expected results
- Optimize comparison algorithms
- Batch evaluate multiple requests
- Show progress during evaluation

### Player Feedback

**Visual Feedback**:
- Quality score display
- Color-coded results (green/yellow/red)
- Comparison view
- Improvement suggestions

**Audio Feedback**:
- Success sounds (quality-dependent)
- Error sounds
- Completion fanfare

## Design Goals

### Rewarding Experience

1. **Multiple Success Levels**: Not just pass/fail
2. **Clear Feedback**: Understand what went wrong/right
3. **Improvement Path**: Learn and get better
4. **Variety**: Different types of challenges
5. **Progression**: Feel advancement over time

### Engagement

1. **Daily Cadence**: Regular new content
2. **Choice**: Main vs side tasks
3. **Optimization**: Efficiency challenges
4. **Discovery**: Exploration rewards
5. **Mastery**: Perfect score challenges

---

*This design creates a rewarding loop where players are motivated to improve their solutions, optimize their approaches, and engage with both main progression and optional challenges.*
