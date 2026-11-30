--creating a source table


CREATE TABLE EMPLOYEE1
(
 EMP_ID NUMBER,
 EMP_NAME STRING,
 SALARY NUMBER
);


--creating a stream for the source TABLE

CREATE OR REPLACE STREAM new_STREAM
ON TABLE EMPLOYEE1;

--creating a task for that source TABLE

CREATE OR REPLACE TASK LOAD_TASK
WAREHOUSE = COMPUTE_WH
SCHEDULE = '60 MINUTE'
AS
INSERT INTO EMP_HISTORY
SELECT
EMP_ID,
EMP_NAME,
SALARY
FROM new_STREAM;

--ENABLE the TASK

ALTER TASK LOAD_TASK suspend;


--now we have to insert the values into the table

-- truncate table employee1;

INSERT INTO EMPLOYEE1
VALUES
(1,'SMITH',10000),
(2,'AJ',20000),
(3,'Srinivas',30000),
(4,'Ravi',40000),
(5,'Teja',50000);


select * from new_stream;



select * from emp_history;

SELECT SYSTEM$STREAM_HAS_DATA('new_stream');

CREATE TABLE IF NOT EXISTS EMP_HISTORY (
    EMP_ID INT,
    EMP_NAME VARCHAR,
    SALARY NUMBER
);



show roles;

show streams;