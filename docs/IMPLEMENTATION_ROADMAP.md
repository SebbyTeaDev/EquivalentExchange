# Implementation Roadmap - Testing Without Art

## Overview

This roadmap prioritizes implementing testable systems that don't require art assets. We'll build from the data layer up, allowing testing of core mechanics while art is being developed.

## Phase 1: Data Foundation (No Art Required)

### 1.1 Database System
**Priority**: HIGHEST - Foundation for everything else

**What to Build**:
- In-memory database system (Dictionary-based or simple data structures)
- Table definitions matching `docs/database.md` schema
- Sample data generation
- Basic query interface (simple functions, not visual)

**Files to Create**:
- `scripts/core/database.gd` - Database manager
- `scripts/core/database_table.gd` - Table structure
- `scripts/data/sample_data.gd` - Sample data generator

**Testing**:
- Can test with `print()` statements
- Verify data structure
- Test basic queries
- Validate relationships

**Why First**: Everything depends on having data to work with.

### 1.2 Request System (Text-Based)
**Priority**: HIGH - Core gameplay driver

**What to Build**:
- Request data structure
- Request generator (simple algorithm)
- Request validation logic
- Text-based request display (console/print)

**Files to Create**:
- `scripts/core/request.gd` - Request data class
- `scripts/core/request_generator.gd` - Generate requests
- `scripts/core/request_validator.gd` - Validate solutions

**Testing**:
- Generate requests and print to console
- Test difficulty scaling
- Verify request requirements
- Test validation logic

**Why Second**: Need requests to drive the game loop.

## Phase 2: Core ETL Logic (No Art Required)

### 2.1 ETL Engine Core
**Priority**: HIGH - Core gameplay mechanic

**What to Build**:
- Rune (function) system as data structures
- Transformation execution engine
- Data flow logic (no visuals, just logic)
- Result validation

**Files to Create**:
- `scripts/core/rune.gd` - Rune data class
- `scripts/core/etl_engine.gd` - ETL execution engine
- `scripts/core/transformation.gd` - Transformation chain builder

**Testing**:
- Build transformation chains programmatically
- Execute transformations
- Verify results match requirements
- Test error handling

**Why Third**: Core mechanic needs to work before building UI.

### 2.2 Basic Request Fulfillment
**Priority**: MEDIUM - Complete the loop

**What to Build**:
- Connect requests to ETL engine
- Execute request solutions
- Validate against request requirements
- Calculate rewards (logic only)

**Files to Create**:
- `scripts/core/request_solver.gd` - Solve requests programmatically

**Testing**:
- Generate request
- Build solution programmatically
- Execute and validate
- Print results to console

**Why Fourth**: Completes the core gameplay loop for testing.

## Phase 3: Basic UI Framework (Placeholder Art)

### 3.1 Simple Room Navigation
**Priority**: MEDIUM - Test room concept

**What to Build**:
- Basic room view system (3D or 2D placeholder)
- Simple camera/view switching
- Navigation between "Library Nook" and "Alchemy Corner"
- Use ColorRects and basic shapes for now

**Files to Create**:
- `scripts/room/room_manager.gd` - Room navigation
- `scenes/room/AlchemyRoom.tscn` - Main room scene
- `scenes/room/LibraryNookView.tscn` - Library view placeholder
- `scenes/room/AlchemyCornerView.tscn` - Corner view placeholder

**Visual Placeholders**:
- ColorRects for different areas
- Labels for area names
- Simple buttons for navigation
- Basic camera setup

**Testing**:
- Navigate between views
- Verify camera transitions
- Test view-specific functionality

**Why Fifth**: Allows testing room concept with minimal visuals.

### 3.2 Text-Based Request UI
**Priority**: MEDIUM - See requests in game

**What to Build**:
- Simple UI panel showing current request
- Text display (Label nodes)
- Basic formatting
- Request details display

**Files to Create**:
- `scenes/ui/RequestPanel.tscn` - Request display
- `scripts/ui/request_display.gd` - Request UI logic

**Visual Placeholders**:
- Panel with Label
- Scrollable text area
- Basic styling (colors from design doc)

**Testing**:
- Display requests in-game
- Test text formatting
- Verify request details shown correctly

### 3.3 Console/Text-Based ETL Builder
**Priority**: LOW - Test ETL without visual builder

