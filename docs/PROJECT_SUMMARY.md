# Equivalent Exchange - Project Summary

**Last Updated**: Current Implementation State  
**Version**: Development Phase

## Project Vision

Equivalent Exchange is a game that gamifies automation, infrastructure, APIs, and modern data management through the lens of alchemy. Players master the arts of equivalent exchange as they progress through increasingly intricate challenges, transforming data through alchemical processes in a mystical medieval setting.

### Core Concept

The game combines:
- **Strategic depth** of auto-battler mechanics
- **Educational value** of real-world ETL (Extract, Transform, Load) concepts
- **Mystical atmosphere** of alchemy and medieval fantasy
- **Satisfying feedback** inspired by Balatro's juicy effects
- **Progressive complexity** through unlockable alchemy arts

### Design Philosophy

> "In alchemy, nothing is created or destroyed - only transformed. The same is true of data."

This philosophy guides every aspect of the game:
- Data flows and transforms, never disappears
- Every transformation has a cost (time, complexity, resources)
- Mastery comes from understanding transformation principles
- Elegant solutions are rewarded over brute force

## Technical Architecture

### Tech Stack

- **Engine**: Godot 4.5.x
- **Language**: GDScript (primary)
- **Rendering**: 2D with 3D effects, pixel-perfect rendering
- **Platform**: Desktop (Windows, Linux, macOS)

### Project Structure

```
EquivalentExchange/
├── project.godot              # Godot project configuration
├── scenes/                    # All game scenes
│   ├── Game.tscn             # Main game scene
│   └── ui/                   # UI scenes
│       ├── CentralAreaUI.tscn
│       ├── LibraryNookUI.tscn
│       ├── AlchemyCornerUI.tscn
│       ├── RuneCard.tscn
│       └── ResultPopup.tscn
├── scripts/                   # All GDScript files
│   ├── autoload/             # Singleton scripts
│   │   └── GameManager.gd    # Core game state manager
│   ├── core/                 # Core game systems
│   │   ├── database.gd       # Database manager
│   │   ├── database_table.gd # Table structure
│   │   ├── rune.gd           # Rune (function) system
│   │   ├── etl_engine.gd     # ETL execution engine
│   │   ├── request.gd        # Request data structure
│   │   ├── request_generator.gd
│   │   ├── request_manager.gd
│   │   ├── request_solver.gd
│   │   ├── request_evaluator.gd
│   │   ├── flow.gd           # Flow (N8N-like) system
│   │   ├── flow_node.gd      # Flow node structure
│   │   ├── transformation_chain.gd
│   │   ├── data_comparator.gd
│   │   ├── quality_scorer.gd
│   │   ├── day_manager.gd
│   │   ├── daily_request_scheduler.gd
│   │   ├── game_config.gd
│   │   └── game_controller.gd
│   ├── data/                 # Data generation
│   │   └── sample_data.gd   # Sample database data
│   ├── room/                # Room navigation
│   │   └── room_manager.gd
│   └── ui/                  # UI scripts
│       ├── central_area_ui.gd
│       ├── library_nook_ui.gd
│       ├── alchemy_corner_ui.gd
│       ├── rune_card.gd
│       ├── workspace_canvas.gd
│       └── result_popup.gd
├── docs/                     # Documentation
└── assets/                   # Game assets (future)
```

### Core Systems Overview

#### 1. Database System
- **Location**: `scripts/core/database.gd`, `database_table.gd`
- **Purpose**: In-memory database with table structures
- **Features**:
  - Table definitions with columns and types
  - Row insertion and querying
  - Join operations
  - Sample data generation
- **Default Database**: Alchemic database with ingredients, transactions, recipes, etc.

#### 2. ETL Engine
- **Location**: `scripts/core/etl_engine.gd`
- **Purpose**: Execute transformation chains
- **Components**:
  - Rune system (functions: Extract, Filter, Sort, Select, Aggregate, Join, Transform, Load)
  - Transformation chain execution
  - Data flow processing
  - Result validation

