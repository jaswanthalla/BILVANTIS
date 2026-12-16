-- Drop existing database if it exists
DROP DATABASE IF EXISTS intro_sql;

-- Create a new database
CREATE DATABASE intro_sql;

-- Switch to the database
USE intro_sql;

-- Create employees table
CREATE TABLE employees (
    id INT NOT NULL AUTO_INCREMENT,      -- Employee ID
    first_name VARCHAR(255) NOT NULL,   -- First name
    last_name VARCHAR(255),             -- Last name
    dept VARCHAR(255),                  -- Department
    PRIMARY KEY (id)
);

-- Insert employee records
INSERT INTO employees (...);

-- Create customers table
CREATE TABLE customers (
    id INT NOT NULL AUTO_INCREMENT,      -- Customer ID
    employee_id INT,                     -- Assigned employee
    company_name VARCHAR(255) NOT NULL,  -- Company name
    address VARCHAR(255),                -- Address
    city VARCHAR(255),                   -- City
    region VARCHAR(255),                 -- Region/State
    country VARCHAR(255),                -- Country
    phone VARCHAR(255),                  -- Phone number
    PRIMARY KEY (id),

    -- Relationship with employees table
    FOREIGN KEY (employee_id) REFERENCES employees(id)
);

-- Insert customer records
INSERT INTO customers (...);

-- Create orders table
CREATE TABLE orders (
    id INT NOT NULL AUTO_INCREMENT,   -- Order ID
    customer_id INT NOT NULL,         -- Customer placing order
    order_date DATE,                  -- Order date
    shipper VARCHAR(255),             -- Shipping company
    freight FLOAT,                    -- Shipping cost
    PRIMARY KEY (id),

    -- Relationship with customers table
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Insert order records
INSERT INTO orders (...);

-- Create products table
CREATE TABLE products (
    id INT NOT NULL AUTO_INCREMENT,   -- Product ID
    product_name VARCHAR(255),        -- Product name
    category VARCHAR(255),            -- Product category
    unit_price FLOAT,                 -- Price per unit
    units_in_stock INT,               -- Available stock
    discontinued BOOL,                -- 1 = Discontinued, 0 = Active
    PRIMARY KEY (id)
);

-- Insert product records
INSERT INTO products (...);