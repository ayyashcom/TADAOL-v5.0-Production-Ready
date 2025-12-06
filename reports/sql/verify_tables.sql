-- =============================================
-- TADAOL v5.0 - Database Tables Verification
-- =============================================

USE [TadaolDb];
GO

PRINT '🔍 Verifying all 19 tables created from Entities...';
PRINT '';

-- List all tables
SELECT 
    TABLE_NAME,
    TABLE_TYPE,
    TABLE_CATALOG
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE' 
AND TABLE_CATALOG = 'TadaolDb'
ORDER BY TABLE_NAME;
GO

PRINT '';
PRINT '📊 Expected tables from Entities:';
PRINT '1. Tenants';
PRINT '2. Users';
PRINT '3. TradingLevels';
PRINT '4. Strategies';
PRINT '5. Accounts';
PRINT '6. Orders';
PRINT '7. Positions';
PRINT '8. Trades';
PRINT '9. MarketData';
PRINT '10. AiActions';
PRINT '11. AiModelPerformanceLogs';
PRINT '12. TradeAudits';
PRINT '13. SystemDefaults';
PRINT '14. DataProviderSettings';
PRINT '15. IndicatorSettings';
PRINT '16. NewsDetectorSettings';
PRINT '17. PairSelectionSettings';
PRINT '18. PortfolioStrategies';
PRINT '19. StrategySettings';
PRINT '';

-- Count tables
DECLARE @ActualCount INT;
DECLARE @ExpectedCount INT = 19;

SELECT @ActualCount = COUNT(*)
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE' 
AND TABLE_CATALOG = 'TadaolDb';

PRINT CONCAT('📈 Actual tables found: ', @ActualCount);
PRINT CONCAT('🎯 Expected tables: ', @ExpectedCount);

IF @ActualCount = @ExpectedCount
BEGIN
    PRINT '🎉 SUCCESS: All tables have been created successfully!';
END
ELSE
BEGIN
    PRINT '⚠️ WARNING: Table count mismatch. Please verify.';
END

PRINT '';
PRINT '✅ Verification completed!';
GO