#### 3. Request System
- **Location**: `scripts/core/request*.gd`
- **Purpose**: Generate, manage, and evaluate alchemy requests
- **Components**:
  - Request generation with difficulty scaling
  - Request validation
  - Solution evaluation
  - Quality scoring (accuracy, format, completeness)
  - Reward calculation

#### 4. Room Navigation System
- **Location**: `scripts/room/room_manager.gd`
- **Purpose**: Navigate between different room views
- **Views**:
  - Central Area: Request board and navigation hub
  - Library Nook: Schema browsing and documentation
  - Alchemy Corner: Transformation workspace

#### 5. Flow System (N8N-like)
- **Location**: `scripts/core/flow.gd`, `flow_node.gd`
- **Purpose**: Visual flow representation with JSON serialization
- **Features**:
  - Node-based flow structure
  - Connection system
  - JSON save/load
  - Conversion to transformation chains

## Game Mechanics Summary

### ETL Mechanics

The core gameplay revolves around three phases:

#### Extract Phase
- Pull data from sources (database tables, APIs, files)
- Identify and access data sources
- Validate source availability
- Extract with optional filtering

#### Transform Phase
- Apply transformations using runes (functions)
- Combine runes in chains
- Visual flow building in Alchemy Corner
- Real-time preview of results
- Validation and error handling

#### Load Phase
- Deliver transformed data to requester
- Format validation
- Quality checks
- Success/failure feedback

### Game Loop Flow

1. **Receive Request**: Alchemy request arrives from town/area
2. **Analyze Requirements**: Understand what data and transformations are needed
3. **Library Nook**: Review schemas and documentation
4. **Alchemy Corner**: Build transformation flow with runes
5. **Execute**: Run transformation and validate
6. **Submit**: Deliver results to requester
7. **Feedback**: Receive rewards and progression

### Request System

- **Request Types**: Main requests, side tasks, optimization challenges, skill tasks
- **Difficulty Scaling**: Based on player level and alchemy art complexity
- **Categories**: Town, Merchant, Scholar, Noble, Guild requests
- **Evaluation**: Quality scoring based on accuracy, format, and completeness

### Rune/Transformation System

**Rune Types**:
- **EXTRACT**: Extract data from source
- **FILTER**: Filter rows by condition
- **SORT**: Sort data by column
- **SELECT**: Select specific columns
- **AGGREGATE**: SUM, COUNT, AVG, MIN, MAX, GROUP_BY
- **JOIN**: Join multiple tables
- **TRANSFORM**: Data type conversions and calculations
- **LOAD**: Load results to destination

**Visual Flow Building**:
- Drag-and-drop rune placement
- Visual connections between runes
- Pan and zoom canvas
- JSON-based flow serialization
- Save/load flows

### Progression System

- **Experience Points**: Earned from completing requests
- **Level System**: Unlocks new content and difficulty
- **Alchemy Arts**: Progressive unlock system
- **Rewards**: Gold, experience, reputation
- **Daily Cycle**: Requests generated daily

## UI/UX Summary

### 3D Alchemy Room System

The game takes place in a 3D alchemy room with 2D-esque gameplay:
- **3D Environment**: Rendered in 3D for atmosphere
- **2D Interactions**: Gameplay primarily 2D
- **Camera System**: Smooth transitions between views
- **Orthographic Views**: For gameplay areas

### Room Views

#### Central Area
- Request board showing active requests
- Navigation to other areas
- Progress display
- Quick access menu

#### Library Nook
- Database schema browser
- Table structure viewer
- Documentation browser
- Sample data preview
- Relationship diagrams

#### Alchemy Corner
- Interactive workspace canvas
- Rune palette sidebar
- Drag-and-drop rune placement
- Visual flow connections
- Preview panel
- Save/load flow buttons

### Visual Style

**Aesthetic**: Nostalgic retro pixel art with Balatro-inspired effects

