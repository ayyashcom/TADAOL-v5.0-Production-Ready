-- الحصول على بيانات Tenant لاستخدامها في إنشاء المستخدم المدير
SELECT Id, Identifier, Name, IsActive FROM "Tenants" WHERE "Identifier" = 'DEFAULT';

-- الحصول على بيانات TradingLevel
SELECT Id, LevelNumber, Name FROM "TradingLevels" WHERE "LevelNumber" = 1;

-- التحقق من وجود المستخدمين الحاليين
SELECT COUNT(*) as user_count FROM "Users";
