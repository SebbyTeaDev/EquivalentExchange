# Database Structure and Default Data

## Overview

Equivalent Exchange starts with a default "Alchemic Database" containing sample data similar to real-world free example databases (like Northwind, Chinook, etc.). This database provides the foundation for early requests and serves as a learning tool.

## Database Philosophy

### Default Database Concept

Just as real-world developers learn with sample databases like:
- **Northwind**: Classic business database
- **Chinook**: Music store database
- **Sakila**: DVD rental database

Equivalent Exchange provides an **Alchemic Database** with:
- Familiar data structures
- Realistic relationships
- Progressive complexity
- Expandable schema

### Alchemic Theme Integration

Real-world database concepts are reimagined:
- **Tables** → Alchemical ingredient collections
- **Rows** → Individual ingredients/items
- **Columns** → Properties of ingredients
- **Relationships** → Alchemical affinities
- **Queries** → Rune combinations
- **Indexes** → Alchemical catalogs

## Default Database Schema

### Core Tables

#### 1. Ingredients Table
**Purpose**: Base alchemical ingredients available for transformations

**Schema**:
```sql
ingredients (
    ingredient_id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    base_cost DECIMAL(10,2),
    rarity VARCHAR(20),
    description TEXT,
    discovered_date DATE,
    source_location VARCHAR(100)
)
```

**Sample Data**:
- Common ingredients: Herbs, minerals, basic reagents
- Uncommon: Rare plants, refined materials
- Rare: Crystallized essences, ancient artifacts
- Legendary: Mythical components (unlocked later)

**Example Rows**:
```
1, "Moonlight Petal", "Herb", 5.00, "Common", "Gathered under full moon", "2024-01-15", "Moonlit Grove"
2, "Dragon Scale Fragment", "Mineral", 150.00, "Rare", "Shed from ancient dragons", "2024-02-03", "Dragon's Lair"
3, "Essence of Time", "Essence", 500.00, "Legendary", "Captured temporal energy", NULL, "Temporal Rift"
```

#### 2. Recipes Table
**Purpose**: Alchemical recipes combining ingredients

**Schema**:
```sql
recipes (
    recipe_id INTEGER PRIMARY KEY,
    recipe_name VARCHAR(100) NOT NULL,
    difficulty_level INTEGER,
    required_art VARCHAR(50),
    result_type VARCHAR(50),
    description TEXT,
    created_date DATE
)
```

**Sample Data**:
- Basic recipes: Simple combinations
- Advanced recipes: Complex transformations
- Master recipes: Require multiple arts

#### 3. Transactions Table
**Purpose**: Purchase and sale records

**Schema**:
```sql
transactions (
    transaction_id INTEGER PRIMARY KEY,
    transaction_date DATE NOT NULL,
    transaction_type VARCHAR(20), -- 'PURCHASE', 'SALE', 'TRADE'
    ingredient_id INTEGER,
    quantity INTEGER,
    unit_price DECIMAL(10,2),
    total_cost DECIMAL(10,2),
    merchant_id INTEGER,
    FOREIGN KEY (ingredient_id) REFERENCES ingredients(ingredient_id),
    FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
)
```

**Sample Data**:
- Historical transactions
- Various merchants
- Different transaction types
- Date ranges for filtering practice

#### 4. Inventory Table
**Purpose**: Current stock of ingredients

**Schema**:
```sql
inventory (
    inventory_id INTEGER PRIMARY KEY,
    ingredient_id INTEGER NOT NULL,
    quantity INTEGER DEFAULT 0,
    location VARCHAR(50),
    last_updated DATE,
    FOREIGN KEY (ingredient_id) REFERENCES ingredients(ingredient_id)
)
```

**Sample Data**:
- Current stock levels
- Multiple storage locations
- Update timestamps
- Low stock indicators

#### 5. Merchants Table
**Purpose**: Information about merchants and vendors

**Schema**:
```sql
merchants (
    merchant_id INTEGER PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    specialty VARCHAR(50),
    reputation INTEGER, -- 1-10 scale
    established_date DATE
)
```

**Sample Data**:
- Various merchant types
- Different locations
- Specializations
- Reputation levels

#### 6. Alchemy_Arts Table
**Purpose**: Available alchemy arts and their properties

**Schema**:
```sql
alchemy_arts (
    art_id INTEGER PRIMARY KEY,
    art_name VARCHAR(100) NOT NULL,
    unlock_level INTEGER,
    complexity INTEGER, -- 1-10 scale
    description TEXT,
    required_prerequisite VARCHAR(100)
)
```

**Sample Data**:
- Basic arts: Available from start
- Advanced arts: Unlocked through progression
- Master arts: End-game content

### Relationship Diagram

```
ingredients ──┐
              ├──> transactions ───> merchants
              │
              └──> inventory
              
recipes ──> recipe_ingredients ──> ingredients
```

## Data Types and Structures

### Supported Data Types

#### Numeric Types
- **INTEGER**: Whole numbers (IDs, counts, levels)
- **DECIMAL**: Precise decimal numbers (prices, measurements)
- **FLOAT**: Approximate decimal numbers (calculations)

