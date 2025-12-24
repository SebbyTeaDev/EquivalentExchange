extends RefCounted
class_name SampleDataGenerator

## Generates sample data for the default alchemic database
## Creates realistic sample data matching the schema from database.md

static func generate_sample_database(db: Database) -> void:
	_create_ingredients_table(db)
	_create_merchants_table(db)
	_create_transactions_table(db)
	_create_inventory_table(db)
	_create_recipes_table(db)
	
	_populate_ingredients(db)
	_populate_merchants(db)
	_populate_transactions(db)
	_populate_inventory(db)
	_populate_recipes(db)

## Create ingredients table schema
static func _create_ingredients_table(db: Database) -> void:
	var table = db.create_table("ingredients")
	table.add_column("ingredient_id", "INTEGER", false)
	table.add_column("name", "VARCHAR", false, 100)
	table.add_column("category", "VARCHAR", true, 50)
	table.add_column("base_cost", "DECIMAL", false)
	table.add_column("rarity", "VARCHAR", false, 20)
	table.add_column("description", "TEXT", true)
	table.add_column("discovered_date", "DATE", true)
	table.add_column("source_location", "VARCHAR", true, 100)
	table.set_primary_key("ingredient_id")

## Create merchants table schema
static func _create_merchants_table(db: Database) -> void:
	var table = db.create_table("merchants")
	table.add_column("merchant_id", "INTEGER", false)
	table.add_column("merchant_name", "VARCHAR", false, 100)
	table.add_column("location", "VARCHAR", true, 100)
	table.add_column("specialty", "VARCHAR", true, 50)
	table.add_column("reputation", "INTEGER", false)
	table.add_column("established_date", "DATE", true)
	table.set_primary_key("merchant_id")

## Create transactions table schema
static func _create_transactions_table(db: Database) -> void:
	var table = db.create_table("transactions")
	table.add_column("transaction_id", "INTEGER", false)
	table.add_column("transaction_date", "DATE", false)
	table.add_column("transaction_type", "VARCHAR", false, 20)
	table.add_column("ingredient_id", "INTEGER", true)
	table.add_column("quantity", "INTEGER", true)
	table.add_column("unit_price", "DECIMAL", true)
	table.add_column("total_cost", "DECIMAL", true)
	table.add_column("merchant_id", "INTEGER", true)
	table.set_primary_key("transaction_id")

## Create inventory table schema
static func _create_inventory_table(db: Database) -> void:
	var table = db.create_table("inventory")
	table.add_column("inventory_id", "INTEGER", false)
	table.add_column("ingredient_id", "INTEGER", false)
	table.add_column("quantity", "INTEGER", false, -1, 0)
	table.add_column("location", "VARCHAR", true, 50)
	table.add_column("last_updated", "DATE", true)
	table.set_primary_key("inventory_id")

## Create recipes table schema
static func _create_recipes_table(db: Database) -> void:
	var table = db.create_table("recipes")
	table.add_column("recipe_id", "INTEGER", false)
	table.add_column("recipe_name", "VARCHAR", false, 100)
	table.add_column("difficulty_level", "INTEGER", true)
	table.add_column("required_art", "VARCHAR", true, 50)
	table.add_column("result_type", "VARCHAR", true, 50)
	table.add_column("description", "TEXT", true)
	table.add_column("created_date", "DATE", true)
	table.set_primary_key("recipe_id")

