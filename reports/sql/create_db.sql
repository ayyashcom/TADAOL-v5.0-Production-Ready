IF EXISTS (SELECT name FROM sys.databases WHERE name = 'TadaolDB')
BEGIN
    DROP DATABASE TadaolDB
END
GO

CREATE DATABASE TadaolDB
GO
