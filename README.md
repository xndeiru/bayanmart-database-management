# BayanMart Database System

MySQL/MariaDB database for the **BayanMart Regional Supermarket** system. This project supports branch management, employees, suppliers, products, branch inventory, customers, and sales orders.

Import file: [`database/bayanmart_database.sql`](database/bayanmart_database.sql)

## Database Features

- Product and supplier management
- Inventory tracking by branch
- Customer and loyalty-point records
- Employee and branch records
- Sales orders and order details
- CRUD-ready relational structure
- Foreign keys for referential integrity
- Read-only views for inventory status and order-total checking
- Sample records for testing and demonstration

## Project Structure

```text
.
├── README.md
└── database/
    └── bayanmart_database.sql
```

## Database Tables

| Table | Purpose |
|---|---|
| `branches` | Stores BayanMart branch information. |
| `employees` | Stores employees assigned to branches. |
| `suppliers` | Stores supplier contact information. |
| `products` | Stores product details, prices, categories, and reorder levels. |
| `inventory` | Stores product quantity per branch. |
| `customers` | Stores customer information and loyalty points. |
| `orders` | Stores sales order headers. |
| `order_details` | Stores the products included in each order. |

## Database Relationships

```mermaid
erDiagram
    branches ||--o{ employees : has
    branches ||--o{ inventory : stores
    branches ||--o{ orders : records
    suppliers ||--o{ products : supplies
    products ||--o{ inventory : stocked_in
    products ||--o{ order_details : included_in
    customers ||--o{ orders : places
    employees ||--o{ orders : processes
    orders ||--|{ order_details : contains
```

## Requirements

- MySQL 8.0+ or MariaDB 10.4+
- phpMyAdmin, XAMPP, or another MySQL administration tool
- PHP 8.0+ for the web application

## Installation Using phpMyAdmin

1. Start Apache and MySQL in XAMPP.
2. Open `http://localhost/phpmyadmin`.
3. Select the **Import** tab.
4. Choose `database/bayanmart_database.sql`.
5. Click **Go**.
6. Confirm that the `bayanmart_db` database and eight tables were created.

The SQL file creates the database automatically and inserts sample BayanMart records.

> **Important:** Importing the SQL file drops and recreates the eight BayanMart tables. Use it for a fresh development or demonstration database. Do not import it into a production database containing important data.

## PHP Database Connection

Use PDO for the PHP application:

```php
<?php

$host = 'localhost';
$database = 'bayanmart_db';
$username = 'root';
$password = '';

$dsn = "mysql:host=$host;dbname=$database;charset=utf8mb4";

try {
    $pdo = new PDO($dsn, $username, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
} catch (PDOException $exception) {
    exit('Database connection failed.');
}
```

For a hosted server, replace the host, database name, username, and password with the credentials provided by the hosting service.

## CRUD Mapping

| Operation | Example table/action |
|---|---|
| **Create** | Add a new record to `products`, `customers`, or `orders`. |
| **Read** | Display records from `products` and `inventory`. |
| **Update** | Change a product price, reorder level, or branch stock quantity. |
| **Delete** | Remove a product or customer that is not referenced by a sale. |

Use prepared statements in PHP for all user input:

```php
$statement = $pdo->prepare(
    'INSERT INTO products
        (supplier_id, sku, product_name, category, unit_price, reorder_level)
     VALUES
        (:supplier_id, :sku, :product_name, :category, :unit_price, :reorder_level)'
);

$statement->execute([
    ':supplier_id' => $supplierId,
    ':sku' => $sku,
    ':product_name' => $productName,
    ':category' => $category,
    ':unit_price' => $unitPrice,
    ':reorder_level' => $reorderLevel,
]);
```

## Useful Views

### Product inventory summary

`product_inventory_summary` combines product information with total stock across all branches.

```sql
SELECT *
FROM product_inventory_summary
ORDER BY product_name;
```

### Order total verification

`order_totals_check` compares each stored order total with the sum of its order-detail lines.

```sql
SELECT *
FROM order_totals_check
WHERE total_status <> 'OK';
```

## Important Design Notes

- Product details are stored in `products`.
- Branch-specific stock is stored in `inventory`.
- The combination of `branch_id` and `product_id` is unique in `inventory`.
- `order_details` resolves the many-to-many relationship between orders and products.
- `customer_id` in `orders` may be `NULL` for walk-in customers.
- Product deletion is restricted when the product is already used in inventory or sales records.
- Use strong passwords, encrypted backups, access controls, and server-side validation before deploying the system publicly.

## Project Context

This database was designed for the CS105 Information Management project as a normalized database proposal for a fictional BayanMart regional supermarket.
