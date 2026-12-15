/*=========================================================
 STEP 1: CREATE A FILE FORMAT
 Purpose:
 Tell Snowflake how to read the incoming CSV files.

 In this example:
 - Files are CSVs
 - The first row contains column headers
 - Snowflake should skip the header row while loading data
=========================================================*/
CREATE OR REPLACE FILE FORMAT CSV_FORMAT
TYPE = CSV
SKIP_HEADER = 1;


/*=========================================================
 STEP 2: CREATE THE TARGET TABLE
 Purpose:
 This table will store customer records coming from S3.

 FILENAME column helps identify which file each row
 was loaded from.
=========================================================*/
CREATE OR REPLACE TABLE CUSTOMER (
    CUSTOMER_ID NUMBER,
    CUSTOMER_NAME STRING,
    CITY STRING,
    FILENAME VARCHAR(50)
);


/*=========================================================
 STEP 3: CREATE AN EXTERNAL STAGE
 Purpose:
 Connect Snowflake to the S3 bucket where files arrive.

 Think of a Stage as a bridge that allows Snowflake
 to access files stored in cloud storage.

 Note:
 For real projects, use STORAGE INTEGRATION instead
 of hardcoding AWS credentials.
=========================================================*/
CREATE OR REPLACE STAGE EXT_STAGE
URL = 's3://yash90011/'
CREDENTIALS = (
    AWS_KEY_ID = ''
    AWS_SECRET_KEY = ''
)
FILE_FORMAT = CSV_FORMAT;


/*=========================================================
 STEP 4: CREATE A SNOWPIPE
 Purpose:
 Automatically load new files arriving in S3 into
 the CUSTOMER table.

 What happens?
 1. A file lands in S3.
 2. Snowpipe detects the new file.
 3. Data is copied into CUSTOMER automatically.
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
        $1 AS CUSTOMER_ID,
        $2 AS CUSTOMER_NAME,
        $3 AS CITY,
        METADATA$FILENAME AS FILENAME
    FROM @EXT_STAGE
)
FILE_FORMAT = CSV_FORMAT;


/*=========================================================
 STEP 5: GET THE NOTIFICATION CHANNEL
 Purpose:
 Snowflake generates an SQS Queue ARN.

 AWS uses this ARN to notify Snowflake whenever
 a new file arrives in the S3 bucket.
=========================================================*/
DESCRIBE PIPE SNOW_PIPE;


/*=========================================================
 STEP 6: CONFIGURE AWS EVENT NOTIFICATIONS
 Purpose:
 Inform AWS to send a message whenever a new file
 is uploaded to the bucket.

 AWS Console Steps:
 S3 Bucket
   → Properties
   → Event Notifications
   → Create Event Notification

 Event Type:
   Object Created (All)

 Destination:
   SQS Queue

 Queue ARN:
   Copy the Notification Channel value from
   DESCRIBE PIPE output.
=========================================================*/


/*=========================================================
 STEP 7: VERIFY STAGE ACCESS
 Purpose:
 Make sure Snowflake can see files inside the
 S3 bucket.

 If files are listed successfully,
 the connection is working properly.
=========================================================*/
LIST @EXT_STAGE;


/*=========================================================
 STEP 8: UPLOAD A CSV FILE TO S3
 Example File:

 CUSTOMER_ID,CUSTOMER_NAME,CITY
 1,John,New York
 2,Ram,Hyderabad
 3,Sam,London

 Once uploaded:
 S3 → Event Notification → Snowpipe →
 CUSTOMER Table
=========================================================*/


/*=========================================================
 STEP 9: VERIFY THE DATA LOAD
 Purpose:
 Confirm that Snowpipe successfully copied
 the records into the CUSTOMER table.

 Expected Result:
 Customer records should be visible along with
 the file name they came from.
=========================================================*/
SELECT *
FROM CUSTOMER;


/*=========================================================
 STEP 10: MANUALLY REFRESH THE PIPE
 Purpose:
 Load files that already existed before the pipe
 was created.

 Useful when:
 - Snowpipe was created after files were uploaded
 - Event notifications were temporarily unavailable
=========================================================*/
ALTER PIPE SNOW_PIPE REFRESH;


/*=========================================================
 TROUBLESHOOTING COMMANDS
=========================================================*/

-- View all Snowpipes available in the current database
SHOW PIPES;

-- View pipe details and notification channel information
DESCRIBE PIPE SNOW_PIPE;

-- Check whether Snowflake can see files in the stage
LIST @EXT_STAGE;

-- Verify that data has been loaded successfully
SELECT * FROM CUSTOMER;

-- Force Snowpipe to scan the stage again
ALTER PIPE SNOW_PIPE REFRESH;


/*=========================================================
 END-TO-END FLOW

 CSV FILE
    ↓
 AWS S3 BUCKET
    ↓
 EVENT NOTIFICATION
    ↓
 SQS QUEUE
    ↓
 SNOWPIPE
    ↓
 CUSTOMER TABLE

 Snowpipe continuously listens for new files and
 loads data automatically without manual COPY commands.
=========================================================*/