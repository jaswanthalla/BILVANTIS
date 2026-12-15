-- Step 1: Verify the data present in the SOURCE_EMPLOYEE table
SELECT *
FROM SOURCE_EMPLOYEE;

-- Step 2: Delete the SOURCE_EMPLOYEE table from the database
DROP TABLE SOURCE_EMPLOYEE;

-- Step 3: Restore the dropped SOURCE_EMPLOYEE table using the UNDROP command
UNDROP TABLE SOURCE_EMPLOYEE;