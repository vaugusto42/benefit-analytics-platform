USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE STORAGE INTEGRATION BENEFIT_S3_INT
    TYPE = EXTERNAL_STAGE
    STORAGE_PROVIDER = 'S3'
    ENABLED = TRUE
    -- Replace <YOUR_AWS_ROLE_ARN> with the IAM Role created
    STORAGE_AWS_ROLE_ARN = '<AWS_ROLE_ARN>'
    -- for Snowflake read access to the S3 raw layer.
    STORAGE_ALLOWED_LOCATIONS = (
        's3://benefit-analytics/raw/'
    );