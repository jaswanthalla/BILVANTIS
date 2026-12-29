-- Get the organization and account name to identify our Snowflake account.
SELECT CURRENT_ORGANIZATION_NAME() || '-' || CURRENT_ACCOUNT_NAME();


-- Get the Snowflake account identifier and give it a readable column name.
SELECT CURRENT_ORGANIZATION_NAME() || '-' || CURRENT_ACCOUNT_NAME() AS ACCOUNT_ID;


-- Check which role we are currently using.
SELECT CURRENT_ROLE();


-- See the warehouses available in our Snowflake account.
SHOW WAREHOUSES;


-- Check the databases that are already available.
SHOW DATABASES;



-- Switch to ACCOUNTADMIN to set up the required Snowflake resources.
USE ROLE ACCOUNTADMIN;


-- Make sure the ACCOUNTADMIN role exists.
CREATE ROLE IF NOT EXISTS ACCOUNTADMIN;


-- Create a small warehouse that dbt can use to run SQL queries and models.
-- Auto-suspend stops the warehouse after 60 seconds of inactivity.
-- Auto-resume starts it again whenever a query needs to run.
CREATE WAREHOUSE IF NOT EXISTS COMPUTE_WH
    WAREHOUSE_SIZE = XSMALL
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;


-- Create a separate database for our dbt project.
CREATE DATABASE IF NOT EXISTS db_dbt;


-- RAW schema stores the original source data before transformations.
CREATE SCHEMA IF NOT EXISTS db_dbt.RAW;


-- This schema stores the tables and views created by dbt.
CREATE SCHEMA IF NOT EXISTS db_dbt.schema_dbt;



-- Give ACCOUNTADMIN permission to use the warehouse and database.
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE ACCOUNTADMIN;
GRANT USAGE ON DATABASE db_dbt TO ROLE ACCOUNTADMIN;


-- Allow the role to access the RAW schema and read its existing tables.
GRANT USAGE ON SCHEMA db_dbt.RAW TO ROLE ACCOUNTADMIN;
GRANT SELECT ON ALL TABLES IN SCHEMA db_dbt.RAW TO ROLE ACCOUNTADMIN;


-- Also allow reading any new tables added to RAW in the future.
GRANT SELECT ON FUTURE TABLES IN SCHEMA db_dbt.RAW TO ROLE ACCOUNTADMIN;



-- Give dbt access to its target schema.
GRANT USAGE ON SCHEMA db_dbt.schema_dbt TO ROLE ACCOUNTADMIN;


-- Allow dbt to create tables for models and seeds.
GRANT CREATE TABLE ON SCHEMA db_dbt.schema_dbt TO ROLE ACCOUNTADMIN;


-- Allow dbt to create views for models configured as views.
GRANT CREATE VIEW ON SCHEMA db_dbt.schema_dbt TO ROLE ACCOUNTADMIN;


-- Allow the role to create stages when needed for loading data.
GRANT CREATE STAGE ON SCHEMA db_dbt.schema_dbt TO ROLE ACCOUNTADMIN;


-- Allow the role to create file formats for working with data files.
GRANT CREATE FILE FORMAT ON SCHEMA db_dbt.schema_dbt TO ROLE ACCOUNTADMIN;



-- Create a customers table in the RAW schema.
-- This table stores basic customer details and their last update time.
CREATE TABLE IF NOT EXISTS db_dbt.RAW.CUSTOMERS (
    CUSTOMER_ID NUMBER,
    FIRST_NAME VARCHAR,
    EMAIL VARCHAR,
    UPDATED_AT TIMESTAMP_NTZ
);



-- Create an orders table to store customer purchase details.
-- CUSTOMER_ID helps us connect each order to its customer.
CREATE TABLE IF NOT EXISTS db_dbt.RAW.ORDERS (
    ORDER_ID NUMBER,
    CUSTOMER_ID NUMBER,
    ORDER_DATE DATE,
    AMOUNT NUMBER(10, 2),
    UPDATED_AT TIMESTAMP_NTZ
);



-- Add two sample customers to the RAW table.
-- VALUES provides the sample records directly in the query.
-- NOT EXISTS checks whether the customer ID is already present.
-- This helps avoid inserting the same customer again when we rerun the query.
INSERT INTO db_dbt.RAW.CUSTOMERS (
    CUSTOMER_ID,
    FIRST_NAME,
    EMAIL,
    UPDATED_AT
)
SELECT
    column1,
    column2,
    column3,
    column4::TIMESTAMP_NTZ
FROM VALUES
    (1, 'Ava', 'ava@example.com', '2026-01-10 09:00:00'),
    (2, 'Noah', 'noah@example.com', '2026-01-11 10:30:00')
WHERE NOT EXISTS (
    SELECT 1
    FROM db_dbt.RAW.CUSTOMERS existing
    WHERE existing.CUSTOMER_ID = column1
);



-- Insert sample orders for the customers we created.
-- The date and timestamp values are converted to their correct data types.
-- NOT EXISTS prevents inserting an order if its ID is already present.
INSERT INTO db_dbt.RAW.ORDERS (
    ORDER_ID,
    CUSTOMER_ID,
    ORDER_DATE,
    AMOUNT,
    UPDATED_AT
)
SELECT
    column1,
    column2,
    column3::DATE,
    column4,
    column5::TIMESTAMP_NTZ
FROM VALUES
    (1001, 1, '2026-01-12', 45.50, '2026-01-12 12:00:00'),
    (1002, 2, '2026-01-13', 80.00, '2026-01-13 15:00:00')
WHERE NOT EXISTS (
    SELECT 1
    FROM db_dbt.RAW.ORDERS existing
    WHERE existing.ORDER_ID = column1
);



-- Check whether the customer records were inserted correctly.
SELECT *
FROM db_dbt.RAW.CUSTOMERS
ORDER BY CUSTOMER_ID;


-- Check the order records and display them in order ID sequence.
SELECT *
FROM db_dbt.RAW.ORDERS
ORDER BY ORDER_ID;



-- Assign ACCOUNTADMIN to the user AJ123.
-- This gives the user access to the account's highest administrative role.
GRANT ROLE ACCOUNTADMIN TO USER AJ123;



-- Check the staging customers model created by dbt.
-- This helps us verify that the customer transformation ran successfully.
SELECT *
FROM DB_DBT.SCHEMA_DBT.STG_CUSTOMERS;



-- View the data in the NEW table or view inside the dbt target schema.
SELECT *
FROM DB_DBT.SCHEMA_DBT.NEW;