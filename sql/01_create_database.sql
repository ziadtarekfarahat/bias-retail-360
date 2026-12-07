/* BIAS Retail 360 | SQL Server 2025 Developer (development/testing only) */
IF DB_ID(N'BIAS_Retail360') IS NULL
BEGIN
    CREATE DATABASE BIAS_Retail360;
END;
GO
USE BIAS_Retail360;
GO
