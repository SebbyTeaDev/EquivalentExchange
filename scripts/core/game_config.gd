extends RefCounted
class_name GameConfig

## Game configuration constants and settings
## Contains alchemy arts definitions, difficulty scaling, and game parameters

# Game Settings
const DEFAULT_WINDOW_WIDTH: int = 1280
const DEFAULT_WINDOW_HEIGHT: int = 720
const PIXEL_PERFECT: bool = true

# Alchemy Arts Structure
## Represents different alchemy arts that unlock as the game progresses
## Each art represents a different aspect of automation/infrastructure
enum AlchemyArt {
	BASIC_SYNTHESIS,      # Basic data transformation
	NETWORK_WEAVING,      # API and network connections
	STORAGE_ALCHEMY,      # Data storage and retrieval
	PROCESS_ORCHESTRATION, # Workflow automation
	ANALYTICAL_DIVINATION, # Data analysis and insights
	SECURITY_WARDS,       # Security and protection
	SCALING_TRANSMUTATION, # Infrastructure scaling
	REAL_TIME_CONJURATION # Real-time data processing
}

## Alchemy Arts metadata
## Structure for defining each art's properties
class AlchemyArtData:
	var name: String
	var description: String
	var unlock_level: int
	var complexity: int  # 1-10 scale for challenge complexity
	
	func _init(art_name: String, art_desc: String, level: int, comp: int):
		name = art_name
		description = art_desc
		unlock_level = level
		complexity = comp

## Alchemy Arts definitions
## This will be expanded as the game design evolves
static var alchemy_arts: Dictionary = {
	AlchemyArt.BASIC_SYNTHESIS: AlchemyArtData.new(
		"Basic Synthesis",
		"The foundation of alchemical transformation - simple data manipulation",
		1,
		1
	),
	AlchemyArt.NETWORK_WEAVING: AlchemyArtData.new(
		"Network Weaving",
		"Connect distant realms through ethereal threads of communication",
		2,
		3
	),
	AlchemyArt.STORAGE_ALCHEMY: AlchemyArtData.new(
		"Storage Alchemy",
		"Preserve and retrieve knowledge across the ages",
		3,
		4
	),
	# Placeholder for future arts
}

# Difficulty Scaling Parameters
const BASE_DIFFICULTY: float = 1.0
const DIFFICULTY_SCALING_RATE: float = 0.1  # Per level increase
const MAX_DIFFICULTY: float = 10.0

## Calculate difficulty based on level and art complexity
static func calculate_difficulty(level: int, art: AlchemyArt) -> float:
	var art_data = alchemy_arts.get(art)
	if not art_data:
		return BASE_DIFFICULTY
	
	var level_difficulty = BASE_DIFFICULTY + (level - 1) * DIFFICULTY_SCALING_RATE
	var art_complexity = art_data.complexity * 0.5
	var total_difficulty = level_difficulty + art_complexity
	
	return min(total_difficulty, MAX_DIFFICULTY)

# Auto-Battler Settings (Placeholder)
const BATTLE_DURATION: float = 60.0  # seconds
const ENTITY_SPAWN_RATE: float = 2.0  # entities per second
const MAX_ENTITIES: int = 10

