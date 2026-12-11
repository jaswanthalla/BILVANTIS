-- Create a database if it does not already exist
CREATE DATABASE IF NOT EXISTS with_db;

-- Create a schema inside the database
CREATE SCHEMA IF NOT EXISTS with_db.public;

-- Set the current schema for all subsequent operations
USE SCHEMA with_db.public;

-- Create a CSV file format and skip the header row
CREATE OR REPLACE FILE FORMAT CSV_FORMAT
TYPE = CSV
SKIP_HEADER = 1;

-- Create a table to store customer data
CREATE OR REPLACE TABLE CUSTOMER
(
    CUSTOMER_ID NUMBER,      -- Unique customer identifier
    CUSTOMER_NAME STRING,    -- Customer name
    CITY STRING,             -- Customer city
    FILENAME VARCHAR         -- Source file name
);

-- Create a storage integration to connect Snowflake with AWS S3
CREATE STORAGE INTEGRATION S3_with
TYPE = EXTERNAL_STAGE
STORAGE_PROVIDER = S3
ENABLED = TRUE
STORAGE_AWS_ROLE_ARN = ''      -- AWS IAM Role ARN
STORAGE_ALLOWED_LOCATIONS = (''); -- Allowed S3 bucket path

-- View storage integration details and generated IAM user
DESC INTEGRATION S3_with;

-- Create an external stage pointing to the S3 location
CREATE STAGE EXT_STAGE2
URL = ''                       -- S3 bucket path
STORAGE_INTEGRATION = S3_with
FILE_FORMAT = CSV_FORMAT;

-- List all files available in the external stage
LIST @WITH_DB.PUBLIC.EXT_STAGE2;