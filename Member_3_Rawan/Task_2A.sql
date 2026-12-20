-- Step 1: Creating Finance Tablespace

CREATE TABLESPACE MEIAT_FINANCE_TS
DATAFILE 'C:\ORACLEXE\ORADATA\XE\MEIAT_FINANCE01.DBF'
SIZE 50M
AUTOEXTEND ON
NEXT 10M
MAXSIZE 200M
EXTENT MANAGEMENT LOCAL
SEGMENT SPACE MANAGEMENT AUTO;


-- Step 2: Creating Finance User

CREATE USER MEIAT_FINANCE
IDENTIFIED BY &finance_password
DEFAULT TABLESPACE MEIAT_FINANCE_TS
TEMPORARY TABLESPACE TEMP
QUOTA 20M ON MEIAT_FINANCE_TS;

GRANT CREATE SESSION TO MEIAT_FINANCE;

GRANT CREATE TABLE TO MEIAT_FINANCE;


-- Step 3: Creating and Assigning Finance Profile

CREATE PROFILE MEIAT_FINANCE_PROFILE LIMIT
SESSIONS_PER_USER 3
FAILED_LOGIN_ATTEMPTS 5
PASSWORD_LIFE_TIME 60;

ALTER SYSTEM SET RESOURCE_LIMIT = TRUE;

ALTER USER MEIAT_FINANCE
PROFILE MEIAT_FINANCE_PROFILE;


-- Step 4: Verifying Profile Restrictions

SET LINESIZE 100

COLUMN profile FORMAT A25
COLUMN resource_name FORMAT A25
COLUMN limit FORMAT A10

SELECT profile, resource_name, limit
FROM dba_profiles
WHERE profile = 'MEIAT_FINANCE_PROFILE'
AND resource_name IN
('SESSIONS_PER_USER',
'FAILED_LOGIN_ATTEMPTS',
'PASSWORD_LIFE_TIME');

SHOW PARAMETER resource_limit;


-- Step 5: Creating and Assigning Finance Role

CREATE ROLE MEIAT_FINANCE_ROLE;

GRANT MEIAT_FINANCE_ROLE TO MEIAT_FINANCE;

SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'MEIAT_FINANCE';


-- Step 6: Verifying Finance User

SELECT username, account_status,
default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'MEIAT_FINANCE';


-- Step 7: Increasing User Quota

ALTER USER MEIAT_FINANCE
QUOTA 30M ON MEIAT_FINANCE_TS;

SELECT username, tablespace_name,
max_bytes / 1024 / 1024 AS quota_mb
FROM dba_ts_quotas
WHERE username = 'MEIAT_FINANCE';


-- Step 8: Locking and Unlocking the User Account

ALTER USER MEIAT_FINANCE ACCOUNT LOCK;

SELECT username, account_status
FROM dba_users
WHERE username = 'MEIAT_FINANCE';

ALTER USER MEIAT_FINANCE ACCOUNT UNLOCK;

SELECT username, account_status
FROM dba_users
WHERE username = 'MEIAT_FINANCE';


-- Step 9: Testing Finance Account

CONNECT MEIAT_FINANCE

SHOW USER;


-- Step 10: Creating Payments Table

CREATE TABLE PAYMENTS (
    Payment_ID NUMBER PRIMARY KEY,
    Trainee_ID NUMBER NOT NULL,
    Amount NUMBER(10,2) CHECK (Amount > 0),
    Payment_Date DATE DEFAULT SYSDATE,
    Payment_Method VARCHAR2(30),
    Payment_Status VARCHAR2(20)
    CHECK (Payment_Status IN ('Paid','Pending'))
);


-- Step 11: Inserting Payment Records

INSERT INTO PAYMENTS
VALUES (101, 1001, 150, SYSDATE,
'Cash', 'Paid');

INSERT INTO PAYMENTS
VALUES (102, 1002, 250, SYSDATE,
'Bank Transfer', 'Paid');

INSERT INTO PAYMENTS
VALUES (103, 1003, 180, SYSDATE,
'Card', 'Pending');

COMMIT;

SELECT * FROM PAYMENTS;


-- Step 12: Assigning Object Privileges

GRANT SELECT, INSERT, UPDATE
ON PAYMENTS TO MEIAT_FINANCE_ROLE;


-- Step 13: Verifying Role Privileges

SELECT grantee, owner, table_name, privilege
FROM dba_tab_privs
WHERE grantee = 'MEIAT_FINANCE_ROLE';


-- Step 14: Verifying Tablespace Storage

SELECT tablespace_name,
bytes/1024/1024 AS size_mb,
autoextensible,
maxbytes/1024/1024 AS max_size_mb
FROM dba_data_files
WHERE tablespace_name = 'MEIAT_FINANCE_TS';
