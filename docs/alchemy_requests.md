# Alchemy Requests System

## Overview

Alchemy requests are the primary driver of gameplay in Equivalent Exchange. Players receive requests from various sources (towns, merchants, scholars, etc.) and must fulfill them using ETL processes. Requests scale in complexity and unlock new content as players progress.

## Request System Architecture

### Request Generation

**Factors Influencing Generation**:
- Player level
- Unlocked alchemy arts
- Completed request history
- Current progression state
- Available data sources

**Generation Algorithm**:
1. Determine base difficulty from player level
2. Select appropriate alchemy art category
3. Choose data sources (tables, APIs, files)
4. Generate specific requirements
5. Calculate complexity score
6. Format as thematic request text

### Request Categories

#### 1. Town Requests
**Difficulty**: Beginner to Intermediate
**Source**: Local townspeople, village needs
**Characteristics**:
- Simple, clear requirements
- Single-table operations common
- Tutorial-friendly
- Low stakes

**Example**:
> "The village baker needs a list of all flour-related ingredients in stock. Please deliver this list sorted by quantity, showing only items with more than 5 units available."

#### 2. Merchant Requests
**Difficulty**: Intermediate
**Source**: Merchants, traders, shopkeepers
**Characteristics**:
- Economic focus (transactions, costs, profits)
- Multiple tables often involved
- Business logic required
- Time-sensitive sometimes

**Example**:
> "The merchant guild requires a monthly sales report. Show all transactions from the last 30 days, grouped by merchant, with total sales and average transaction value. Sort by total sales descending."

#### 3. Scholar Requests
**Difficulty**: Intermediate to Advanced
**Source**: Researchers, academics, libraries
**Characteristics**:
- Complex analysis required
- Data relationships important
- Research-oriented
- Multiple steps common

**Example**:
> "The academy needs research data on ingredient rarity distribution. Analyze all ingredients, group by rarity level, and calculate the percentage distribution. Include average cost per rarity category."

#### 4. Noble Requests
**Difficulty**: Advanced
**Source**: Nobility, high-ranking officials
**Characteristics**:
- High-stakes requests
- Complex multi-step processes
- Quality requirements strict
- Generous rewards

**Example**:
> "The royal court requires a comprehensive inventory audit. Cross-reference current inventory with transaction history, identify discrepancies, flag items with unusual activity patterns, and generate a detailed report with recommendations."

#### 5. Guild Requests
**Difficulty**: Advanced to Expert
**Source**: Professional guilds, organizations
**Characteristics**:
- Automation-focused
- Recurring processes
- Efficiency important
- Multi-source data

**Example**:
> "The Alchemist's Guild needs an automated daily report system. Extract transaction data from the last 24 hours, combine with inventory levels, calculate reorder recommendations, and deliver formatted reports to both the guild master and warehouse manager."

## Request Types

### 1. Simple Extraction
**Complexity**: Low
**Skills**: Basic SELECT, filtering
**Example**: "Show all ingredients in the 'Herb' category"

**Requirements**:
- Single table
- Basic filtering
- Simple output

### 2. Filtered Extraction
**Complexity**: Low-Medium
**Skills**: WHERE clauses, conditions
**Example**: "List all expensive ingredients (cost > 50) purchased this month"

**Requirements**:
- Single or multiple filters
- Date/value comparisons
- Logical operators

### 3. Aggregated Data
**Complexity**: Medium
**Skills**: GROUP BY, aggregate functions
**Example**: "Calculate total sales per merchant for the last quarter"

**Requirements**:
- Aggregation functions (SUM, COUNT, AVG)
- Grouping
- Sorting results

### 4. Joined Data
**Complexity**: Medium-High
**Skills**: JOIN operations, relationships
**Example**: "Show ingredient names with their current inventory levels and last purchase date"

**Requirements**:
- Multiple tables
- Join conditions
- Relationship understanding

### 5. Transformed Data
**Complexity**: Medium-High
**Skills**: Calculations, type conversions
**Example**: "Convert all prices to a new currency and apply a 10% discount"

**Requirements**:
- Data transformations
- Calculations
- Type conversions
- Formatting

### 6. Multi-Step Process
**Complexity**: High
**Skills**: Complex ETL pipelines
**Example**: "Extract sales data, calculate trends, identify anomalies, and generate formatted reports for multiple recipients"

**Requirements**:
- Multiple transformation steps
- Conditional logic
- Multiple outputs
- Error handling

## Difficulty Scaling

### Base Difficulty Calculation

```
base_difficulty = player_level * difficulty_multiplier
```

**Difficulty Multipliers**:
- Town Requests: 0.5
- Merchant Requests: 0.75
- Scholar Requests: 1.0
- Noble Requests: 1.5
- Guild Requests: 2.0

### Complexity Factors

**Table Count**:
- 1 table: +0 complexity
- 2-3 tables: +1 complexity
- 4+ tables: +2 complexity

**Operation Complexity**:
- Simple SELECT: +0
- Filtering: +1
- Aggregation: +2
- Joins: +2
- Transformations: +2
- Multi-step: +3

**Data Volume**:
- Small (< 100 rows): +0
- Medium (100-1000 rows): +1
- Large (1000+ rows): +2

