extends Node

## Test script for database system
## Attach to Main scene or run standalone to test database functionality

var db: Database

func _ready() -> void:
	print("=== Database System Test ===")
	_test_database_creation()
	_test_sample_data()
	_test_queries()
	_test_joins()
	print("=== Database Test Complete ===")

func _test_database_creation() -> void:
	print("\n--- Testing Database Creation ---")
	db = Database.new()
	
	# Create sample database
	SampleDataGenerator.generate_sample_database(db)
	
	# Print database stats
	var stats = db.get_stats()
	print("Database created with %d tables:" % stats.table_count)
	for table_name in stats.tables:
		var table_stats = stats.tables[table_name]
		print("  - %s: %d rows, %d columns" % [table_name, table_stats.row_count, table_stats.column_count])

func _test_sample_data() -> void:
	print("\n--- Testing Sample Data ---")
	
	# Test ingredients table
	var ingredients = db.query("ingredients")
	print("Ingredients table has %d rows" % ingredients.size())
	if ingredients.size() > 0:
		print("First ingredient: %s (Cost: %.2f, Rarity: %s)" % [
			ingredients[0]["name"],
			ingredients[0]["base_cost"],
			ingredients[0]["rarity"]
		])
	
	# Test merchants table
	var merchants = db.query("merchants")
	print("Merchants table has %d rows" % merchants.size())
	if merchants.size() > 0:
		print("First merchant: %s (Reputation: %d)" % [
			merchants[0]["merchant_name"],
			merchants[0]["reputation"]
		])
	
	# Test transactions table
	var transactions = db.query("transactions")
	print("Transactions table has %d rows" % transactions.size())
	if transactions.size() > 0:
		print("First transaction: %s on %s (Total: %.2f)" % [
			transactions[0]["transaction_type"],
			transactions[0]["transaction_date"],
			transactions[0]["total_cost"]
		])

func _test_queries() -> void:
	print("\n--- Testing Queries ---")
	
	# Query: Get all common ingredients
	var common_ingredients = db.query("ingredients", {"rarity": "Common"})
	print("Found %d common ingredients:" % common_ingredients.size())
	for ing in common_ingredients:
		print("  - %s (%.2f gold)" % [ing["name"], ing["base_cost"]])
	
	# Query: Get expensive ingredients (cost > 50)
	var expensive_ingredients = db.query("ingredients", {})
	var filtered = []
	for ing in expensive_ingredients:
		if ing["base_cost"] > 50.0:
			filtered.append(ing)
	print("\nFound %d expensive ingredients (cost > 50):" % filtered.size())
	for ing in filtered:
		print("  - %s (%.2f gold, %s)" % [ing["name"], ing["base_cost"], ing["rarity"]])
	
	# Query: Get recent transactions (last 30 days)
	var all_transactions = db.query("transactions", {})
	var recent_transactions = []
	var cutoff_date = "2024-02-15"  # Simple date comparison
	for trans in all_transactions:
		if trans["transaction_date"] >= cutoff_date:
			recent_transactions.append(trans)
	print("\nFound %d recent transactions (since %s):" % [recent_transactions.size(), cutoff_date])
	for trans in recent_transactions.slice(0, 3):  # Show first 3
		print("  - %s: %d x ingredient_id %d (%.2f total)" % [
			trans["transaction_type"],
			trans["quantity"],
			trans["ingredient_id"],
			trans["total_cost"]
		])
	
	# Query: Get ingredients in stock (quantity > 0)
	var inventory = db.query("inventory", {})
	var in_stock = []
	for inv in inventory:
		if inv["quantity"] > 0:
			in_stock.append(inv)
	print("\nFound %d ingredients in stock:" % in_stock.size())
	for item in in_stock.slice(0, 5):  # Show first 5
		print("  - Ingredient ID %d: %d units at %s" % [
			item["ingredient_id"],
			item["quantity"],
			item["location"]
		])

func _test_joins() -> void:
	print("\n--- Testing Joins ---")
	
	# Join inventory with ingredients
	var inventory_table = db.get_table("inventory")
	var ingredients_table = db.get_table("ingredients")
	
	var joined_data = []
	var inventory_rows = inventory_table.get_all_rows()
	var ingredients_rows = ingredients_table.get_all_rows()
	
	for inv_row in inventory_rows:
		var ing_id = inv_row["ingredient_id"]
		for ing_row in ingredients_rows:
			if ing_row["ingredient_id"] == ing_id:
				var combined = inv_row.duplicate()
				combined["ingredient_name"] = ing_row["name"]
				combined["ingredient_cost"] = ing_row["base_cost"]
				combined["ingredient_rarity"] = ing_row["rarity"]
				joined_data.append(combined)
				break
	
	print("Joined inventory with ingredients (%d rows):" % joined_data.size())
	for item in joined_data.slice(0, 5):  # Show first 5
		if item["quantity"] > 0:
			print("  - %s: %d units (%.2f gold each, %s)" % [
				item["ingredient_name"],
				item["quantity"],
				item["ingredient_cost"],
				item["ingredient_rarity"]
			])
	
	# Join transactions with merchants
	var transactions_table = db.get_table("transactions")
	var merchants_table = db.get_table("merchants")
	
	var transaction_merchant_data = []
	var transaction_rows = transactions_table.get_all_rows()
	var merchant_rows = merchants_table.get_all_rows()
	
	for trans_row in transaction_rows:
		var merchant_id = trans_row.get("merchant_id", -1)
		if merchant_id > 0:
			for merch_row in merchant_rows:
				if merch_row["merchant_id"] == merchant_id:
					var combined = trans_row.duplicate()
					combined["merchant_name"] = merch_row["merchant_name"]
					combined["merchant_location"] = merch_row["location"]
					transaction_merchant_data.append(combined)
					break
	
	print("\nJoined transactions with merchants (%d rows):" % transaction_merchant_data.size())
	for trans in transaction_merchant_data.slice(0, 3):  # Show first 3
		print("  - %s: %.2f gold at %s (%s)" % [
			trans["transaction_type"],
			trans["total_cost"],
			trans["merchant_name"],
			trans["merchant_location"]
		])

func _test_schema() -> void:
	print("\n--- Testing Schema Information ---")
	var schema = db.get_schema()
	for table_name in schema:
		var table_schema = schema[table_name]
		print("\nTable: %s" % table_name)
		print("  Primary Key: %s" % table_schema["primary_key"])
		print("  Row Count: %d" % table_schema["row_count"])
		print("  Columns:")
		for col_name in table_schema["columns"]:
			var col_info = table_schema["columns"][col_name]
			print("    - %s: %s (nullable: %s)" % [col_name, col_info["type"], col_info["nullable"]])

