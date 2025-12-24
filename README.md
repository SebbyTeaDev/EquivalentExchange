# Equivalent Exchange

A game that gamifies automation, infrastructure, APIs, and modern data management through the lens of alchemy. Master the arts of equivalent exchange as you progress through increasingly intricate challenges.

## Project Vision

Equivalent Exchange combines the strategic depth of auto-battler mechanics with the mystical world of alchemy. As you progress through different "alchemy arts," you'll face challenges that mirror real-world concepts in automation, infrastructure, and data management - all wrapped in a nostalgic retro aesthetic inspired by Balatro, with a medieval alchemic twist.

## Game Style

- **Engine**: Godot 4.x
- **Language**: GDScript
- **Visual Style**: Nostalgic retro pixel art (Balatro-inspired) with medieval/alchemic themes
- **Graphics**: 2D style with potential 3D effects for visual enhancement
- **Mechanics**: Auto-battler with progressive complexity through alchemy arts

## Project Structure

```
EquivalentExchange/
├── project.godot              # Godot project configuration
├── scenes/                    # All game scenes
│   ├── Main.tscn             # Main game scene
│   └── ui/                   # UI scenes (future)
├── scripts/                   # All GDScript files
│   ├── autoload/             # Singleton scripts
│   │   └── GameManager.gd    # Core game state manager
│   ├── core/                 # Core game systems
│   │   └── game_config.gd    # Game configuration constants
│   └── entities/             # Entity scripts (future)
├── assets/                    # Game assets
│   ├── sprites/              # 2D sprites
│   ├── fonts/                # Font files
│   ├── audio/                # Sound effects and music
│   └── shaders/              # Shader files (for 3D effects)
└── config/                    # Configuration files
```

## Setup Instructions

1. **Install Godot 4.x**
   - Download from [godotengine.org](https://godotengine.org/download)
   - Ensure you have version 4.0 or higher

2. **Open the Project**
   - Launch Godot
   - Click "Import" and select the `project.godot` file
   - Or use "Open Project" if you've opened it before

3. **Run the Project**
   - Press F5 or click the "Play" button
   - The Main scene will load automatically

## Architecture

### Core Systems

#### GameManager (Autoload Singleton)
The central game state manager located at `scripts/autoload/GameManager.gd`. It handles:
- Scene transitions
- Game state management (MENU, PLAYING, PAUSED, GAME_OVER)
- Future progression tracking
- Global game state access

#### GameConfig
Configuration constants and game settings at `scripts/core/game_config.gd`:
- Alchemy arts definitions and metadata
- Difficulty scaling parameters
- Auto-battler settings (placeholders)
- Game configuration constants

### Scene Architecture

- **Main.tscn**: Root game scene with:
  - Camera2D for viewport control
  - CanvasLayer for UI separation
  - GameArea node for game logic
  - Background placeholder

### Design Principles

- **Modular Architecture**: Separation of concerns with dedicated folders
- **Autoload Singletons**: Global systems accessible throughout the game
- **Scene-Based Design**: Game objects organized as scenes
- **Config-Driven**: Easy tweaking of game parameters without code changes

## Future Expansion

This foundation supports future development of:

- **Auto-Battler Entity System**: Entities that battle automatically based on rules
- **Alchemy Arts Progression**: Unlock new arts as you progress, each representing different automation/infrastructure concepts
- **UI Framework**: Retro-styled interfaces for menus, HUD, and game elements
- **Save/Load System**: Persistent progression and game state
- **Asset Management**: Sprite, font, and shader organization
- **Challenge System**: Increasingly intricate requests/challenges as arts progress

## Development Notes

- The project uses pixel-perfect rendering settings for retro aesthetics
- Window is set to 1280x720 with expand aspect mode
- Input map includes basic UI accept/cancel actions
- All core systems are designed to be extensible

## Contributing

This is the initial foundation. As development progresses, additional systems will be added:
- Entity/unit system for auto-battler mechanics
- Alchemy arts implementation with progression
- Visual assets and styling
- Gameplay mechanics and balancing

---

*"In alchemy, nothing is created or destroyed - only transformed. The same is true of data."*
