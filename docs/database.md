# TADAOL Database Schema Guide

## 🗄️ Database Overview

TADAOL supports both PostgreSQL and SQL Server databases with configurable providers.

## 📋 Table Structures

### Users Table

```sql
CREATE TABLE Users (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    Email VARCHAR(255) UNIQUE NOT NULL,
    PasswordHash VARCHAR(255) NOT NULL,
    FirstName VARCHAR(100),
    LastName VARCHAR(100),
    AiConsent BOOLEAN DEFAULT false,
    IsActive BOOLEAN DEFAULT true,
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UpdatedAt TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_users_email ON Users(Email);
CREATE INDEX idx_users_active ON Users(IsActive);
CREATE INDEX idx_users_created_at ON Users(CreatedAt);
```

### Accounts Table

```sql
CREATE TABLE Accounts (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    UserId UUID NOT NULL REFERENCES Users(Id) ON DELETE CASCADE,
    Balance DECIMAL(18,8) NOT NULL DEFAULT 0.00000000,
    Currency VARCHAR(10) DEFAULT 'USD',
    IsActive BOOLEAN DEFAULT true,
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UpdatedAt TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_accounts_user_id ON Accounts(UserId);
CREATE INDEX idx_accounts_currency ON Accounts(Currency);
CREATE INDEX idx_accounts_active ON Accounts(IsActive);
CREATE INDEX idx_accounts_balance ON Accounts(Balance);

-- Constraints
ALTER TABLE Accounts ADD CONSTRAINT chk_accounts_balance CHECK (Balance >= 0);
ALTER TABLE Accounts ADD CONSTRAINT chk_accounts_currency CHECK (Currency IN ('USD', 'EUR', 'GBP'));
```

### Orders Table

```sql
CREATE TABLE Orders (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    AccountId UUID NOT NULL REFERENCES Accounts(Id) ON DELETE CASCADE,
    Symbol VARCHAR(20) NOT NULL,
    OrderType VARCHAR(10) NOT NULL CHECK (OrderType IN ('BUY', 'SELL')),
    Quantity DECIMAL(18,8) NOT NULL,
    Price DECIMAL(18,8),
    Status VARCHAR(20) DEFAULT 'Pending' CHECK (Status IN ('Pending', 'Filled', 'Cancelled', 'Rejected')),
    StopLoss DECIMAL(18,8),
    TakeProfit DECIMAL(18,8),
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UpdatedAt TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    FilledAt TIMESTAMP WITH TIME ZONE
);

-- Indexes
CREATE INDEX idx_orders_account_id ON Orders(AccountId);
CREATE INDEX idx_orders_symbol ON Orders(Symbol);
CREATE INDEX idx_orders_status ON Orders(Status);
CREATE INDEX idx_orders_type ON Orders(OrderType);
CREATE INDEX idx_orders_created_at ON Orders(CreatedAt);
CREATE INDEX idx_orders_filled_at ON Orders(FilledAt);
CREATE INDEX idx_orders_composite ON Orders(AccountId, Symbol, Status);

-- Constraints
ALTER TABLE Orders ADD CONSTRAINT chk_orders_quantity CHECK (Quantity > 0);
ALTER TABLE Orders ADD CONSTRAINT chk_orders_price CHECK (Price > 0 OR Price IS NULL);
ALTER TABLE Orders ADD CONSTRAINT chk_orders_stop_loss CHECK (StopLoss > 0 OR StopLoss IS NULL);
ALTER TABLE Orders ADD CONSTRAINT chk_orders_take_profit CHECK (TakeProfit > 0 OR TakeProfit IS NULL);
```

### Trades Table

```sql
CREATE TABLE Trades (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    OrderId UUID NOT NULL REFERENCES Orders(Id) ON DELETE CASCADE,
    AccountId UUID NOT NULL REFERENCES Accounts(Id) ON DELETE CASCADE,
    Symbol VARCHAR(20) NOT NULL,
    Quantity DECIMAL(18,8) NOT NULL,
    Price DECIMAL(18,8) NOT NULL,
    ProfitLoss DECIMAL(18,8) DEFAULT 0.00000000,
    Commission DECIMAL(18,8) DEFAULT 0.00000000,
    ExecutedAt TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_trades_order_id ON Trades(OrderId);
CREATE INDEX idx_trades_account_id ON Trades(AccountId);
CREATE INDEX idx_trades_symbol ON Trades(Symbol);
CREATE INDEX idx_trades_executed_at ON Trades(ExecutedAt);
CREATE INDEX idx_trades_composite ON Trades(AccountId, Symbol, ExecutedAt);

-- Constraints
ALTER TABLE Trades ADD CONSTRAINT chk_trades_quantity CHECK (Quantity > 0);
ALTER TABLE Trades ADD CONSTRAINT chk_trades_price CHECK (Price > 0);
```

