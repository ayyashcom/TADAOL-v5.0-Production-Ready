-- Check tables and create monitoring view
-- التحقق من الجداول وإنشاء view للمراقبة
-- Created: 2025-12-06 20:44:00 UTC

-- List all tables
SELECT table_name FROM information_schema.tables WHERE table_schema = 'public' ORDER BY table_name;

-- Check if Users table exists with our test data
SELECT COUNT(*) as user_count FROM "Users" WHERE Email LIKE 'demo%@tadaol.com';

-- Create monitoring view with correct table names
CREATE OR REPLACE VIEW monitor_stats AS
SELECT 
    'active_users' as metric,
    COUNT(*)::text as value
FROM "Users" 
WHERE "IsActive" = true AND "CreatedAt" >= CURRENT_DATE - INTERVAL '7 days'

UNION ALL

SELECT 
    'telegram_enabled' as metric,
    COUNT(*)::text as value
FROM "Users" 
WHERE "TelegramChatId" IS NOT NULL AND "TelegramChatId" != ''

UNION ALL

SELECT 
    'recent_trades' as metric,
    COUNT(*)::text as value
FROM "Trades" 
WHERE "CreatedAt" >= NOW() - INTERVAL '1 hour';

-- Test the view
SELECT * FROM monitor_stats;
