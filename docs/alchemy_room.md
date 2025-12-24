# 3D Alchemy Room System

## Overview

Equivalent Exchange takes place within a 3D alchemy room where players navigate between different areas to complete their work. The room provides a 2D-esque gameplay experience within a 3D space, creating an immersive environment that separates different gameplay functions into distinct, thematic areas.

## Visual Style: 2D-esque in 3D Space

### Design Philosophy

**3D Environment, 2D Gameplay**:
- Room is rendered in 3D for atmosphere and depth
- Gameplay interactions are primarily 2D
- Camera angles emphasize 2D interaction planes
- 3D elements provide visual interest without complicating gameplay

**Benefits**:
- Immersive atmosphere
- Clear spatial separation of functions
- Smooth camera transitions
- Visual depth and polish
- Maintains simplicity of 2D interactions

### Technical Approach

**Rendering**:
- 3D room geometry
- 2D UI overlays for interactions
- Orthographic or near-orthographic camera for gameplay areas
- Perspective camera for transitions
- Sprite-based or billboard elements for 2D gameplay

**Interaction**:
- Click/tap interactions on 2D planes
- Drag-and-drop in 2D space
- 3D navigation between areas
- Smooth transitions maintain context

## Room Architecture

### Room Layout

```
                    [Entrance]
                         |
        ┌────────────────┼────────────────┐
        │                │                │
   [Library]      [Central Area]    [Alchemy]
     Nook                              Corner
        │                │                │
        └────────────────┼────────────────┘
                         │
                    [Storage]
                      (Future)
```

### Central Area

**Purpose**: Hub for navigation and overview

**Features**:
- Request board (view active requests)
- Progress display
- Navigation to other areas
- Quick access menu
- Status indicators

**Camera View**: Overview angle, can see multiple areas

### Library Nook

**Purpose**: Reference and documentation area

**Location**: Left side of room (or designated area)

**Visual Design**:
- Cozy reading nook atmosphere
- Bookshelves with scrolls and tomes
- Reading desk/table
- Warm, scholarly lighting
- Medieval library aesthetic

**Functionality**:
- Browse database schemas
- View table structures
- Read documentation
- Check available runes (functions)
- Review examples
- Understand relationships

### Alchemy Corner

**Purpose**: Active workspace for building transformations

**Location**: Right side of room (or designated area)

**Visual Design**:
- Active workspace atmosphere
- Alchemical equipment visible
- Rune placement area (main workspace)
- Item storage nearby
- Mystical, active lighting
- Tools and ingredients visible

**Functionality**:
- Place and combine runes
- Build transformation flows
- Preview results
- Execute transformations
- Visual flow representation

## Room Views and Cycling

### View System

**Current View**: Player's active area
- Determines available interactions
- Sets camera angle
- Controls UI elements
- Context-specific functionality

### Navigation Methods

#### Method 1: Direct Navigation
- Click on area indicators
- Use navigation menu
- Keyboard shortcuts
- Quick-switch buttons

#### Method 2: Camera Panning
- Smooth camera movement
- Follow player movement
- Automatic transitions
- Manual camera control (optional)

#### Method 3: Room Map
- Mini-map showing room layout
- Click to jump to area
- Current location highlighted
- Quick navigation

### Camera System

#### Camera Positions

**Central Area View**:
- Overview angle
- See multiple areas
- Orthographic or slight perspective
- High angle for context

**Library Nook View**:
- Focused on reading area
- Orthographic for 2D interactions
- Close-up for detail
- Comfortable viewing angle

**Alchemy Corner View**:
- Focused on workspace
- Orthographic for 2D interactions
- Optimal angle for rune placement
- Clear view of flow area

#### Transition System

**Smooth Transitions**:
- Camera smoothly moves between positions
- Duration: 0.5-1.0 seconds
- Easing: Ease-in-out for natural feel
- Maintains player orientation

**Transition Types**:
- **Pan**: Camera moves horizontally/vertically
- **Zoom**: Camera moves closer/farther
- **Rotate**: Camera rotates to new angle (minimal)
- **Combined**: Multiple movements for complex transitions