### Positions Table

```sql
CREATE TABLE Positions (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    AccountId UUID NOT NULL REFERENCES Accounts(Id) ON DELETE CASCADE,
    Symbol VARCHAR(20) NOT NULL,
    Quantity DECIMAL(18,8) NOT NULL,
    AveragePrice DECIMAL(18,8) NOT NULL,
    CurrentPrice DECIMAL(18,8),
    UnrealizedPnL DECIMAL(18,8) DEFAULT 0.00000000,
    PositionType VARCHAR(20) NOT NULL CHECK (PositionType IN ('LONG', 'SHORT')),
    IsOpen BOOLEAN DEFAULT true,
    OpenedAt TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    ClosedAt TIMESTAMP WITH TIME ZONE
);

-- Indexes
CREATE INDEX idx_positions_account_id ON Positions(AccountId);
CREATE INDEX idx_positions_symbol ON Positions(Symbol);
CREATE INDEX idx_positions_type ON Positions(PositionType);
CREATE INDEX idx_positions_is_open ON Positions(IsOpen);
CREATE INDEX idx_positions_opened_at ON Positions(OpenedAt);
CREATE INDEX idx_positions_composite ON Positions(AccountId, Symbol, IsOpen);

-- Constraints
ALTER TABLE Positions ADD CONSTRAINT chk_positions_quantity CHECK (Quantity > 0);
ALTER TABLE Positions ADD CONSTRAINT chk_positions_average_price CHECK (AveragePrice > 0);
ALTER TABLE Positions ADD CONSTRAINT chk_positions_current_price CHECK (CurrentPrice > 0 OR CurrentPrice IS NULL);
```

### AiActions Table

```sql
CREATE TABLE AiActions (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    UserId UUID NOT NULL REFERENCES Users(Id) ON DELETE CASCADE,
    Action VARCHAR(20) NOT NULL CHECK (Action IN ('BUY', 'SELL', 'HOLD')),
    Symbol VARCHAR(20) NOT NULL,
    Confidence INTEGER CHECK (Confidence >= 0 AND Confidence <= 100),
    Reasoning TEXT,
    ModelVersion VARCHAR(50),
    IsApproved BOOLEAN,
    ApprovedAt TIMESTAMP WITH TIME ZONE,
    ExpiresAt TIMESTAMP WITH TIME ZONE,
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_ai_actions_user_id ON AiActions(UserId);
CREATE INDEX idx_ai_actions_symbol ON AiActions(Symbol);
CREATE INDEX idx_ai_actions_action ON AiActions(Action);
CREATE INDEX idx_ai_actions_confidence ON AiActions(Confidence);
CREATE INDEX idx_ai_actions_created_at ON AiActions(CreatedAt);
CREATE INDEX idx_ai_actions_expires_at ON AiActions(ExpiresAt);
CREATE INDEX idx_ai_actions_composite ON AiActions(UserId, Symbol, CreatedAt);

-- Constraints
ALTER TABLE AiActions ADD CONSTRAINT chk_ai_actions_confidence_range CHECK (Confidence IS NULL OR (Confidence >= 0 AND Confidence <= 100));
```

### MarketData Table

```sql
CREATE TABLE MarketData (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    Symbol VARCHAR(20) NOT NULL,
    OpenPrice DECIMAL(18,8) NOT NULL,
    HighPrice DECIMAL(18,8) NOT NULL,
    LowPrice DECIMAL(18,8) NOT NULL,
    ClosePrice DECIMAL(18,8) NOT NULL,
    Volume DECIMAL(18,8) NOT NULL,
    Timeframe VARCHAR(10) NOT NULL CHECK (Timeframe IN ('1m', '5m', '15m', '1h', '4h', '1d')),
    Timestamp TIMESTAMP WITH TIME ZONE NOT NULL
);

-- Indexes
CREATE INDEX idx_market_data_symbol ON MarketData(Symbol);
CREATE INDEX idx_market_data_timeframe ON MarketData(Timeframe);
CREATE INDEX idx_market_data_timestamp ON MarketData(Timestamp);
CREATE INDEX idx_market_data_composite ON MarketData(Symbol, Timeframe, Timestamp);

-- Constraints
ALTER TABLE MarketData ADD CONSTRAINT chk_market_data_prices CHECK (
    HighPrice >= LowPrice AND 
    HighPrice >= OpenPrice AND 
    HighPrice >= ClosePrice AND
    LowPrice <= OpenPrice AND 
    LowPrice <= ClosePrice
);
ALTER TABLE MarketData ADD CONSTRAINT chk_market_data_volume CHECK (Volume >= 0);
```

