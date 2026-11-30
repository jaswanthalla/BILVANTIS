/*=========================================================
 STEP 1: CREATE FILE FORMAT
 Purpose: Define how Snowflake should read CSV files
=========================================================*/
CREATE OR REPLACE FILE FORMAT CSV_FORMAT
TYPE = CSV
SKIP_HEADER = 1;
 
 
/*=========================================================
 STEP 2: CREATE TARGET TABLE
 Purpose: Store customer data loaded from S3
=========================================================*/
CREATE OR REPLACE TABLE CUSTOMER (
    CUSTOMER_ID NUMBER,
    CUSTOMER_NAME STRING,
    CITY STRING,
    FILENAME VARCHAR(50)
);
 
 
/*=========================================================
 STEP 3: CREATE EXTERNAL STAGE
 Purpose: Connect Snowflake to the S3 bucket
 Note: Use STORAGE INTEGRATION in production
=========================================================*/
CREATE OR REPLACE STAGE EXT_STAGE
URL = 's3://yash90011/'
CREDENTIALS = (
    AWS_KEY_ID = ''
    AWS_SECRET_KEY = ''
)
FILE_FORMAT = CSV_FORMAT;
 
 
/*=========================================================
 STEP 4: CREATE SNOWPIPE
 Purpose: Automatically load files from S3 into CUSTOMER
=========================================================*/
CREATE OR REPLACE PIPE SNOW_PIPE
-- AUTO_INGEST = TRUE
AS
COPY INTO CUSTOMER
(
    CUSTOMER_ID,
    CUSTOMER_NAME,
    CITY,
    FILENAME
)
FROM
(
    SELECT
        $1,
        $2,
        $3,
        METADATA$FILENAME
    FROM @EXT_STAGE2
)
FILE_FORMAT = CSV_FORMAT;
 
 
/*=========================================================
 STEP 5: GET NOTIFICATION CHANNEL (SQS ARN)
 Purpose: Required for configuring S3 event notifications
=========================================================*/
DESCRIBE PIPE SNOW_PIPE;
 
 
/*=========================================================
 STEP 6: CONFIGURE AWS S3 EVENT NOTIFICATION
 (Performed in AWS Console)
 
 Bucket → Properties → Event Notifications
 
 Event Type:
     Object Created (All)
 
 Destination:
     SQS Queue
 
 Queue ARN:
     Copy from DESCRIBE PIPE output
=========================================================*/
 
 
/*=========================================================
 STEP 7: VERIFY STAGE ACCESS
 Purpose: Check whether Snowflake can see files in S3
=========================================================*/
LIST @EXT_STAGE;
 
 
/*=========================================================
 STEP 8: UPLOAD CSV FILE TO S3
 Example CSV:
 
 CUSTOMER_ID,CUSTOMER_NAME,CITY
 1,John,New York
 2,Ram,Hyderabad
 3,Sam,London
=========================================================*/
 
 
/*=========================================================
 STEP 9: VERIFY DATA LOAD
 Purpose: Confirm Snowpipe loaded the data
=========================================================*/
SELECT * FROM CUSTOMER;
 
 
/*=========================================================
 STEP 10: MANUAL REFRESH (OPTIONAL)
 Purpose: Load files that existed before pipe creation
=========================================================*/
ALTER PIPE SNOW_PIPE REFRESH;
 
 
/*=========================================================
 USEFUL COMMANDS FOR TROUBLESHOOTING
=========================================================*/
 
-- View all pipes
SHOW PIPES;
 
-- View pipe details including notification channel
DESCRIBE PIPE SNOW_PIPE;
 
-- View files visible in stage
LIST @EXT_STAGE;
 
-- Check data loaded into table
SELECT * FROM CUSTOMER;
 
-- Force re-scan of stage
ALTER PIPE SNOW_PIPE REFRESH;