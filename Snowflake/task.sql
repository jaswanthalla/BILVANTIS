-- ==========================================
-- 1. CREATE DATABASE AND SCHEMA
-- ==========================================
 
CREATE OR REPLACE DATABASE TASK_DEMO;
USE DATABASE TASK_DEMO;
 
CREATE OR REPLACE SCHEMA TASK_DEMO;
USE SCHEMA TASK_DEMO;
 
 
-- ==========================================
-- 2. CREATE TABLES
-- ==========================================
 
CREATE OR REPLACE TABLE SOURCE_EMPLOYEE (
    EMP_ID INT,
    EMP_NAME VARCHAR(100),
    SALARY NUMBER
);
 
CREATE OR REPLACE TABLE RAW_EMPLOYEE (
    EMP_ID INT,
    EMP_NAME VARCHAR(100),
    SALARY NUMBER
);
 
CREATE OR REPLACE TABLE CLEAN_EMPLOYEE (
    EMP_ID INT,
    EMP_NAME VARCHAR(100),
    SALARY NUMBER
);
 
CREATE OR REPLACE TABLE EMPLOYEE_REPORT (
    TOTAL_EMPLOYEES INT,
    TOTAL_SALARY NUMBER
);
 
 
-- ==========================================
-- 3. INSERT SAMPLE DATA
-- ==========================================
 
INSERT INTO SOURCE_EMPLOYEE VALUES
(1, 'John', 50000),
(2, 'David', 60000),
(3, 'Smith', 70000);

select * from SOURCE_EMPLOYEE;
 
-- ==========================================
-- 4. CREATE STORED PROCEDURE
-- ==========================================
 
CREATE OR REPLACE PROCEDURE GENERATE_REPORT()
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
BEGIN
 
    INSERT INTO EMPLOYEE_REPORT
    SELECT
        COUNT(*),
        COALESCE(SUM(SALARY), 0)
    FROM CLEAN_EMPLOYEE;
 
    RETURN 'Report Generated Successfully';
 
END;
$$;
 
 
-- ==========================================
-- 5. CREATE ROOT TASK (CRON SCHEDULE)
-- ==========================================
 
CREATE OR REPLACE TASK LOAD_EMPLOYEE_TASK
    WAREHOUSE = COMPUTE_WH
    -- SCHEDULE = 'USING CRON 15 * * * * UTC'
    SUSPEND_TASK_AFTER_NUM_FAILURES = 3
AS
    INSERT INTO RAW_EMPLOYEE
    SELECT * FROM SOURCE_EMPLOYEE;
 
 
-- ==========================================
-- 6. CREATE CHILD TASK
-- ==========================================
 
CREATE OR REPLACE TASK CLEAN_EMPLOYEE_TASK
    WAREHOUSE = COMPUTE_WH
    AFTER LOAD_EMPLOYEE_TASK
AS
    INSERT INTO CLEAN_EMPLOYEE
    SELECT *
    FROM RAW_EMPLOYEE
    WHERE EMP_ID IS NOT NULL;
 
 
-- ==========================================
-- 7. CREATE ANOTHER CHILD TASK
-- ==========================================
 
CREATE OR REPLACE TASK REPORT_EMPLOYEE_TASK
    WAREHOUSE = COMPUTE_WH
    AFTER CLEAN_EMPLOYEE_TASK
AS
    CALL GENERATE_REPORT();
 
 
-- ==========================================
-- 8. ENABLE COMPLETE TASK TREE
-- ==========================================
 
SELECT SYSTEM$TASK_DEPENDENTS_ENABLE(
    'TASK_DEMO.TASK_DEMO.LOAD_EMPLOYEE_TASK'
);
 
 
-- ==========================================
-- 9. EXECUTE ROOT TASK MANUALLY
-- ==========================================
 
EXECUTE TASK LOAD_EMPLOYEE_TASK;
 
 
-- ==========================================
-- 10. CHECK ALL TASKS
-- ==========================================
 
SHOW TASKS IN SCHEMA TASK_DEMO;
 
 
-- ==========================================
-- 11. CHECK TASK EXECUTION HISTORY
-- ==========================================
 
SELECT
    NAME,
    STATE,
    SCHEDULED_TIME,
    COMPLETED_TIME,
    ERROR_CODE,
    ERROR_MESSAGE
FROM TABLE(
    TASK_DEMO_DB.INFORMATION_SCHEMA.TASK_HISTORY(
        SCHEDULED_TIME_RANGE_START =>
            DATEADD('HOUR', -24, CURRENT_TIMESTAMP())
    )
)
ORDER BY SCHEDULED_TIME DESC;
 
 
-- ==========================================
-- 12. CHECK FINAL OUTPUT
-- ==========================================
 
SELECT * FROM SOURCE_EMPLOYEE;
SELECT * FROM RAW_EMPLOYEE;
SELECT * FROM CLEAN_EMPLOYEE;
SELECT * FROM EMPLOYEE_REPORT;
 
-- Root task must be suspended before modifying the graph
ALTER TASK load_employee_task SUSPEND;
 
ALTER TASK load_employee_task
SET TASK_AUTO_RETRY_ATTEMPTS = 3;
 
ALTER TASK load_employee_task
SET SUSPEND_TASK_AFTER_NUM_FAILURES = 5;
 
-- Resume the root and all child tasks
SELECT SYSTEM$TASK_DEPENDENTS_ENABLE(
    'TASK_DEMO_DB.TASK_DEMO_SCHEMA.LOAD_EMPLOYEE_TASK'
);
 
 
-- Task History
SELECT * FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY()) ORDER BY SCHEDULED_TIME DESC;
 
-- Task Dependencies
SELECT * FROM TABLE(INFORMATION_SCHEMA.TASK_DEPENDENTS(TASK_NAME => 'TASK_DEMO_DB.TASK_DEMO_SCHEMA.LOAD_EMPLOYEE_TASK', RECURSIVE => TRUE));

show tasks;


SELECT CURRENT_ORGANIZATION_NAME() || '.' || CURRENT_ACCOUNT_NAME() AS ACCOUNT_ID;
