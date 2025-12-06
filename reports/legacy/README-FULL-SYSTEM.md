# TADAOL v5.0 - Full System Setup Guide

## 🚀 Complete System Runner

This guide shows you how to run the complete TADAOL v5.0 trading system with both frontend and backend services.

## 📋 Prerequisites

### Required Software
1. **.NET 9.0 SDK** - Backend framework
2. **Node.js 16+** - Frontend runtime
3. **PostgreSQL 15+** - Database
4. **Redis 7+** - Caching
5. **Git** - Version control

### Verification Commands
```bash
# Check .NET
dotnet --version

# Check Node.js
node --version

# Check PostgreSQL
psql --version

# Check Redis
redis-cli ping
```

## 🛠️ Setup Options

### Option 1: Enhanced Windows Scripts (Recommended)

#### Step 1: Setup Database (First time only)
```bash
# Setup PostgreSQL database
.\scripts\setup-database.bat
```

#### Step 2: Start System
```bash
# Start all services with new enhanced launcher
.\scripts\start-tadaol.bat
```

#### Step 3: Stop System
```bash
# Stop all services cleanly
.\scripts\stop-tadaol.bat
```

#### Legacy Script (Previous Version)
```bash
# Original system launcher (with redirection issues)
.\scripts\run-full-system.bat
```

### Option 2: Docker Compose
```bash
# Start all services with Docker
docker-compose -f docker-compose.full.yml up -d

# View logs
docker-compose -f docker-compose.full.yml logs -f

# Stop services
docker-compose -f docker-compose.full.yml down
```

### Option 3: Manual Setup
```bash
# Terminal 1: Start Backend
cd src/Tadaol.API
dotnet run --configuration Release

# Terminal 2: Start Frontend
cd TadaolFrontend
npm install
npm start
```

## 🌐 Access Points

Once running, access the system at:

- **Frontend UI**: http://localhost:3000
- **Backend API**: http://localhost:7001
- **Health Check**: http://localhost:7001/health
- **API Documentation**: http://localhost:7001/swagger
- **Trading Hub**: ws://localhost:7001/tradingHub

## 📊 System Components

### Backend Services
- **ASP.NET Core API** - RESTful services
- **SignalR Hub** - Real-time communication
- **JWT Authentication** - Secure access
- **Rate Limiting** - API protection
- **Entity Framework** - Database ORM

### Frontend Services
- **React 18+** - User interface
- **TypeScript** - Type safety
- **Redux Toolkit** - State management
- **WebSocket Client** - Real-time updates
- **Axios** - HTTP client

### Infrastructure
- **PostgreSQL** - Primary database
- **Redis** - Caching layer
- **Serilog** - Structured logging
- **Sentry** - Error tracking

## 🔧 Configuration

### Environment Variables
```bash
# Backend (.env)
ASPNETCORE_ENVIRONMENT=Development
ConnectionStrings__DefaultConnection=Host=localhost;Database=tadaol_db;Username=postgres;Password=12345
Redis__ConnectionString=localhost:6379

# Frontend (.env)
REACT_APP_API_URL=http://localhost:7001
REACT_APP_WS_URL=ws://localhost:7001/tradingHub
```

### Database Setup
```sql
-- Create database and user
CREATE DATABASE tadaol_db;
CREATE USER postgres WITH PASSWORD '12345';
GRANT ALL PRIVILEGES ON DATABASE tadaol_db TO postgres;
```

## 🧪 Testing

### Automated Testing
```bash
# Run simulation tests
.\scripts\simulation-test.ps1

# Validate KPIs
.\scripts\validate-kpis.ps1

# Run integration tests
dotnet test tests/Tadaol.API.IntegrationTests/
```

### Manual Testing
```bash
# Test API health
curl http://localhost:7001/health

# Test authentication
curl -X POST http://localhost:7001/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"amro@amro.com","password":"amro25035"}'

# Test WebSocket connection
wscat -c ws://localhost:7001/tradingHub
```

## 📁 Log Locations

