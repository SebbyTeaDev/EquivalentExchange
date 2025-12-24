# Game Loop Mechanics

## Overview

The core game loop of Equivalent Exchange revolves around receiving alchemy requests, navigating the alchemy room to gather information and build solutions, executing ETL processes, and delivering results with satisfying feedback.

## Main Gameplay Cycle

```mermaid
flowchart TD
    Start([Start Game]) --> ReceiveRequest[Receive Alchemy Request]
    ReceiveRequest --> AnalyzeRequest[Analyze Request Requirements]
    AnalyzeRequest --> NavigateLibrary[Navigate to Library Nook]
    NavigateLibrary --> ReviewDocs[Review Documentation & Schema]
    ReviewDocs --> NavigateCorner[Navigate to Alchemy Corner]
    NavigateCorner --> ExtractPhase[Extract Phase: Identify Data Sources]
    ExtractPhase --> TransformPhase[Transform Phase: Build Rune Combination]
    TransformPhase --> CreateFlow[Create Pseudo-Query/Automation Flow]
    CreateFlow --> LoadPhase[Load Phase: Validate & Format Result]
    LoadPhase --> Submit[Submit to Requester]
    Submit --> Feedback{Success?}
    Feedback -->|Yes| SuccessEffects[Balatro-Style Success Effects]
    Feedback -->|No| FailureEffects[Failure Feedback]
    SuccessEffects --> Rewards[Receive Rewards & Feedback]
    FailureEffects --> Retry{Retry?}
    Retry -->|Yes| NavigateCorner
    Retry -->|No| ReceiveRequest
    Rewards --> Unlock[Unlock New Arts/Abilities]
    Unlock --> Progression[Update Progression]
    Progression --> NextRequest{More Requests?}
    NextRequest -->|Yes| ReceiveRequest
    NextRequest -->|No| End([End Session])
```

## Detailed Phase Breakdown

### 1. Request Reception

**Trigger**: New alchemy request arrives from town/area

**Player Actions**:
- View request details
- Understand requirements
- Assess difficulty
- Check available resources

**System Actions**:
- Generate request based on player level
- Select appropriate alchemy art category
- Calculate difficulty scaling
- Present request in clear, thematic language

**Example Request**:
> "The town merchant needs a list of all ingredients purchased in the last moon cycle, sorted by cost, showing only those above 10 gold pieces. Please deliver this to the market square."

### 2. Library Nook Phase

**Purpose**: Gather information needed to solve the request

**Player Actions**:
- Navigate to Library Nook (room view transition)
- Browse available database schemas
- Review table structures and relationships
- Check documentation for available runes (functions)
- Understand data types and constraints

**System Actions**:
- Display relevant schema information
- Highlight tables mentioned in request
- Show available transformation runes
- Provide examples and documentation

**Key Information Available**:
- Table names and structures
- Column names and data types
- Relationships between tables
- Available rune (function) documentation
- Example queries and transformations

### 3. Alchemy Corner Phase

**Purpose**: Build the transformation solution

**Player Actions**:
- Navigate to Alchemy Corner (room view transition)
- Select data source (Extract)
- Place and combine runes (functions) to create transformation chain
- Order items and runes correctly
- Create visual flow representation
- Preview transformation result

**System Actions**:
- Validate rune combinations
- Check data flow logic
- Provide real-time feedback
- Show preview of transformation result
- Highlight errors or warnings

**Rune Combination Example**:
```
[Extract: ingredients_table] 
  → [Filter: purchase_date > last_moon_cycle]
  → [Filter: cost > 10]
  → [Sort: cost DESC]
  → [Select: ingredient_name, cost, purchase_date]
  → [Load: market_square_delivery]
```

### 4. Execution Phase

**Purpose**: Run the transformation and deliver results

**Player Actions**:
- Execute the transformation flow
- Watch the process unfold (with satisfying visuals)
- Review results
- Submit to requester