### TradeAudit Table

```sql
CREATE TABLE TradeAudit (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    OrderId UUID REFERENCES Orders(Id) ON DELETE SET NULL,
    UserId UUID REFERENCES Users(Id) ON DELETE SET NULL,
    Action VARCHAR(50) NOT NULL,
    Description TEXT,
    Metadata JSONB,
    IpAddress INET,
    UserAgent TEXT,
    Timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    TamperProofHash VARCHAR(64) GENERATED ALWAYS AS (
        sha256(
            COALESCE(OrderId::TEXT, '') || '|' ||
            COALESCE(UserId::TEXT, '') || '|' ||
            Action || '|' ||
            COALESCE(Description, '') || '|' ||
            COALESCE(Metadata::TEXT, '') || '|' ||
            Timestamp::TEXT
        ) STORED
);

-- Indexes
CREATE INDEX idx_trade_audit_order_id ON TradeAudit(OrderId);
CREATE INDEX idx_trade_audit_user_id ON TradeAudit(UserId);
CREATE INDEX idx_trade_audit_action ON TradeAudit(Action);
CREATE INDEX idx_trade_audit_timestamp ON TradeAudit(Timestamp);
CREATE INDEX idx_trade_audit_hash ON TradeAudit(TamperProofHash);
CREATE INDEX idx_trade_audit_metadata ON TradeAudit USING GIN(Metadata);
```

## 🔧 Database Configuration

### PostgreSQL Configuration

```sql
-- PostgreSQL extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- Performance settings
ALTER SYSTEM SET shared_preload_libraries = 'pg_stat_statements';
ALTER SYSTEM SET max_connections = 200;
ALTER SYSTEM SET shared_buffers = '256MB';
ALTER SYSTEM SET effective_cache_size = '1GB';
ALTER SYSTEM SET work_mem = '4MB';
ALTER SYSTEM SET maintenance_work_mem = '64MB';
ALTER SYSTEM SET checkpoint_completion_target = 0.9;
ALTER SYSTEM SET wal_buffers = '16MB';
ALTER SYSTEM SET default_statistics_target = 100;
ALTER SYSTEM SET random_page_cost = 1.1;
ALTER SYSTEM SET effective_io_concurrency = 200;

-- Reload configuration
SELECT pg_reload_conf();
```

### SQL Server Configuration

```sql
-- Create database
CREATE DATABASE TadaolProduction
COLLATE SQL_Latin1_General_CP1_CI_AS;

-- Set compatibility level
ALTER DATABASE TadaolProduction SET COMPATIBILITY_LEVEL = 150;

-- Configure memory
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
EXEC sp_configure 'max server memory', 1024; -- MB
RECONFIGURE;

-- Configure connections
EXEC sp_configure 'user connections', 200;
RECONFIGURE;

-- Create schema and tables
USE TadaolProduction;
GO
```

## 📊 Views for Reporting

### Daily Performance View

```sql
CREATE OR REPLACE VIEW DailyPerformance AS
SELECT 
    DATE_TRUNC('day', t.ExecutedAt) AS TradeDate,
    COUNT(*) AS TradeCount,
    SUM(t.Quantity) AS TotalVolume,
    SUM(t.ProfitLoss) AS TotalProfitLoss,
    SUM(t.Commission) AS TotalCommission,
    AVG(t.ProfitLoss) AS AvgProfitLoss,
    MAX(t.ProfitLoss) AS MaxProfit,
    MIN(t.ProfitLoss) AS MaxLoss
FROM Trades t
WHERE t.ExecutedAt >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY DATE_TRUNC('day', t.ExecutedAt)
ORDER BY TradeDate DESC;
```

### User Summary View

```sql
CREATE OR REPLACE VIEW UserSummary AS
SELECT 
    u.Id AS UserId,
    u.Email,
    u.FirstName,
    u.LastName,
    a.Balance,
    COUNT(DISTINCT o.Id) AS TotalOrders,
    COUNT(DISTINCT t.Id) AS TotalTrades,
    COALESCE(SUM(t.ProfitLoss), 0) AS TotalProfitLoss,
    COALESCE(AVG(t.ProfitLoss), 0) AS AvgProfitLoss,
    MAX(o.CreatedAt) AS LastOrderDate
FROM Users u
LEFT JOIN Accounts a ON u.Id = a.UserId
LEFT JOIN Orders o ON a.Id = o.AccountId
LEFT JOIN Trades t ON o.Id = t.OrderId
WHERE u.IsActive = true
GROUP BY u.Id, u.Email, u.FirstName, u.LastName, a.Balance;
```

