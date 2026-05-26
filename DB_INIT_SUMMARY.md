# Database Initialization Summary

## ✅ Successfully Initialized

Both PostgreSQL and Redis databases have been successfully set up and initialized for the QuantMind project.

---

## 📊 PostgreSQL

**Status:** ✅ Running and Initialized

**Connection Details:**
```
Host:     localhost
Port:     5432
Database: quantmind
User:     quantmind
Password: quantmind2026
```

**Tables Created:** 13 tables
- `users` - User accounts (2 test users)
- `strategies` - Trading strategies
- `backtest_tasks` - Backtest task tracking
- `positions` - Current positions
- `orders` - Trading orders
- `stock_info` - Stock basic information (4 sample stocks)
- `qlib_backtest_runs` - Qlib backtest execution records
- `qlib_optimization_runs` - Strategy optimization records
- `qm_user_models` - User-trained ML models
- `qm_model_inference_runs` - Model inference execution logs
- `qm_model_inference_settings` - Model inference configurations
- `qm_strategy_model_bindings` - Strategy-model relationships
- `trade_manual_execution_tasks` - Manual trade execution tasks

**Test Accounts:**
- **Admin:** username=`admin`, password=`admin123` (superuser)
- **Demo:** username=`demo`, password=`admin123` (regular user)

**Sample Stock Data:**
- `SH600036` - 招商银行 (China Merchants Bank)
- `SZ000001` - 平安银行 (Ping An Bank)
- `SH600519` - 贵州茅台 (Kweichow Moutai)
- `SZ000858` - 五粮液 (Wuliangye)

---

## 📦 Redis

**Status:** ✅ Running and Initialized

**Connection Details:**
```
Host:     localhost
Port:     6379
Password: (none)
```

**Database Allocation:**
| DB | Purpose | Current Keys |
|----|---------|--------------|
| 0 | General Cache (通用缓存) | 0 |
| 1 | Authentication (用户认证) | 2 (sample) |
| 2 | Trade Data (交易数据) | 0 |
| 3 | Market Data (市场数据) | 0 |
| 4 | Backtest Results (回测结果) | 0 |
| 5 | Other Cache (其他缓存) | 0 |

**Sample Data:**
- DB 1 contains sample authentication keys for testing

---

## 🔧 Management Commands

### Check Database Status
```bash
# Quick status check
bash scripts/check-local-db.sh
```

### PostgreSQL Commands
```bash
# Connect to database
psql -U quantmind -d quantmind

# List tables
psql -U quantmind -d quantmind -c "\dt"

# Query users
psql -U quantmind -d quantmind -c "SELECT * FROM users;"

# Service control
brew services start postgresql@15   # Start
brew services stop postgresql@15    # Stop
brew services restart postgresql@15 # Restart
```

### Redis Commands
```bash
# Connect to Redis
redis-cli

# Connect to specific database
redis-cli -n 1  # DB 1 (Auth)

# Check status
redis-cli ping

# View keys
redis-cli KEYS "*"

# Service control
redis-server ~/.redis/redis-quantmind.conf  # Start
redis-cli shutdown                          # Stop
```

---

## 🚀 Next Steps

### Option 1: Start Development with Hot-Reload (Recommended)
```bash
# Start all backend services with auto-reload
uv run dev.py

# Or start individual services
uv run dev.py api      # API service only
uv run dev.py engine   # Engine service only
```

**Ports:**
- API Gateway: http://localhost:8000
- Engine: http://localhost:8001
- Trade: http://localhost:8002
- Stream: http://localhost:8003

### Option 2: Use Docker Compose
```bash
# Start all services in containers
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

---

## 📚 Reference Documentation

For more detailed information:

1. **[DATABASE_REFERENCE.md](./DATABASE_REFERENCE.md)** - Complete database schema and usage guide
2. **[DEV_SETUP.md](./DEV_SETUP.md)** - Full development environment setup
3. **[CLAUDE.md](./CLAUDE.md)** - Project overview and architecture

---

## 🔍 Verification

Run the check script to verify all databases are healthy:

```bash
bash scripts/check-local-db.sh
```

Expected output:
```
✅ All databases are healthy!

🚀 Ready to start development:
   uv run dev.py              # Start all services
   docker-compose up -d       # Or use Docker
```

---

## 🛠️ Troubleshooting

If you encounter any issues:

1. **PostgreSQL not running:**
   ```bash
   brew services start postgresql@15
   ```

2. **Redis not running:**
   ```bash
   redis-server ~/.redis/redis-quantmind.conf
   ```

3. **Database connection errors:**
   ```bash
   # Re-run full initialization
   bash scripts/init-all-dbs.sh
   ```

4. **Need to reset everything:**
   ```bash
   # Stop services
   brew services stop postgresql@15
   redis-cli shutdown
   
   # Remove data (CAUTION: destroys all data!)
   rm -rf /tmp/redis-quantmind
   dropdb -U quantmind quantmind
   
   # Re-initialize
   bash scripts/init-all-dbs.sh
   ```

---

## 📝 Notes

- All databases are configured for **local development** only
- Default passwords are insecure and should be changed in production
- Redis is configured with 512MB max memory and LRU eviction policy
- PostgreSQL uses UTF-8 encoding with Asia/Shanghai timezone
- Auto-update triggers are set on all tables with `updated_at` columns

---

**Initialization Date:** 2026-05-25  
**Script Used:** `scripts/init-all-dbs.sh`  
**Status:** ✅ Completed Successfully