## Populate ingredients with sample data
static func _populate_ingredients(db: Database) -> void:
	var table = db.get_table("ingredients")
	
	var ingredients = [
		{"ingredient_id": 1, "name": "Moonlight Petal", "category": "Herb", "base_cost": 5.00, "rarity": "Common", "description": "Gathered under full moon", "discovered_date": "2024-01-15", "source_location": "Moonlit Grove"},
		{"ingredient_id": 2, "name": "Dragon Scale Fragment", "category": "Mineral", "base_cost": 150.00, "rarity": "Rare", "description": "Shed from ancient dragons", "discovered_date": "2024-02-03", "source_location": "Dragon's Lair"},
		{"ingredient_id": 3, "name": "Essence of Time", "category": "Essence", "base_cost": 500.00, "rarity": "Legendary", "description": "Captured temporal energy", "discovered_date": null, "source_location": "Temporal Rift"},
		{"ingredient_id": 4, "name": "Silverleaf", "category": "Herb", "base_cost": 3.50, "rarity": "Common", "description": "Common herb with silver-tinted leaves", "discovered_date": "2024-01-10", "source_location": "Forest Edge"},
		{"ingredient_id": 5, "name": "Fire Crystal", "category": "Mineral", "base_cost": 75.00, "rarity": "Uncommon", "description": "Crystal imbued with fire essence", "discovered_date": "2024-01-20", "source_location": "Volcanic Caves"},
		{"ingredient_id": 6, "name": "Ancient Scroll Fragment", "category": "Artifact", "base_cost": 200.00, "rarity": "Rare", "description": "Fragment of ancient alchemical knowledge", "discovered_date": "2024-02-10", "source_location": "Ruined Library"},
		{"ingredient_id": 7, "name": "Mana Root", "category": "Herb", "base_cost": 12.00, "rarity": "Common", "description": "Root that stores magical energy", "discovered_date": "2024-01-05", "source_location": "Enchanted Forest"},
		{"ingredient_id": 8, "name": "Phoenix Feather", "category": "Essence", "base_cost": 300.00, "rarity": "Rare", "description": "Feather from a phoenix", "discovered_date": "2024-02-15", "source_location": "Phoenix Nest"},
		{"ingredient_id": 9, "name": "Iron Ore", "category": "Mineral", "base_cost": 2.00, "rarity": "Common", "description": "Basic iron ore", "discovered_date": "2024-01-01", "source_location": "Mountain Mines"},
		{"ingredient_id": 10, "name": "Starlight Dew", "category": "Essence", "base_cost": 25.00, "rarity": "Uncommon", "description": "Dew collected under starlight", "discovered_date": "2024-01-25", "source_location": "Starlight Meadow"},
	]
	
	for ingredient in ingredients:
		table.insert_row(ingredient)

## Populate merchants with sample data
static func _populate_merchants(db: Database) -> void:
	var table = db.get_table("merchants")
	
	var merchants = [
		{"merchant_id": 1, "merchant_name": "The Mystic Emporium", "location": "Town Square", "specialty": "Rare Ingredients", "reputation": 9, "established_date": "2020-03-15"},
		{"merchant_id": 2, "merchant_name": "Herb & Root Market", "location": "Market District", "specialty": "Herbs", "reputation": 7, "established_date": "2019-06-20"},
		{"merchant_id": 3, "merchant_name": "Mineral Traders", "location": "Mining Quarter", "specialty": "Minerals", "reputation": 6, "established_date": "2021-01-10"},
		{"merchant_id": 4, "merchant_name": "Ancient Artifacts", "location": "Scholar's Quarter", "specialty": "Artifacts", "reputation": 8, "established_date": "2018-09-05"},
		{"merchant_id": 5, "merchant_name": "Essence Collectors", "location": "Mystic District", "specialty": "Essences", "reputation": 7, "established_date": "2020-11-12"},
	]
	
	for merchant in merchants:
		table.insert_row(merchant)

## Populate transactions with sample data
static func _populate_transactions(db: Database) -> void:
	var table = db.get_table("transactions")
	
	var transactions = [
		{"transaction_id": 1, "transaction_date": "2024-02-15", "transaction_type": "PURCHASE", "ingredient_id": 1, "quantity": 10, "unit_price": 5.00, "total_cost": 50.00, "merchant_id": 2},
		{"transaction_id": 2, "transaction_date": "2024-02-20", "transaction_type": "PURCHASE", "ingredient_id": 4, "quantity": 25, "unit_price": 3.50, "total_cost": 87.50, "merchant_id": 2},
		{"transaction_id": 3, "transaction_date": "2024-02-25", "transaction_type": "SALE", "ingredient_id": 5, "quantity": 2, "unit_price": 80.00, "total_cost": 160.00, "merchant_id": 3},
		{"transaction_id": 4, "transaction_date": "2024-03-01", "transaction_type": "PURCHASE", "ingredient_id": 7, "quantity": 15, "unit_price": 12.00, "total_cost": 180.00, "merchant_id": 2},
		{"transaction_id": 5, "transaction_date": "2024-03-05", "transaction_type": "PURCHASE", "ingredient_id": 9, "quantity": 50, "unit_price": 2.00, "total_cost": 100.00, "merchant_id": 3},
		{"transaction_id": 6, "transaction_date": "2024-03-10", "transaction_type": "SALE", "ingredient_id": 10, "quantity": 5, "unit_price": 30.00, "total_cost": 150.00, "merchant_id": 5},
		{"transaction_id": 7, "transaction_date": "2024-02-18", "transaction_type": "PURCHASE", "ingredient_id": 2, "quantity": 1, "unit_price": 150.00, "total_cost": 150.00, "merchant_id": 1},
		{"transaction_id": 8, "transaction_date": "2024-03-12", "transaction_type": "PURCHASE", "ingredient_id": 6, "quantity": 1, "unit_price": 200.00, "total_cost": 200.00, "merchant_id": 4},
		{"transaction_id": 9, "transaction_date": "2024-02-28", "transaction_type": "SALE", "ingredient_id": 1, "quantity": 5, "unit_price": 6.00, "total_cost": 30.00, "merchant_id": 2},
		{"transaction_id": 10, "transaction_date": "2024-03-08", "transaction_type": "PURCHASE", "ingredient_id": 8, "quantity": 1, "unit_price": 300.00, "total_cost": 300.00, "merchant_id": 1},
	]
	
	for transaction in transactions:
		table.insert_row(transaction)