**System Actions**:
- Execute ETL process
- Validate data quality
- Check against request requirements
- Generate success/failure feedback
- Apply Balatro-style effects

**Success Criteria**:
- All request requirements met
- Data format matches specification
- No errors in transformation
- Result delivered to correct destination

### 5. Feedback Phase

**Purpose**: Provide satisfying feedback and progression

**Success Feedback** (Balatro-inspired):
- Screen shake on completion
- Particle effects
- Satisfying sound effects
- Card-like UI elements animate
- Score/completion display
- Reward presentation

**Failure Feedback**:
- Clear error messages
- Highlight where transformation failed
- Suggest corrections
- Option to retry

**Rewards**:
- Gold/currency
- Experience points
- New runes (functions) unlocked
- Alchemy art progression
- New request types available

## State Transitions

### Game States

1. **MENU**: Main menu, settings, progression overview
2. **REQUEST_VIEW**: Viewing active requests
3. **LIBRARY_NOOK**: In Library Nook view
4. **ALCHEMY_CORNER**: In Alchemy Corner view
5. **EXECUTING**: Transformation in progress
6. **FEEDBACK**: Success/failure feedback screen
7. **PAUSED**: Game paused

### State Flow

```
MENU → REQUEST_VIEW → LIBRARY_NOOK → ALCHEMY_CORNER → EXECUTING → FEEDBACK → REQUEST_VIEW
                                                                    ↓
                                                              (Retry/Continue)
```

## Request Generation System

### Request Types

1. **Simple Extraction**: Basic SELECT queries
2. **Filtered Extraction**: SELECT with WHERE conditions
3. **Aggregated Data**: SUM, COUNT, AVG operations
4. **Joined Data**: Multiple table relationships
5. **Transformed Data**: Data type conversions, calculations
6. **Multi-Step Process**: Complex ETL pipelines

### Difficulty Scaling

**Factors**:
- Player level
- Alchemy art complexity
- Number of tables involved
- Transformation complexity
- Data volume

**Formula**: `difficulty = base_difficulty + (level - 1) * scaling_rate + art_complexity`

### Request Categories

- **Town Requests**: Basic, tutorial-friendly
- **Merchant Requests**: Economic data, transactions
- **Scholar Requests**: Complex analysis, research data
- **Noble Requests**: High-stakes, complex transformations
- **Guild Requests**: Multi-step processes, automation

## Player Action Flow

### Decision Points

1. **Request Selection**: Choose which request to tackle
2. **Information Gathering**: Decide what to look up in Library Nook
3. **Solution Design**: Plan the transformation in Alchemy Corner
4. **Execution Timing**: When to run the transformation
5. **Retry Decision**: Whether to retry on failure

### Skill Expression

**Beginner Players**:
- Follow tutorials
- Use simple rune combinations
- Rely on examples
- Trial and error

**Advanced Players**:
- Optimize transformation chains
- Combine multiple arts
- Create reusable patterns
- Solve complex requests efficiently

## Feedback and Progression

### Immediate Feedback
- Visual effects during execution
- Real-time validation
- Error highlighting
- Success animations

### Long-term Progression
- Unlock new alchemy arts
- Access to more complex requests
- New runes (functions) available
- Expanded database access
- Advanced room areas

### Progression Tracking
- Completed requests count
- Success rate
- Average completion time
- Unlocked arts
- Mastery levels per art

## Loop Variations

### Tutorial Loop
- Guided requests
- Step-by-step instructions
- Highlighted UI elements
- Simplified feedback

### Challenge Loop
- Time-limited requests
- Resource constraints
- Multiple solutions possible
- Leaderboard integration (future)

### Exploration Loop
- Open-ended requests
- Player-designed transformations
- Sandbox mode
- Creative solutions rewarded

---

*The game loop is designed to be satisfying, educational, and progressively challenging. Each cycle should feel meaningful and provide clear feedback on player progress.*

