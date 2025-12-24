# ETL Mechanics - Extract, Transform, Load

## Overview

The core gameplay of Equivalent Exchange revolves around the three phases of ETL (Extract, Transform, Load). Each phase has distinct mechanics, player interactions, and integration points with the alchemy room system.

## Extract Phase

### Purpose
Pull data from various sources to begin the transformation process.

### Source Types

#### 1. Alchemic Database
- **Default Database**: Pre-populated with sample data
- **Tables**: Ingredients, recipes, transactions, inventory, etc.
- **Access**: Available from the start
- **Schema**: Viewable in Library Nook

#### 2. External APIs
- **Network Weaving Art**: Unlocks API connections
- **Ethereal Threads**: Visual representation of API calls
- **Authentication**: Requires proper runes (API keys, tokens)
- **Rate Limiting**: Some APIs have cooldowns

#### 3. File Sources
- **Local Files**: CSV, JSON, XML files
- **Cloud Storage**: Unlocked with Storage Alchemy art
- **Formats**: Various data formats require different extraction runes

### Extraction Methods

#### Basic Extraction
```
[Extract Rune] → [Source: table_name] → [Output: raw_data]
```

**Player Action**: Select source table from Library Nook reference, place Extract rune in Alchemy Corner

**Visual**: Data flows from source into transformation area

#### Filtered Extraction
```
[Extract Rune] → [Source: table_name] → [Filter Rune: condition] → [Output: filtered_data]
```

**Player Action**: Add Filter rune after Extract, set conditions

**Example Conditions**:
- Date ranges
- Value comparisons
- Text matching
- Null checks

#### Joined Extraction
```
[Extract: table1] ─┐
                   ├→ [Join Rune: join_type] → [Output: joined_data]
[Extract: table2] ─┘
```

**Player Action**: Place multiple Extract runes, connect with Join rune

**Join Types**:
- Inner Join
- Left Join
- Right Join
- Full Outer Join

### Data Validation

**Automatic Checks**:
- Source exists and is accessible
- Required columns present
- Data types match expectations
- No connection errors

**Player Feedback**:
- Green checkmark: Valid
- Yellow warning: Potential issues
- Red error: Blocking problem

### Error Handling

**Common Errors**:
- **Source Not Found**: Table/API/file doesn't exist
- **Connection Failed**: Network or access issues
- **Invalid Schema**: Structure mismatch
- **Permission Denied**: Insufficient access rights

**Recovery**:
- Clear error messages
- Suggestions for fixes
- Option to retry
- Alternative source suggestions

### Integration with Library Nook

**During Extract Phase**:
- Browse available sources
- Check table schemas
- Review column names and types
- Understand relationships
- See example data

**Workflow**:
1. Receive request mentioning data sources
2. Navigate to Library Nook
3. Review relevant table schemas
4. Note column names and types needed
5. Navigate to Alchemy Corner
6. Place Extract runes with correct sources

## Transform Phase

### Purpose
Apply alchemical transformations to data using runes (functions) and items in the Alchemy Corner.

### Rune (Function) System

#### Basic Runes

**Filter Rune**
- **Function**: WHERE clause equivalent
- **Input**: Data stream
- **Output**: Filtered data stream
- **Parameters**: Condition (column, operator, value)

**Sort Rune**
- **Function**: ORDER BY equivalent
- **Input**: Data stream
- **Output**: Sorted data stream
- **Parameters**: Column(s), direction (ASC/DESC)

**Select Rune**
- **Function**: Column selection
- **Input**: Data stream
- **Output**: Selected columns only
- **Parameters**: Column names to include

**Aggregate Runes**
- **Sum Rune**: SUM(column)
- **Count Rune**: COUNT(rows)
- **Average Rune**: AVG(column)
- **Min/Max Runes**: MIN/MAX(column)
- **Group By Rune**: GROUP BY equivalent

#### Advanced Runes

**Transform Rune**
- **Function**: Data type conversion, calculations
- **Input**: Data stream
- **Output**: Transformed data stream
- **Parameters**: Transformation formula

**Merge Rune**
- **Function**: Combine multiple data streams
- **Input**: Multiple data streams
- **Output**: Merged data stream
- **Parameters**: Merge strategy

**Split Rune**
- **Function**: Divide data stream into multiple outputs
- **Input**: Single data stream
- **Output**: Multiple data streams
- **Parameters**: Split conditions

**Validate Rune**
- **Function**: Data quality checks
- **Input**: Data stream
- **Output**: Validated data stream
- **Parameters**: Validation rules

### Combining Runes

#### Linear Chain
```
[Extract] → [Filter] → [Sort] → [Select] → [Load]
```

**Visual**: Runes connected in sequence, data flows left to right

#### Branching Chains
```
[Extract] → [Split] ─┬→ [Filter A] → [Transform A] ─┐
                     │                                ├→ [Merge] → [Load]
                     └→ [Filter B] → [Transform B] ─┘
```

**Use Case**: Process different subsets of data differently, then combine

#### Parallel Processing
```
[Extract A] ─┐
             ├→ [Join] → [Transform] → [Load]
[Extract B] ─┘
```

**Use Case**: Combine data from multiple sources

### Item Placement and Ordering

#### Rune Placement Rules
- Runes must be placed on valid connection points
- Input/output types must match
- Cannot create circular dependencies
- Must have clear start (Extract) and end (Load)

#### Visual Flow Representation
- **Connections**: Lines between runes show data flow
- **Colors**: Different colors for different data types
- **Animation**: Data particles flow along connections
- **Feedback**: Runes glow when active, pulse on errors

#### Ordering Importance
- Order matters: Filter before Sort for efficiency
- Some runes require specific positions
- System validates logical flow
- Warnings for suboptimal ordering

