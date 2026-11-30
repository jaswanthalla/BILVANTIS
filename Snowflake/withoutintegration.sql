CREATE OR REPLACE PIPE SNOW_PIPE
AUTO_INGEST = TRUE
AS
COPY INTO CUSTOMER
FROM (
    SELECT
        $1,
        $2,
        $3,
        METADATA$FILENAME
    FROM @EXT_STAGE
)
FILE_FORMAT = CSV_FORMAT;
----------------------------------
CREATE OR REPLACE TABLE CUSTOMER (
    CUSTOMER_ID NUMBER,
    CUSTOMER_NAME STRING,
    CITY STRING,
    FILENAME VARCHAR(50)
);
---------------------------------------
CREATE OR REPLACE STAGE EXT_STAGE
URL = ''
CREDENTIALS = (
AWS_KEY_ID = ''
AWS_SECRET_KEY = ''
)
-- STORAGE_INTEGRATION = S3_INT
FILE_FORMAT = CSV_FORMAT;
---------------------------------------------
CREATE OR REPLACE FILE FORMAT CSV_FORMAT
TYPE = CSV
SKIP_HEADER = 1;
---------------------------------------------

SHOW PIPES;

DESCRIBE PIPE SNOW_PIPE;

LIST @EXT_STAGE;

SELECT * FROM CUSTOMER;

ALTER PIPE SNOW_PIPE REFRESH;

---------------------------------

-- notification_channel: arn:aws:sqs:ap-southeast-2:220929238372:sf-snowpipe-AIDATG4DIUVSL2IGYESKM-kiUObWeFBUnTl26CohiChQ

--------------------------------------

-- 1. Create FILE FORMAT
--         ↓
-- 2. Create CUSTOMER table
--         ↓
-- 3. Create S3 STAGE
--         ↓
-- 4. Create SNOWPIPE
--         ↓
-- 5. DESCRIBE PIPE (Get SQS ARN)
--         ↓
-- 6. Configure S3 Event Notification
--         ↓
-- 7. Upload CSV File to S3
--         ↓
-- 8. S3 Sends Event to SQS
--         ↓
-- 9. Snowpipe Receives Notification
--         ↓
-- 10. COPY INTO CUSTOMER Executes
--         ↓
-- 11. Data Appears in CUSTOMER Table