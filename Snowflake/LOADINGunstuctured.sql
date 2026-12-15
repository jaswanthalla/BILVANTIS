-- Step 1: Create a new database to store JSON data
CREATE DATABASE load;

-- Step 2: Switch to the newly created database
USE DATABASE load;

-- Step 3: Create a schema to hold raw incoming data
CREATE SCHEMA RAW_DATA;

-- Step 4: Switch to the RAW_DATA schema
USE SCHEMA RAW_DATA;

-- Step 5: Create a file format for JSON files
-- This tells Snowflake how to read JSON data
CREATE OR REPLACE FILE FORMAT JSON_FMT
TYPE = JSON;

-- Step 6: Create an internal stage
-- JSON files can be uploaded here before loading into a table
CREATE OR REPLACE STAGE JSON_STAGE
FILE_FORMAT = JSON_FMT;

-- Step 7: View all stages available in the current schema
SHOW STAGES;

-- Step 8: Check the files available in the stage
LIST @JSON_STAGE;

-- Step 9: Create a table to store raw JSON data
-- VARIANT datatype is used to store semi-structured data like JSON
CREATE OR REPLACE TABLE RAW_CUSTOMERS
(
    RAW_DATA VARIANT
);

-- Step 10: Load JSON files from the stage into the table
COPY INTO RAW_CUSTOMERS
FROM @JSON_STAGE
FILE_FORMAT = (TYPE = 'JSON');

-- Step 11: Verify that the JSON data was loaded successfully
SELECT *
FROM RAW_CUSTOMERS;

-- Step 12: Display the Snowflake account identifier
-- Useful when working with external integrations
SELECT CURRENT_ORGANIZATION_NAME() || '-' || CURRENT_ACCOUNT_NAME()
AS ACCOUNT_IDENTIFIER;

-- Step 13: Check the currently logged-in Snowflake user
SELECT CURRENT_USER();