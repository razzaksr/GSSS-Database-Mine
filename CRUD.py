import os
from pymongo import MongoClient
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

MONGO_URI = os.getenv("MONGO_URI")
DB_NAME = os.getenv("DB_NAME")
COLLECTION_NAME = os.getenv("COLLECTION_NAME")

# Connect to MongoDB
client = MongoClient(MONGO_URI)
db = client[DB_NAME]
products = db[COLLECTION_NAME]

def add_product():
    product_id = input("Enter Product ID: ")
    name = input("Enter Product Name: ")
    category = input("Enter Category: ")
    price = float(input("Enter Price: "))
    stock = int(input("Enter Stock Quantity: "))

    product = {
        "product_id": product_id,
        "name": name,
        "category": category,
        "price": price,
        "stock": stock
    }
    products.insert_one(product)
    print("✅ Product added successfully!")

def view_products():
    for product in products.find():
        print(product)

def update_product():
    product_id = input("Enter Product ID to update: ")
    field = input("Enter field to update (name/category/price/stock): ")
    new_value = input("Enter new value: ")

    if field == "price":
        new_value = float(new_value)
    elif field == "stock":
        new_value = int(new_value)

    products.update_one({"product_id": product_id}, {"$set": {field: new_value}})
    print("✅ Product updated successfully!")

def delete_product():
    product_id = input("Enter Product ID to delete: ")
    products.delete_one({"product_id": product_id})
    print("✅ Product deleted successfully!")

def menu():
    while True:
        print("\n--- E-commerce Product Catalog ---")
        print("1. Add Product")
        print("2. View Products")
        print("3. Update Product")
        print("4. Delete Product")
        print("5. Exit")

        choice = input("Enter choice: ")

        if choice == "1":
            add_product()
        elif choice == "2":
            view_products()
        elif choice == "3":
            update_product()
        elif choice == "4":
            delete_product()
        elif choice == "5":
            print("Exiting...")
            break
        else:
            print("❌ Invalid choice. Try again.")

if __name__ == "__main__":
    menu()