**During Transition**:
- UI fades out from old view
- UI fades in for new view
- Interactions disabled during transition
- Visual feedback (subtle blur or fade)

## Library Nook - Detailed Design

### Purpose and Function

**Primary Functions**:
1. **Schema Browsing**: View database table structures
2. **Documentation**: Read about available runes and functions
3. **Reference**: Check data types, relationships, examples
4. **Learning**: Tutorial content and guides

### Visual Layout

**Main Elements**:
- **Bookshelf**: Visual representation of available documentation
- **Reading Desk**: Main interaction area
- **Scroll Display**: Shows current schema/documentation
- **Navigation Panel**: Browse different sections
- **Search/Filter**: Find specific information

### Interaction Design

#### Schema Viewing

**Table List**:
- List of available tables
- Click to view details
- Visual indicators (new, updated, important)
- Category grouping

**Table Details**:
- Table name and description
- Column list with types
- Primary/foreign keys highlighted
- Relationships shown visually
- Sample data preview (optional)

**Relationship View**:
- Visual diagram of table relationships
- Foreign key connections shown
- Click to navigate between related tables
- Relationship types indicated

#### Documentation Browsing

**Rune Documentation**:
- List of available runes (functions)
- Click for detailed information
- Usage examples
- Parameter descriptions
- Combination suggestions

**Alchemy Arts Guides**:
- Information about each art
- Unlock requirements
- Use cases
- Advanced techniques

**Tutorial Content**:
- Step-by-step guides
- Interactive examples
- Practice scenarios
- Progress tracking

### UI Elements

**Navigation**:
- Back button to return to previous view
- Breadcrumb trail
- Section tabs
- Quick links

**Information Display**:
- Scrollable content areas
- Expandable sections
- Code/query examples
- Visual diagrams

**Search and Filter**:
- Search bar for finding specific information
- Filter by category, type, art
- Recent items
- Bookmarks/favorites

### Integration with Gameplay

**Workflow Integration**:
1. Receive request mentioning specific tables
2. Navigate to Library Nook
3. Review relevant table schemas
4. Check column names and types
5. Understand relationships
6. Navigate to Alchemy Corner
7. Use knowledge to build transformation

**Context Awareness**:
- Highlight tables mentioned in active request
- Suggest relevant documentation
- Show related runes
- Provide examples for current request type

## Alchemy Corner - Detailed Design

### Purpose and Function

**Primary Functions**:
1. **Rune Placement**: Place and arrange transformation runes
2. **Flow Building**: Create visual transformation flows
3. **Item Management**: Organize data sources and items
4. **Execution**: Run transformations and see results
5. **Preview**: See transformation results before final execution

### Visual Layout

**Main Elements**:
- **Workspace**: Central area for rune placement
- **Rune Palette**: Available runes to place
- **Item Storage**: Data sources and items
- **Flow Area**: Visual representation of transformation flow
- **Preview Panel**: See results of transformation
- **Execution Controls**: Run, validate, clear buttons

### Rune Placement System

#### Rune Types Visualized

**Extract Runes**:
- Visual: Source icon (database, API, file)
- Color: Blue/cyan theme
- Connection: Output only (data flows out)

**Transform Runes**:
- Visual: Processing icon (gear, crystal, etc.)
- Color: Purple/magenta theme
- Connection: Input and output

**Load Runes**:
- Visual: Destination icon (target, delivery)
- Color: Green theme
- Connection: Input only (data flows in)

#### Placement Mechanics

**Grid System** (Optional):
- Snap-to-grid for alignment
- Free placement for flexibility
- Visual grid overlay (toggleable)
- Alignment guides

**Connection System**:
- Click and drag from output to input
- Visual connection lines
- Color-coded by data type
- Animated data flow along connections

**Validation**:
- Real-time validation feedback
- Green: Valid connection
- Yellow: Warning
- Red: Error
- Tooltips explain issues

#### Rune Interaction

