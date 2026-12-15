-- Step 1: Create the source employee table where new employee records will be added
CREATE TABLE EMPLOYEE1
(
    EMP_ID NUMBER,
    EMP_NAME STRING,
    SALARY NUMBER
);

-- Step 2: Create a stream on the source table
-- The stream tracks all new changes made to EMPLOYEE1
CREATE OR REPLACE STREAM NEW_STREAM
ON TABLE EMPLOYEE1;

-- Step 3: Create the target history table
-- This table stores all employee records captured by the stream
CREATE TABLE IF NOT EXISTS EMP_HISTORY
(
    EMP_ID INT,
    EMP_NAME VARCHAR,
    SALARY NUMBER
);

-- Step 4: Create a task to automatically move data
-- from the stream into the history table every 60 minutes
CREATE OR REPLACE TASK LOAD_TASK
WAREHOUSE = COMPUTE_WH
SCHEDULE = '60 MINUTE'
AS
INSERT INTO EMP_HISTORY
SELECT
    EMP_ID,
    EMP_NAME,
    SALARY
FROM NEW_STREAM;

-- Step 5: Suspend the task
-- Use this when you want to temporarily stop automatic execution
ALTER TASK LOAD_TASK SUSPEND;

-- Step 6: Insert sample employee records into the source table
INSERT INTO EMPLOYEE1
VALUES
    (1,'SMITH',10000),
    (2,'AJ',20000),
    (3,'SRINIVAS',30000),
    (4,'RAVI',40000),
    (5,'TEJA',50000);

-- Optional: Clear all records from the source table
-- TRUNCATE TABLE EMPLOYEE1;

-- Step 7: View the changes captured by the stream
SELECT *
FROM NEW_STREAM;

-- Step 8: View the records loaded into the history table
SELECT *
FROM EMP_HISTORY;

-- Step 9: Check whether the stream currently contains unread data
SELECT SYSTEM$STREAM_HAS_DATA('NEW_STREAM');

-- Step 10: View all available roles in the current account
SHOW ROLES;

-- Step 11: View all streams available in the current database/schema
SHOW STREAMS;