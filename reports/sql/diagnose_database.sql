-- Diagnose current database state
-- List all tables
SELECT name AS TableName 
FROM sys.tables 
WHERE type = 'U' 
ORDER BY name;

-- Check if key tables exist and their row counts
SELECT 
    t.name AS TableName,
    p.rows AS [RowCount]
FROM sys.tables t
LEFT JOIN sys.partitions p ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
ORDER BY t.name;

-- Check for any existing data in key tables
IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Tenants')
BEGIN
    SELECT 'Tenants' as TableExists, COUNT(*) as [RowCount] FROM Tenants;
END

IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Users')
BEGIN
    SELECT 'Users' as TableExists, COUNT(*) as [RowCount] FROM Users;
END

IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Accounts')
BEGIN
    SELECT 'Accounts' as TableExists, COUNT(*) as [RowCount] FROM Accounts;
END

IF EXISTS (SELECT * FROM sys.tables WHERE name = 'SystemDefaults')
BEGIN
    SELECT 'SystemDefaults' as TableExists, COUNT(*) as [RowCount] FROM SystemDefaults;
END

IF EXISTS (SELECT * FROM sys.tables WHERE name = 'TradingLevels')
BEGIN
    SELECT 'TradingLevels' as TableExists, COUNT(*) as [RowCount] FROM TradingLevels;
END

-- Check __EFMigrationsHistory table
IF EXISTS (SELECT * FROM sys.tables WHERE name = '__EFMigrationsHistory')
BEGIN
    SELECT '__EFMigrationsHistory' as TableExists, COUNT(*) as [RowCount] FROM __EFMigrationsHistory;
END
ELSE
BEGIN
    SELECT '__EFMigrationsHistory' as TableExists, 0 as [RowCount];
END
