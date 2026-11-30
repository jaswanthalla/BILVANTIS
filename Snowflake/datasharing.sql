--creating a DATABASE
CREATE DATABASE share;

CREATE SCHEMA share.PUBLIC;
--creating a source table

CREATE TABLE share.PUBLIC.CUSTOMERS
(
    CUSTOMER_ID NUMBER,
    CUSTOMER_NAME STRING
);

--inserting the data into the source table

INSERT INTO share.PUBLIC.CUSTOMERS
VALUES
(1,'JOHN'),
(2,'SMITH');

--creating a share OBJECT

CREATE SHARE CUSTOMER_SHARE;

--viewing the shares
SHOW SHARES;

--granting the permission to the USER
GRANT USAGE
ON DATABASE share
TO SHARE CUSTOMER_SHARE;

--granting the permission to the SCHEMA
GRANT USAGE
ON SCHEMA share.PUBLIC
TO SHARE CUSTOMER_SHARE;


--granting the permission to the TABLE
GRANT SELECT
ON TABLE share.PUBLIC.CUSTOMERS
TO SHARE CUSTOMER_SHARE;

--sharing the account to the another snowflake user by providing their account details
ALTER SHARE CUSTOMER_SHARE
ADD ACCOUNTS = ***************;

--viewing what privileges have already been granted to the share.
SHOW GRANTS TO SHARE CUSTOMER_SHARE;