## Populate inventory with sample data
static func _populate_inventory(db: Database) -> void:
	var table = db.get_table("inventory")
	
	var inventory_items = [
		{"inventory_id": 1, "ingredient_id": 1, "quantity": 15, "location": "Storage Room A", "last_updated": "2024-03-01"},
		{"inventory_id": 2, "ingredient_id": 2, "quantity": 1, "location": "Vault", "last_updated": "2024-02-18"},
		{"inventory_id": 3, "ingredient_id": 3, "quantity": 0, "location": "Vault", "last_updated": "2024-01-01"},
		{"inventory_id": 4, "ingredient_id": 4, "quantity": 30, "location": "Storage Room B", "last_updated": "2024-03-05"},
		{"inventory_id": 5, "ingredient_id": 5, "quantity": 3, "location": "Storage Room A", "last_updated": "2024-02-25"},
		{"inventory_id": 6, "ingredient_id": 6, "quantity": 1, "location": "Vault", "last_updated": "2024-03-12"},
		{"inventory_id": 7, "ingredient_id": 7, "quantity": 20, "location": "Storage Room B", "last_updated": "2024-03-01"},
		{"inventory_id": 8, "ingredient_id": 8, "quantity": 1, "location": "Vault", "last_updated": "2024-03-08"},
		{"inventory_id": 9, "ingredient_id": 9, "quantity": 100, "location": "Storage Room C", "last_updated": "2024-03-05"},
		{"inventory_id": 10, "ingredient_id": 10, "quantity": 8, "location": "Storage Room A", "last_updated": "2024-03-10"},
	]
	
	for item in inventory_items:
		table.insert_row(item)

## Populate recipes with sample data
static func _populate_recipes(db: Database) -> void:
	var table = db.get_table("recipes")
	
	var recipes = [
		{"recipe_id": 1, "recipe_name": "Basic Healing Potion", "difficulty_level": 1, "required_art": "Basic Synthesis", "result_type": "Potion", "description": "Simple healing potion using common herbs", "created_date": "2024-01-10"},
		{"recipe_id": 2, "recipe_name": "Fire Resistance Elixir", "difficulty_level": 3, "required_art": "Basic Synthesis", "result_type": "Elixir", "description": "Elixir that grants fire resistance", "created_date": "2024-01-25"},
		{"recipe_id": 3, "recipe_name": "Temporal Essence Extract", "difficulty_level": 8, "required_art": "Process Orchestration", "result_type": "Essence", "description": "Complex extraction of temporal energy", "created_date": "2024-02-20"},
		{"recipe_id": 4, "recipe_name": "Dragon Scale Armor Polish", "difficulty_level": 5, "required_art": "Storage Alchemy", "result_type": "Enhancement", "description": "Polish that strengthens armor", "created_date": "2024-02-05"},
		{"recipe_id": 5, "recipe_name": "Mana Infusion", "difficulty_level": 2, "required_art": "Basic Synthesis", "result_type": "Infusion", "description": "Infuses items with magical energy", "created_date": "2024-01-15"},
	]
	
	for recipe in recipes:
		table.insert_row(recipe)