### AI Performance View

```sql
CREATE OR REPLACE VIEW AIPerformance AS
SELECT 
    aa.Symbol,
    COUNT(*) AS TotalSignals,
    COUNT(*) FILTER (WHERE aa.IsApproved = true) AS ApprovedSignals,
    COUNT(*) FILTER (WHERE aa.IsApproved = true AND EXISTS(
        SELECT 1 FROM Orders o JOIN Trades t ON o.Id = t.OrderId
        WHERE o.Symbol = aa.Symbol AND o.CreatedAt > aa.CreatedAt - INTERVAL '1 hour'
        AND t.ProfitLoss > 0
    )) AS ProfitableSignals,
    AVG(aa.Confidence) AS AvgConfidence,
    MAX(aa.CreatedAt) AS LastSignalDate
FROM AiActions aa
WHERE aa.CreatedAt >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY aa.Symbol
ORDER BY TotalSignals DESC;
```

## 🔄 Stored Procedures

### Create Order with Risk Check

```sql
CREATE OR REPLACE PROCEDURE sp_CreateOrderWithRiskCheck(
    p_account_id UUID,
    p_symbol VARCHAR(20),
    p_order_type VARCHAR(10),
    p_quantity DECIMAL(18,8),
    p_price DECIMAL(18,8),
    p_stop_loss DECIMAL(18,8),
    p_take_profit DECIMAL(18,8)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_account_balance DECIMAL(18,8);
    v_position_size DECIMAL(18,8);
    v_risk_percentage DECIMAL(5,2);
    v_max_risk_percentage DECIMAL(5,2) := 20.0; -- 20% max risk
BEGIN
    -- Get account balance
    SELECT Balance INTO v_account_balance
    FROM Accounts WHERE Id = p_account_id AND IsActive = true;
    
    IF v_account_balance IS NULL THEN
        RAISE EXCEPTION 'Account not found or inactive';
    END IF;
    
    -- Calculate position size
    v_position_size := (p_quantity * p_price);
    
    -- Calculate risk percentage
    v_risk_percentage := (v_position_size / v_account_balance) * 100;
    
    -- Check risk limits
    IF v_risk_percentage > v_max_risk_percentage THEN
        RAISE EXCEPTION 'Position size exceeds maximum risk limit of %%', v_max_risk_percentage;
    END IF;
    
    -- Create the order
    INSERT INTO Orders (
        AccountId, Symbol, OrderType, Quantity, Price, 
        StopLoss, TakeProfit, Status, CreatedAt
    ) VALUES (
        p_account_id, p_symbol, p_order_type, p_quantity, p_price,
        p_stop_loss, p_take_profit, 'Pending', NOW()
    );
    
    COMMIT;
END;
$$;
```

### Update Position

```sql
CREATE OR REPLACE PROCEDURE sp_UpdatePosition(
    p_account_id UUID,
    p_symbol VARCHAR(20),
    p_new_quantity DECIMAL(18,8),
    p_new_price DECIMAL(18,8)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_existing_position UUID;
    v_current_quantity DECIMAL(18,8);
    v_new_total_quantity DECIMAL(18,8);
    v_new_average_price DECIMAL(18,8);
BEGIN
    -- Check for existing position
    SELECT Id, Quantity INTO v_existing_position, v_current_quantity
    FROM Positions 
    WHERE AccountId = p_account_id AND Symbol = p_symbol AND IsOpen = true
    FOR UPDATE;
    
    IF v_existing_position IS NULL THEN
        -- Create new position
        INSERT INTO Positions (
            AccountId, Symbol, Quantity, AveragePrice, 
            CurrentPrice, IsOpen, OpenedAt
        ) VALUES (
            p_account_id, p_symbol, p_new_quantity, p_new_price,
            p_new_price, true, NOW()
        );
    ELSE
        -- Update existing position
        v_new_total_quantity := v_current_quantity + p_new_quantity;
        v_new_average_price := (
            (v_current_quantity * AveragePrice + p_new_quantity * p_new_price) / v_new_total_quantity
        );
        
        UPDATE Positions SET
            Quantity = v_new_total_quantity,
            AveragePrice = v_new_average_price,
            CurrentPrice = p_new_price,
            UpdatedAt = NOW()
        WHERE Id = v_existing_position;
    END IF;
    
    COMMIT;
END;
$$;
```