**What to Build**:
- Text input for building transformations
- Simple command interface
- Display transformation chain as text
- Execute from text commands

**Files to Create**:
- `scripts/ui/console_etl_builder.gd` - Text-based builder
- `scenes/ui/ConsoleETL.tscn` - Console interface

**Why**: Allows testing ETL logic before building visual rune system.

## Phase 4: Visual ETL System (Placeholder Art)

### 4.1 Basic Rune Placement
**Priority**: MEDIUM - Core interaction

**What to Build**:
- Visual rune cards (ColorRects with text for now)
- Drag and drop system
- Connection system (lines between runes)
- Basic validation feedback

**Files to Create**:
- `scenes/ui/RuneCard.tscn` - Rune card scene
- `scripts/ui/rune_card.gd` - Rune card logic
- `scripts/ui/rune_placer.gd` - Placement system
- `scripts/ui/flow_connector.gd` - Connection system

**Visual Placeholders**:
- Colored rectangles for runes
- Text labels for rune names
- Simple lines for connections
- Color feedback (green/yellow/red)

**Testing**:
- Place runes visually
- Connect runes
- Build transformation chains
- Execute and see results

### 4.2 Library Nook UI
**Priority**: LOW - Reference system

**What to Build**:
- Schema browser (text-based for now)
- Table list display
- Column information display
- Simple navigation

**Files to Create**:
- `scripts/ui/schema_browser.gd` - Schema display logic
- `scenes/ui/SchemaBrowser.tscn` - Schema UI

**Visual Placeholders**:
- Scrollable list of tables
- Text display for schema details
- Basic panel layout

## Phase 5: Polish & Effects (As Art Becomes Available)

### 5.1 Balatro-Style Effects
**Priority**: LOW - Polish layer

**What to Build**:
- Screen shake system
- Particle effects (Godot particles)
- Card flip animations
- Success feedback effects

**Files to Create**:
- `scripts/effects/screen_shake.gd`
- `scripts/effects/particle_manager.gd`
- `scripts/effects/card_animations.gd`

**Note**: Can use Godot's built-in particle system and basic animations.

### 5.2 Visual Polish
**Priority**: LOW - Replace placeholders

**What to Build**:
- Replace ColorRects with actual sprites
- Add proper fonts
- Implement color palette from design doc
- Add ambient effects

## Recommended Starting Point

**Start Here**: Phase 1.1 - Database System

**Why**:
1. No art required - pure logic
2. Foundation for everything else
3. Can test immediately with print statements
4. Validates data structure design
5. Enables testing of all other systems

**Next Steps After Database**:
1. Request System (1.2) - Can test with text output
2. ETL Engine (2.1) - Logic only, no visuals
3. Basic UI (3.1) - Simple placeholders
4. Visual ETL (4.1) - As you're ready

## Testing Strategy

### Without Art:
- Use `print()` for debugging
- Console output for results
- ColorRects and Labels for UI
- Basic shapes for visual feedback
- Text-based interactions

### With Placeholder Art:
- Simple colored shapes
- Text labels
- Basic Godot UI elements
- Minimal styling
- Focus on functionality

### With Final Art:
- Replace placeholders gradually
- Maintain functionality
- Add polish and effects
- Implement full visual style

## Quick Start Implementation Order

1. **Database System** (1-2 days)
   - Data structures
   - Sample data
   - Basic queries

2. **Request System** (1 day)
   - Request generation
   - Validation logic

3. **ETL Engine Core** (2-3 days)
   - Rune system
   - Transformation execution
   - Result validation

4. **Basic Room UI** (1 day)
   - Simple navigation
   - Placeholder views

5. **Text-Based Testing** (Ongoing)
   - Test everything via console
   - Verify logic works
   - Iterate on design

6. **Visual ETL Builder** (3-5 days)
   - Rune placement
   - Connection system
   - Visual feedback

## Key Principles

- **Test Logic First**: Get data and logic working before visuals
- **Use Placeholders**: ColorRects and Labels are your friends
- **Incremental**: Build one system, test it, then move on
- **Console is Fine**: Print statements are valid testing tools
- **Iterate**: Don't wait for art to test mechanics

---

*This roadmap allows you to build and test the core game mechanics while art is being developed. Start with the database system and work your way up!*

