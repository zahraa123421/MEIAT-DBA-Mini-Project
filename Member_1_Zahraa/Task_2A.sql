-- Step 1: User Creation and Verification

CONNECT SYSTEM

Create user meiat_training
Identified by &training_password
Default tablespace meiat_ts
Temporary tablespace temp
Quota 10M on meiat_ts;

Column username format A15

Select username,account_status,
Default_tablespace
From dba_users
Where username='MEIAT_TRAINING';


-- Step 2: Role Creation and Privileges

Create role meiat_training_role;

Grant create session,
Create table,
Create view
TO meiat_training_role;

Grant meiat_training_role TO meiat_training;

Select grantee,granted_role
From dba_role_privs
Where grantee='MEIAT_TRAINING';


-- Step 3: Profile Creation and Assignment

Create Profile meiat_training_profile Limit
Sessions_Per_User 2
Failed_Login_Attempts 3
Password_Life_Time 90;

ALTER SYSTEM SET resource_limit = TRUE;

Alter User meiat_training
Profile meiat_training_profile;


-- Step 4: Verification of Profile Restrictions

SELECT resource_name, Limit
FROM dba_profiles
WHERE profile = 'MEIAT_TRAINING_PROFILE';


-- Step 5: Verification of User Profile Assignment

SELECT username, profile,
account_status
FROM dba_users
WHERE username = 'MEIAT_TRAINING';

SHOW PARAMETER resource_limit


-- Step 6: Locking the User Account

ALTER USER meiat_training ACCOUNT LOCK;

Select username,account_status,
Default_tablespace
From dba_users
Where username='MEIAT_TRAINING';

Column username format A15

/


-- Step 7: Unlocking the User Account

ALTER USER meiat_training ACCOUNT UNLOCK;

Column username format A15

Select username,account_status,
Default_tablespace
From dba_users
Where username='MEIAT_TRAINING';
