# ⚡ Quick Start Guide

## 5-Minute Setup

### Step 1: Set Environment Variables
```bash
# Windows PowerShell
$env:DATABASE_CONNECTION = "Host=localhost;Database=tadaol_db;Username=postgres;Password=your_password"
$env:JWT_SECRET_KEY = "your-long-secret-key-at-least-32-characters-long"

# Linux/macOS
export DATABASE_CONNECTION="Host=localhost;Database=tadaol_db;Username=postgres;Password=your_password"
export JWT_SECRET_KEY="your-long-secret-key-at-least-32-characters-long"

# Or create .env file in project root
echo 'DATABASE_CONNECTION="Host=localhost;Database=tadaol_db;Username=postgres;Password=your_password"' > .env
echo 'JWT_SECRET_KEY="your-long-secret-key-at-least-32-characters-long"' >> .env
```

### Step 2: Ensure PostgreSQL is Running
```bash
# Check if running
pg_isready

# Or start it
# macOS: brew services start postgresql
# Linux: sudo systemctl start postgresql
# Windows: Services → PostgreSQL → Start
```

### Step 3: Create Database (First Time Only)
```bash
# Connect to PostgreSQL
psql -U postgres

# Inside psql:
CREATE DATABASE tadaol_db;
CREATE USER tadaol_user WITH PASSWORD 'secure_password';
GRANT ALL PRIVILEGES ON DATABASE tadaol_db TO tadaol_user;
\q
```

### Step 4: Run the Application
```bash
cd C:\TADAOL-Conversion  # or your project root

# Build (first time or after changes)
dotnet build

# Run (with automatic migrations)
dotnet run --project src/Tadaol.API
```

### Step 5: Verify It's Running
```bash
# In another terminal/window
curl http://localhost:7001/health

# Expected response:
# {
#   "status": "Healthy",
#   "database": "Connected",
#   "timestamp": "2024-01-15T10:30:00Z"
# }
```

### Step 6: Access the API
- **Swagger UI**: http://localhost:7001/swagger
- **API Base**: http://localhost:7001/api/v1
- **Health Check**: http://localhost:7001/health
- **SignalR Hub**: ws://localhost:7001/tradingHub

---

## Common Issues

### ❌ "Cannot connect to database"
**Solution:**
```bash
# 1. Check PostgreSQL is running
pg_isready

# 2. Check connection string
echo $DATABASE_CONNECTION  # Linux/macOS
echo %DATABASE_CONNECTION%  # Windows

# 3. Test manually
psql -h localhost -U postgres -d tadaol_db
```

### ❌ "Port 7001 already in use"
**Solution:**
```bash
# Windows: Find and kill process
netstat -ano | findstr :7001
taskkill /PID <PID> /F

# Linux/macOS: Find and kill process
lsof -i :7001
kill -9 <PID>
```

### ❌ "Migration failed"
**Solution:**
```bash
# Drop and recreate database
psql -U postgres -c "DROP DATABASE tadaol_db;"
psql -U postgres -c "CREATE DATABASE tadaol_db;"

# Then run application again
dotnet run --project src/Tadaol.API
```

---

## 🎯 Startup Success Indicators

You'll see:
```
============================================
🚀 TADAOL Platform Starting Up
Environment: Development
============================================
✓ Database connection string configured
✓ JWT configuration validated
✓ Database context configured with PostgreSQL
...
🔄 Starting database migration and initialization...
✓ Database connection successful
✓ All migrations applied successfully
============================================
✅ TADAOL Platform Initialized Successfully!
```

---

## 📚 Next Steps

1. Read **STARTUP_GUIDE.md** for detailed information
2. Read **BINANCE_INTEGRATION_GUIDE.md** for trading features
3. Access Swagger at http://localhost:7001/swagger
4. Test endpoints using the Swagger UI

---

## 🔐 First-Time Security

Change these in production:
1. JWT_SECRET_KEY - Use strong random value (32+ characters)
2. Database password - Use secure password
3. API credentials - Configure Binance, Telegram in .env

---

**Ready to go!** 🚀

Any issues? Check the full guide: **STARTUP_GUIDE.md**
