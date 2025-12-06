-- Check actual table structure to understand the schema
SELECT 
    t.name AS TableName,
    c.name AS ColumnName,
    ty.name AS DataType,
    c.max_length AS MaxLength,
    c.is_nullable AS IsNullable,
    c.is_identity AS IsIdentity
FROM sys.tables t
INNER JOIN sys.columns c ON t.object_id = c.object_id
INNER JOIN sys.types ty ON c.user_type_id = ty.user_type_id
WHERE t.name IN ('Users', 'Accounts', 'TradingLevels', 'Strategies', 'StrategySettings', 'IndicatorSettings', 'PairSelectionSettings', 'DataProviderSettings', 'NewsDetectorSettings')
ORDER BY t.name, c.column_id;