### Windows Setup
- **Backend Logs**: `logs/backend.log`
- **Frontend Logs**: `logs/frontend.log`
- **Database Logs**: PostgreSQL logs
- **System Logs**: Windows Event Viewer

### Docker Setup
```bash
# View all logs
docker-compose -f docker-compose.full.yml logs

# View specific service
docker-compose -f docker-compose.full.yml logs backend-dev
docker-compose -f docker-compose.full.yml logs frontend-dev
```

## 🔍 Troubleshooting

### Common Issues

#### Backend Won't Start
```bash
# Check .NET installation
dotnet --version

# Check database connection
psql -h localhost -U postgres -d tadaol_db -c "SELECT 1;"

# Check Redis connection
redis-cli ping

# Check ports
netstat -an | findstr 7001
```

#### Frontend Won't Start
```bash
# Check Node.js installation
node --version

# Clear npm cache
npm cache clean --force

# Reinstall dependencies
rm -rf node_modules package-lock.json
npm install

# Check port availability
netstat -an | findstr 3000
```

#### Database Connection Issues
```bash
# PostgreSQL service status
pg_ctl status

# Restart PostgreSQL
pg_ctl restart

# Check connection string
echo $ConnectionStrings__DefaultConnection
```

#### WebSocket Connection Issues
```bash
# Test WebSocket endpoint
curl -i -N -H "Connection: Upgrade" \
     -H "Upgrade: websocket" \
     -H "Sec-WebSocket-Key: SGVsbG8gcGxpbmc=" \
     -H "Sec-WebSocket-Version: 13" \
     http://localhost:7001/tradingHub
```

## 📈 Performance Monitoring

### KPI Targets
- **API Response Time**: <100ms
- **Database Query Time**: <50ms
- **WebSocket Latency**: <50ms
- **Memory Usage**: <500MB per service
- **CPU Usage**: <70% average

### Monitoring Tools
```bash
# System resources
top
htop

# Application metrics
curl http://localhost:7001/health

# Database performance
psql -h localhost -U postgres -d tadaol_db -c "SELECT * FROM pg_stat_activity;"

# Redis metrics
redis-cli info stats
```

## 🔒 Security Considerations

### Development Environment
- Change default passwords
- Use HTTPS in production
- Implement proper CORS
- Enable rate limiting

### Production Checklist
- [ ] Update JWT secrets
- [ ] Configure HTTPS
- [ ] Set up database backups
- [ ] Enable monitoring alerts
- [ ] Review CORS policies
- [ ] Test authentication flow

## 🚀 Deployment

### Development
```bash
# Quick start
.\scripts\run-full-system.bat
```

### Staging
```bash
# Docker deployment
docker-compose -f docker-compose.full.yml up -d
```

### Production
```bash
# Kubernetes deployment
kubectl apply -f k8s/
```

## 📞 Support

### Documentation
- **Architecture**: `docs/architecture.md`
- **API Reference**: `docs/api-versioning.md`
- **Database**: `docs/database.md`
- **Deployment**: `docs/deployment.md`

### Issues and Help
1. Check logs for errors
2. Run diagnostic tests
3. Review troubleshooting section
4. Contact support team

## 🔄 Updates and Maintenance

### Regular Tasks
- Update dependencies
- Run security scans
- Backup database
- Review logs
- Update documentation

### Version Control
```bash
# Pull latest changes
git pull origin main

# Check for conflicts
git status

# Run tests after updates
.\scripts\simulation-test.ps1
```

---

## 🎯 Quick Start Summary

1. **Install prerequisites** (.NET, Node.js, PostgreSQL, Redis)
2. **Run setup script**: `.\scripts\run-full-system.bat`
3. **Access system**: http://localhost:3000
4. **Test functionality**: http://localhost:7001/swagger
5. **Monitor logs**: Check `logs/` directory

**System will be fully operational within 2-3 minutes on a modern development machine.**

---

*Last Updated: 21 November 2025*  
*Version: v5.0*  
*Status: Production Ready*
