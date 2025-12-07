-- Fix Monitor Issues - TADAOL v5.0
-- إصلاح مشاكل المراقبة
-- Created: 2025-12-06 20:43:00 UTC

-- Fix PostgreSQL queries for Windows PowerShell
-- استعلامات محسنة للويندوز باورشل

-- Test connection and get active users
DO $$
BEGIN
    RAISE NOTICE '=== TADAOL Monitor Fix Started ===';
    
    -- Check if our test users exist
    IF EXISTS (SELECT 1 FROM Users WHERE Email LIKE 'demo%@tadaol.com') THEN
        RAISE NOTICE '✅ Test users found in database';
    ELSE
        RAISE NOTICE '❌ Test users not found - need to recreate';
    END IF;
    
    -- Check Telegram configurations
    PERFORM COUNT(*) FROM Users WHERE TelegramChatId IS NOT NULL AND TelegramChatId != '';
    RAISE NOTICE '✅ Telegram configurations checked';
    
    -- Check recent trading activity (allow for empty results)
    PERFORM COUNT(*) FROM Trades WHERE CreatedAt >= NOW() - INTERVAL '1 hour';
    RAISE NOTICE '✅ Trading activity check completed';
    
    RAISE NOTICE '=== TADAOL Monitor Fix Completed ===';
END $$;

-- Create a simple view for monitoring
CREATE OR REPLACE VIEW monitor_stats AS
SELECT 
    'active_users' as metric,
    COUNT(*)::text as value
FROM Users 
WHERE IsActive = true AND CreatedAt >= CURRENT_DATE - INTERVAL '7 days'

UNION ALL

SELECT 
    'telegram_enabled' as metric,
    COUNT(*)::text as value
FROM Users 
WHERE TelegramChatId IS NOT NULL AND TelegramChatId != ''

UNION ALL

SELECT 
    'recent_trades' as metric,
    COUNT(*)::text as value
FROM Trades 
WHERE CreatedAt >= NOW() - INTERVAL '1 hour';

-- Grant access to monitoring
GRANT SELECT ON monitor_stats TO postgres;

-- Test the view
SELECT * FROM monitor_stats;