**Selecting Runes**:
- Click to select
- Selected rune highlighted
- Properties panel shows details
- Can modify parameters

**Moving Runes**:
- Drag to reposition
- Connections update automatically
- Snap to valid positions
- Undo/redo support

**Connecting Runes**:
- Drag from output port to input port
- Visual feedback during drag
- Connection line appears
- Validation on connection

**Deleting Runes**:
- Right-click or delete key
- Confirmation for complex flows
- Connections removed automatically
- Undo support

### Flow Visualization

#### Visual Flow Representation

**Connection Lines**:
- Animated data flow
- Color indicates data type
- Thickness shows data volume (optional)
- Direction clearly indicated

**Data Flow Animation**:
- Particles or waves flow along connections
- Speed indicates processing speed
- Pulsing indicates active processing
- Stops on errors

**Status Indicators**:
- Green: Running successfully
- Yellow: Warning or slow
- Red: Error
- Gray: Not executed yet

#### Flow Organization

**Grouping**:
- Group related runes
- Collapse/expand groups
- Visual grouping boxes
- Label groups

**Layering**:
- Background: Flow connections
- Middle: Rune placement
- Foreground: UI overlays
- Clear visual hierarchy

### Item Management

#### Data Source Items

**Source Types**:
- Database tables (from Library Nook reference)
- API endpoints
- File sources
- Previous transformation results

**Visual Representation**:
- Icons for each source type
- Name labels
- Status indicators
- Quick access

**Placement**:
- Drag to workspace to create Extract rune
- Auto-creates Extract rune with source
- Can modify source after placement

#### Transformation Items

**Intermediate Results**:
- Results from previous transformations
- Can be used as inputs
- Stored in item storage
- Visual preview available

### Preview and Execution

#### Preview Panel

**Real-Time Preview**:
- Shows transformation result as you build
- Updates automatically
- Sample data (first 10-20 rows)
- Column information
- Data type indicators

**Preview Features**:
- Scrollable data view
- Column sorting
- Filter preview data
- Export preview (for testing)

#### Execution Controls

**Validate Button**:
- Check flow for errors
- Highlight issues
- Provide suggestions
- Cannot execute with errors

**Run Button**:
- Execute transformation
- Show progress
- Display results
- Apply Balatro-style effects on completion

**Clear Button**:
- Reset workspace
- Confirmation dialog
- Option to save before clearing

### Integration with Gameplay

**Workflow Integration**:
1. Navigate from Library Nook with schema knowledge
2. Place Extract runes for needed data sources
3. Add Transform runes to create flow
4. Connect runes in correct order
5. Preview transformation
6. Validate and execute
7. See results with satisfying feedback

**Context Awareness**:
- Suggest runes based on request
- Highlight relevant data sources
- Provide examples for request type
- Auto-complete common patterns

## Room Interaction Mechanics

### General Interactions

**Click Interactions**:
- Click to select
- Click to activate
- Click to navigate
- Context-sensitive actions

**Drag Interactions**:
- Drag to move
- Drag to connect
- Drag to place
- Visual feedback during drag

**Hover Interactions**:
- Hover for tooltips
- Hover for previews
- Hover for highlights
- Contextual information

### Area-Specific Interactions

**Library Nook**:
- Click tables to view schemas
- Scroll documentation
- Search and filter
- Navigate relationships

**Alchemy Corner**:
- Drag runes to place
- Click to select and configure
- Drag to connect
- Click to execute

**Central Area**:
- Click requests to view
- Navigate to areas
- View progress
- Access menu

## Future Room Areas

### Storage Area
- Store transformation templates
- Save favorite flows
- Archive completed requests
- Organize rune collections

### Communication Area
- Receive new requests
- View request history
- Check rewards
- Social features (future)

### Advanced Workspace
- Multi-flow editing
- Complex automation
- Advanced transformations
- Expert-level tools

---

*The 3D alchemy room provides an immersive, organized environment for gameplay. Clear separation of functions into distinct areas helps players understand different aspects of the ETL process while maintaining a cohesive, thematic experience.*

