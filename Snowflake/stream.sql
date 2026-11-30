create database stream;
use database stream;

create schema public;
use schema stream.public;

--creating a source table

CREATE OR REPLACE TABLE EMPLOYEE
(
    EMP_ID NUMBER,
    EMP_NAME STRING,
    SALARY NUMBER
);


--creating a STREAM

CREATE OR REPLACE STREAM stream_name
ON TABLE EMPLOYEE;

show streams;

--describing the  stream

desc stream stream_name;


--inserting the values in the source table

INSERT INTO EMPLOYEE
VALUES
(2,'MARY',99999);


--reading the stream

select * from stream_name;


--viewing insert recordes

SELECT *
FROM stream_name
WHERE METADATA$ACTION='INSERT';

--updating the source table 

UPDATE EMPLOYEE
SET SALARY = 11
WHERE EMP_ID = 2;

--viewing the stream

select * from stream_name;


--detecting updates

SELECT *
FROM stream_name
WHERE METADATA$ISUPDATE = FALSE;


--delete operation

DELETE FROM EMPLOYEE
WHERE EMP_ID = 1;

select * from stream_name;

--viewing deleted records

SELECT *
FROM stream_name
WHERE METADATA$ACTION='DELETE';

--checks whether stream has data

SELECT SYSTEM$STREAM_HAS_DATA('stream_name');