## 🔍 Index Optimization

### Composite Indexes

```sql
-- Frequently queried combinations
CREATE INDEX idx_orders_account_symbol_status ON Orders(AccountId, Symbol, Status);
CREATE INDEX idx_trades_account_symbol_date ON Trades(AccountId, Symbol, ExecutedAt);
CREATE INDEX idx_positions_account_symbol_open ON Positions(AccountId, Symbol, IsOpen);
CREATE INDEX idx_ai_actions_user_symbol_confidence ON AiActions(UserId, Symbol, Confidence);

-- Partial indexes for better performance
CREATE INDEX idx_orders_pending ON Orders(AccountId, CreatedAt) WHERE Status = 'Pending';
CREATE INDEX idx_positions_open ON Positions(AccountId, OpenedAt) WHERE IsOpen = true;
CREATE INDEX idx_ai_actions_active ON AiActions(UserId, CreatedAt) WHERE ExpiresAt > NOW();
```

### Full-Text Search Indexes

```sql
-- For search functionality
CREATE INDEX idx_users_name_search ON Users USING GIN(to_tsvector('english', FirstName || ' ' || LastName));
CREATE INDEX idx_orders_symbol_search ON Orders USING GIN(to_tsvector('simple', Symbol));
```

## 📈 Performance Monitoring

### Query Performance

```sql
-- Enable query statistics
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- Analyze slow queries
SELECT 
    query,
    calls,
    total_exec_time,
    mean_exec_time,
    rows,
    100.0 * shared_blks_hit / nullif(shared_blks_hit + shared_blks_read, 0) AS hit_percent
FROM pg_stat_statements 
ORDER BY mean_exec_time DESC 
LIMIT 10;

-- Index usage
SELECT 
    schemaname,
    tablename,
    indexname,
    idx_scan,
    idx_tup_read,
    idx_tup_fetch
FROM pg_stat_user_indexes
ORDER BY idx_scan DESC;
```

### Database Size Monitoring

```sql
-- Table sizes
SELECT 
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size,
    pg_total_relation_size(schemaname||'.'||tablename) AS size_bytes
FROM pg_tables 
WHERE schemaname = 'public'
ORDER BY size_bytes DESC;

-- Index sizes
SELECT 
    schemaname,
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
ORDER BY pg_relation_size(indexrelid) DESC;
```

## 🔧 Maintenance Procedures

### Daily Maintenance

```sql
-- Update statistics
ANALYZE;

-- Reindex fragmented indexes
REINDEX INDEX CONCURRENTLY idx_orders_created_at;
REINDEX INDEX CONCURRENTLY idx_trades_executed_at;

-- Vacuum old data
VACUUM (ANALYZE, VERBOSE) MarketData;
```

### Weekly Maintenance

```sql
-- Clean up old audit logs (keep 1 year)
DELETE FROM TradeAudit 
WHERE Timestamp < NOW() - INTERVAL '1 year';

-- Clean up old market data (keep 3 months)
DELETE FROM MarketData 
WHERE Timestamp < NOW() - INTERVAL '3 months'
AND Symbol NOT IN ('XAUUSD', 'EURUSD', 'BTCUSDT');

-- Optimize table sizes
VACUUM FULL Users;
VACUUM FULL Orders;
VACUUM FULL Trades;
```

### Backup Procedures

```bash
#!/bin/bash
# backup-database.sh

# Variables
DB_NAME="tadaol_production"
DB_USER="tadaol_user"
BACKUP_DIR="/backups/tadaol"
DATE=$(date +%Y%m%d_%H%M%S)

# Create backup directory
mkdir -p $BACKUP_DIR

# Full backup
pg_dump -h localhost -U $DB_USER -d $DB_NAME \
    --format=custom \
    --compress=9 \
    --verbose \
    --file=$BACKUP_DIR/tadaol_full_$DATE.backup

# Schema-only backup
pg_dump -h localhost -U $DB_USER -d $DB_NAME \
    --schema-only \
    --file=$BACKUP_DIR/tadaol_schema_$DATE.sql

# Compress old backups
find $BACKUP_DIR -name "*.backup" -mtime +7 -exec gzip {} \;

# Remove backups older than 30 days
find $BACKUP_DIR -name "*.gz" -mtime +30 -delete

echo "Backup completed: $BACKUP_DIR/tadaol_full_$DATE.backup"
```

---

*Last Updated: November 10, 2025*
*Version: 1.0.0*