**Time Constraints**:
- No time limit: +0
- Generous time: +1
- Tight deadline: +2

### Final Difficulty Score

```
final_difficulty = base_difficulty + table_complexity + operation_complexity + volume_complexity + time_complexity
```

## Success/Failure Criteria

### Success Conditions

**Must Meet**:
1. All specified requirements fulfilled
2. Correct data format
3. All requested columns present
4. Correct sorting/ordering
5. Accurate calculations
6. Delivered to correct destination

**Quality Checks**:
- Data completeness (no missing required fields)
- Data accuracy (values match requirements)
- Format compliance (matches specification)
- Performance (completes in reasonable time)

### Failure Conditions

**Automatic Failure**:
- Missing required columns
- Incorrect data format
- Transformation errors
- Delivery failure
- Time limit exceeded (if applicable)

**Partial Success**:
- Most requirements met but minor issues
- Correct logic but formatting problems
- Right data but wrong destination

**Failure Feedback**:
- Clear error messages
- Highlight specific issues
- Suggest corrections
- Show expected vs. actual results

## Rewards and Progression

### Reward Types

#### Gold/Currency
- Base reward based on difficulty
- Bonus for speed/efficiency
- Quality bonuses
- Completion streak bonuses

#### Experience Points
- Level progression
- Art-specific XP
- Mastery points
- Skill development

#### Unlocks
- New runes (functions)
- New alchemy arts
- New request types
- New data sources
- New room areas

#### Reputation
- Category-specific reputation
- Merchant relationships
- Scholar recognition
- Noble favor

### Progression System

**Level Progression**:
- XP from completed requests
- Level unlocks new content
- Difficulty scales with level
- New arts available at milestones

**Art Progression**:
- Practice with specific arts
- Mastery levels per art
- Unlock advanced techniques
- Specialization bonuses

**Request Unlocks**:
- Complete requests to unlock new categories
- Higher difficulty requests unlock at higher levels
- Special requests unlock through achievements

## Request Examples

### Beginner Examples

**Request 1**: Simple List
> "The apothecary needs a list of all ingredients. Show the name and cost of each ingredient."

**Skills**: Basic SELECT, column selection

**Request 2**: Basic Filter
> "Find all ingredients that cost more than 20 gold pieces."

**Skills**: WHERE clause, comparison operators

**Request 3**: Date Filter
> "Show all transactions from the last week."

**Skills**: Date filtering, date functions

### Intermediate Examples

**Request 4**: Aggregation
> "Calculate the total value of all ingredients in stock."

**Skills**: SUM function, JOIN, calculations

**Request 5**: Grouping
> "Group ingredients by category and show the count and average cost for each category."

**Skills**: GROUP BY, COUNT, AVG, aggregation

**Request 6**: Multi-Table Join
> "Show ingredient names with their current inventory levels and the merchant who last supplied them."

**Skills**: JOIN operations, multiple tables

### Advanced Examples

**Request 7**: Complex Analysis
> "Analyze transaction patterns. For each merchant, calculate total sales, average transaction value, number of transactions, and identify the most profitable month. Flag any merchants with declining sales trends."

**Skills**: Multiple aggregations, date analysis, trend detection, conditional logic

**Request 8**: Multi-Step Process
> "Extract all rare ingredient transactions, calculate profit margins, identify top performers, generate a formatted report, and deliver to both the merchant guild and the royal treasurer."

**Skills**: Complex ETL pipeline, multiple transformations, multiple outputs, formatting

**Request 9**: Real-Time Processing
> "Set up an automated system that monitors inventory levels, triggers alerts when stock falls below threshold, calculates reorder quantities based on historical patterns, and sends purchase recommendations to suppliers."

**Skills**: Automation, real-time processing, predictive analysis, workflow orchestration

## Request Generation Algorithm

### Step-by-Step Process

1. **Determine Context**
   - Player level
   - Available arts
   - Completed requests
   - Current progression

2. **Select Category**
   - Weighted random based on player level
   - Ensure variety
   - Consider recent requests

3. **Choose Complexity**
   - Base on player level
   - Add randomness for variety
   - Ensure challenge appropriate

4. **Select Data Sources**
   - Choose relevant tables
   - Consider relationships
   - Match complexity level

5. **Generate Requirements**
   - Specific columns needed
   - Filtering conditions
   - Transformation requirements
   - Output format

6. **Format Request Text**
   - Thematic language
   - Clear requirements
   - Engaging narrative
   - Alchemy-themed

7. **Calculate Rewards**
   - Base on difficulty
   - Category multipliers
   - Quality bonuses
   - Time bonuses (if applicable)

## Special Request Types

### Tutorial Requests
- Guided step-by-step
- Highlighted UI elements
- Explanatory text
- Cannot fail (allows retry)

### Challenge Requests
- Time-limited
- Resource constraints
- Multiple solutions possible
- Leaderboard integration (future)

### Daily Requests
- Recurring daily
- Special rewards
- Unique challenges
- Community goals (future)

### Story Requests
- Narrative-driven
- Unlock story content
- Character interactions
- World-building

---

*The request system drives player engagement and progression. Well-designed requests provide clear goals, appropriate challenge, and satisfying rewards while teaching ETL concepts naturally.*