### Pseudo-Query/Automation Flow Creation

#### Visual Query Builder
Players create transformations visually rather than writing code:

**Example Request**: "Get all expensive ingredients from last month, sorted by cost"

**Visual Flow**:
```
[Extract: ingredients] 
  → [Filter: purchase_date >= last_month_start]
  → [Filter: cost > expensive_threshold]
  → [Sort: cost DESC]
  → [Select: name, cost, purchase_date]
```

#### Automation Flow
For complex, multi-step processes:

**Example**: Daily report generation
```
[Extract: daily_transactions]
  → [Transform: calculate_totals]
  → [Validate: check_completeness]
  → [Split] ─┬→ [Format: email_report] → [Load: email_system]
             └→ [Format: database_log] → [Load: audit_database]
```

### Transformation Rules

#### Data Type Compatibility
- **String Operations**: Concatenation, substring, formatting
- **Numeric Operations**: Math, rounding, formatting
- **Date Operations**: Parsing, formatting, calculations
- **Boolean Operations**: Logic, comparisons

#### Validation Rules
- **Required Fields**: Ensure critical data present
- **Format Validation**: Email, phone, date formats
- **Range Validation**: Numeric ranges, date ranges
- **Referential Integrity**: Foreign key relationships

#### Error Handling in Transform
- **Null Handling**: Default values, skip rows, error
- **Type Mismatch**: Automatic conversion or error
- **Calculation Errors**: Division by zero, overflow
- **Missing Data**: Skip, default, or fail

### Alchemy Arts Integration

#### Basic Synthesis
- Simple transformations
- Single-table operations
- Basic filtering and sorting

#### Network Weaving
- API data extraction
- Real-time data streams
- Webhook integrations

#### Storage Alchemy
- Database operations
- Complex joins
- Transaction management

#### Process Orchestration
- Multi-step workflows
- Conditional logic
- Error recovery

### Preview and Validation

#### Real-Time Preview
- See transformation result as you build
- Sample data display (first 10 rows)
- Column names and types shown
- Data quality indicators

#### Validation Feedback
- **Green**: Valid transformation
- **Yellow**: Warnings (performance, data quality)
- **Red**: Errors (blocking issues)

#### Execution Preview
- Estimated execution time
- Data volume estimate
- Resource usage prediction
- Success probability

## Load Phase

### Purpose
Deliver transformed data to the requester with proper formatting and validation.

### Target Destinations

#### Database Tables
- **Insert**: Add new records
- **Update**: Modify existing records
- **Upsert**: Insert or update
- **Replace**: Replace entire table

#### File Outputs
- **CSV**: Comma-separated values
- **JSON**: Structured data format
- **XML**: Markup format
- **Excel**: Spreadsheet format

#### API Endpoints
- **POST**: Send data to API
- **PUT**: Update via API
- **Webhook**: Trigger external process

#### Direct Delivery
- **In-Game UI**: Display to requester
- **Notification**: Send summary
- **Report**: Generate formatted report

### Data Formatting

#### Format Options
- **Column Ordering**: Specific column sequence
- **Naming**: Custom column names
- **Formatting**: Number formats, date formats
- **Headers**: Include/exclude headers

#### Quality Checks
- **Completeness**: All required fields present
- **Accuracy**: Data matches request requirements
- **Consistency**: Format matches specification
- **Validity**: Data passes validation rules

### Completion Criteria

#### Success Conditions
1. All request requirements met
2. Data format matches specification
3. No errors in transformation
4. Result delivered to correct destination
5. Data quality checks passed

#### Failure Conditions
- Missing required fields
- Format mismatch
- Transformation errors
- Delivery failure
- Validation failures

### Balatro-Style Satisfying Completion Feedback

#### Visual Effects
- **Screen Shake**: Subtle shake on successful completion
- **Particle Burst**: Confetti-like particles from completion point
- **Card Flip**: Result "card" flips to reveal success
- **Glow Effect**: UI elements glow with success color
- **Scale Animation**: Completion indicator scales up with bounce

#### Audio Feedback
- **Success Sound**: Satisfying chime or fanfare
- **Particle Sound**: Subtle sounds for each particle
- **Layer Sounds**: Multiple audio layers for richness

#### Timing
- **Staggered Effects**: Effects play in sequence for impact
- **Hold Moment**: Brief pause before reward reveal
- **Reward Reveal**: Rewards appear with flourish

#### Example Sequence
1. Transformation completes (0.0s)
2. Screen shake begins (0.0s)
3. Particle burst starts (0.1s)
4. Success sound plays (0.2s)
5. Card flip animation (0.3s)
6. Glow effect intensifies (0.4s)
7. Reward cards appear (0.6s)
8. Score numbers count up (0.8s)

## Integration Between Phases

### Extract → Transform
- Extracted data automatically flows to first transform rune
- Data type information preserved
- Schema available for transform rune selection

### Transform → Load
- Transformed data validated before load
- Format automatically determined or specified
- Quality checks run before delivery

### Error Propagation
- Errors in Extract block Transform
- Errors in Transform block Load
- Clear error messages at each phase
- Option to fix and retry from any phase

## Advanced Concepts

### Streaming Transformations
- Process data in chunks
- Real-time updates
- Progress indicators
- Memory efficient

### Conditional Logic
- IF/THEN/ELSE runes
- Switch/Case logic
- Conditional branching
- Dynamic flow control

### Loops and Iterations
- For-each operations
- Batch processing
- Recursive transformations
- Iterative refinement

---

*ETL mechanics form the core of Equivalent Exchange. Mastery of these phases allows players to solve increasingly complex requests and unlock new alchemy arts.*

