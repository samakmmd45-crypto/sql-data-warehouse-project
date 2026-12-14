/*
===============================================================================
Init Script: Database and Schemas
===============================================================================
Purpose:
    Creates the datawarehouse database and the bronze, silver and gold schemas.
    Safe to re-run: existing objects are left untouched.

Usage:
    Run first, once.
===============================================================================
*/

USE master;
GO

IF DB_ID('datawarehouse') IS NULL
    CREATE DATABASE datawarehouse;
GO

USE datawarehouse;
GO

IF SCHEMA_ID('bronze') IS NULL
    EXEC('CREATE SCHEMA bronze');
GO

IF SCHEMA_ID('silver') IS NULL
    EXEC('CREATE SCHEMA silver');
GO

IF SCHEMA_ID('gold') IS NULL
    EXEC('CREATE SCHEMA gold');
GO