#### Text Types
- **VARCHAR(n)**: Variable-length strings (names, descriptions)
- **TEXT**: Long text fields (detailed descriptions)
- **CHAR(n)**: Fixed-length strings (codes, abbreviations)

#### Date/Time Types
- **DATE**: Date values (transaction dates, discovery dates)
- **TIMESTAMP**: Date and time (detailed timestamps)
- **TIME**: Time values (if needed for time-based operations)

#### Boolean Types
- **BOOLEAN**: True/false values (flags, status indicators)

#### Special Types
- **JSON**: Structured data (for complex nested information)
- **BLOB**: Binary data (if needed for future expansion)

## Progressive Database Expansion

### Starting Database
- **5-7 core tables**: Ingredients, Recipes, Transactions, Inventory, Merchants
- **~100-200 sample rows**: Enough for meaningful queries
- **Simple relationships**: One-to-many, basic foreign keys
- **Common data types**: Focus on basics

### Early Expansion (Level 2-5)
- **Additional tables**: Customers, Orders, Suppliers
- **More complex relationships**: Many-to-many joins
- **Extended data**: More historical records
- **New data types**: JSON, timestamps

### Mid-Game Expansion (Level 6-10)
- **External data sources**: API connections, file imports
- **Real-time data**: Streaming data sources
- **Complex schemas**: Normalized structures
- **Performance considerations**: Indexes, optimization

### Late-Game Expansion (Level 11+)
- **Multiple databases**: Cross-database queries
- **Big data concepts**: Large datasets, partitioning
- **Advanced relationships**: Complex joins, hierarchies
- **Custom schemas**: Player-created structures

## Example Database Queries (As Requests)

### Beginner Requests

**Request 1**: "Show me all ingredients that cost more than 10 gold pieces"
```sql
SELECT * FROM ingredients WHERE base_cost > 10;
```

**Request 2**: "List all transactions from the last 30 days"
```sql
SELECT * FROM transactions 
WHERE transaction_date >= DATE('now', '-30 days');
```

**Request 3**: "What ingredients do we have in stock?"
```sql
SELECT i.name, inv.quantity 
FROM inventory inv
JOIN ingredients i ON inv.ingredient_id = i.ingredient_id
WHERE inv.quantity > 0;
```

### Intermediate Requests

**Request 4**: "Show total sales per merchant for this month"
```sql
SELECT m.merchant_name, SUM(t.total_cost) as total_sales
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
WHERE t.transaction_type = 'SALE'
  AND t.transaction_date >= DATE('now', 'start of month')
GROUP BY m.merchant_id, m.merchant_name
ORDER BY total_sales DESC;
```

**Request 5**: "Find ingredients that are low in stock (less than 10) and expensive (more than 50 gold)"
```sql
SELECT i.name, i.base_cost, inv.quantity
FROM inventory inv
JOIN ingredients i ON inv.ingredient_id = i.ingredient_id
WHERE inv.quantity < 10 AND i.base_cost > 50
ORDER BY i.base_cost DESC;
```

### Advanced Requests

**Request 6**: "Create a report of all rare ingredients purchased in the last quarter, grouped by category"
```sql
SELECT i.category, COUNT(*) as count, SUM(t.total_cost) as total_spent
FROM transactions t
JOIN ingredients i ON t.ingredient_id = i.ingredient_id
WHERE i.rarity = 'Rare'
  AND t.transaction_date >= DATE('now', '-3 months')
  AND t.transaction_type = 'PURCHASE'
GROUP BY i.category
ORDER BY total_spent DESC;
```

## Data Quality and Constraints

### Primary Keys
- Every table has a unique identifier
- Auto-incrementing IDs for new records
- Ensures data integrity

### Foreign Keys
- Relationships enforced at database level
- Prevents orphaned records
- Maintains referential integrity

### Constraints
- **NOT NULL**: Required fields
- **UNIQUE**: No duplicate values
- **CHECK**: Value range validation
- **DEFAULT**: Default values for new records

### Indexes
- Performance optimization
- Faster lookups on common queries
- Automatically created on primary keys
- Player can learn about index optimization

## Sample Data Characteristics

### Realistic Data
- **Variety**: Different categories, types, values
- **Relationships**: Logical connections between tables
- **History**: Historical data for time-based queries
- **Edge Cases**: Null values, empty sets, boundary conditions

### Learning-Focused
- **Clear Patterns**: Obvious relationships for learning
- **Common Scenarios**: Typical use cases
- **Progressive Complexity**: Simple to complex queries
- **Documentation**: Well-documented schema

### Gameplay Integration
- **Request-Ready**: Data supports various request types
- **Expandable**: Easy to add new tables/data
- **Thematic**: Fits alchemy theme
- **Balanced**: Not too easy, not too hard

## Future Database Concepts

### Multi-Source Data
- Combine data from multiple databases
- Cross-database queries
- Data federation concepts

### Real-Time Data
- Streaming data sources
- Live updates
- Event-driven data

### Big Data Concepts
- Large datasets
- Partitioning strategies
- Performance optimization
- Data warehousing concepts

### Custom Schemas
- Player-designed tables
- Custom data structures
- Personal databases
- Shareable schemas

---

*The default database serves as both a learning tool and gameplay foundation. As players progress, they'll work with increasingly complex data structures and multiple data sources.*