**Color Palette**:
- **Warm Earth Tones**: Deep Brown (#3D2817), Warm Brown (#6B4423), Tan (#A0826D), Cream (#E8D5B7)
- **Alchemic Accents**: Mystic Purple (#6B46C1), Alchemic Gold (#F59E0B), Essence Blue (#3B82F6), Potion Green (#10B981)
- **Status Colors**: Success Green (#22C55E), Warning Yellow (#EAB308), Error Red (#EF4444)

**Rune Card Styling**:
- Each rune type has unique color theme
- Rounded corners with shadows
- Glow effects on interaction
- Text wrapping for descriptions
- Visual feedback on hover/select

**Balatro-Inspired Effects**:
- Screen shake on completion
- Particle bursts
- Card flip animations
- Glow effects
- Scale and bounce animations
- Sound-visual synchronization

### Interaction Patterns

- **Drag-and-Drop**: Rune placement and movement
- **Click to Select**: Runes, requests, UI elements
- **Pan and Zoom**: Workspace canvas navigation
- **Hover Feedback**: Tooltips and highlights
- **Visual Connections**: Lines between connected runes

## Current Implementation Status

### Implemented Systems

✅ **Database System**
- Table structure and operations
- Sample data generation
- Query and join functionality

✅ **ETL Engine**
- Rune system with all types
- Transformation chain execution
- Data flow processing

✅ **Request System**
- Request generation
- Request management
- Solution evaluation
- Quality scoring

✅ **Flow System**
- Flow and FlowNode classes
- JSON serialization
- Connection system
- Conversion to transformation chains

✅ **Room Navigation**
- Room manager
- View switching
- UI integration

✅ **UI Systems**
- Central Area UI
- Library Nook UI
- Alchemy Corner UI
- Rune cards with drag-and-drop
- Workspace canvas with pan/zoom
- Result popup

✅ **Game Controller**
- Main game loop integration
- Day management
- Request scheduling
- Reward system

### Partially Implemented

🟡 **Visual Polish**
- Basic styling in place
- Rune cards have color themes
- Effects system needs expansion

🟡 **Balatro Effects**
- Basic structure in place
- Needs particle systems
- Screen shake not fully implemented
- Sound system not integrated

### Not Yet Implemented

❌ **3D Room Rendering**
- Currently using 2D UI overlays
- 3D room geometry not created
- Camera system basic

❌ **Advanced Features**
- API data sources
- File data sources
- Multi-step automation flows
- Conditional logic runes
- Loops and iterations

❌ **Progression System**
- Alchemy arts unlock system
- Skill trees
- Persistent save/load

❌ **Art Assets**
- Pixel art sprites
- Custom fonts
- Sound effects
- Music

## Design References

### Detailed Documentation

- **[DESIGN.md](DESIGN.md)**: Overall design vision and pillars
- **[game_loop.md](game_loop.md)**: Detailed game loop mechanics
- **[etl_mechanics.md](etl_mechanics.md)**: ETL phase details
- **[database.md](database.md)**: Database schema and structure
- **[alchemy_requests.md](alchemy_requests.md)**: Request system details
- **[alchemy_room.md](alchemy_room.md)**: Room system design
- **[visual_style.md](visual_style.md)**: Art direction and style guide
- **[IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md)**: Development priorities

### Key Design Decisions

1. **Logic First, Art Later**: Core systems implemented without art assets
2. **Placeholder-First Approach**: Use ColorRects and Labels for testing
3. **Modular Architecture**: Systems can be developed independently
4. **Config-Driven**: Game parameters easily tweakable
5. **N8N-Inspired Flows**: Visual flow building similar to N8N workflows

## Future Expansion Areas

### Short Term
- Complete Balatro-style effects
- Enhanced visual polish
- More rune types
- Additional request types

### Medium Term
- 3D room rendering
- API data sources
- File data sources
- Advanced transformation runes

### Long Term
- Multi-player features
- Custom request creation
- Modding support
- Additional alchemy arts
- Expanded progression system

## Development Guidelines

### Testing Strategy
- Test logic first, visuals later
- Use `print()` statements for debugging
- Console output for results
- Placeholder art (ColorRects, Labels) for UI testing

### Code Organization
- Modular system design
- Autoload singletons for global systems
- Scene-based architecture
- Config-driven parameters

### Documentation Standards
- Keep design docs updated
- Document key systems
- Maintain implementation status
- Reference design decisions

---

*This summary consolidates all current project documentation. For detailed information, refer to the specific design documents listed in the Design References section.*

