# Database Reference Guide

This document provides a complete reference for all databases used in the QuantMind project.

## Quick Start

### Initialize All Databases
```bash
# One-command initialization (PostgreSQL + Redis)
bash scripts/init-all-dbs.sh
```

### Check Database Status
```bash
# PostgreSQL
psql -U quantmind -d quantmind -c "SELECT COUNT(*) FROM users;"

# Redis
redis-cli ping
redis-cli -n 1 DBSIZE  # Check specific database
```

---

## PostgreSQL

### Connection Details
```
Host:     localhost
Port:     5432
Database: quantmind
User:     quantmind
Password: quantmind2026
URL:      postgresql://quantmind:quantmind2026@localhost:5432/quantmind
```

### Database Schema

#### 1. **users** - User Accounts
```sql
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    is_superuser BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
```
**Indexes:** `username`, `email`

**Default Test Accounts:**
- Username: `admin` / Password: `admin123` (superuser)
- Username: `demo` / Password: `admin123` (regular user)

---

#### 2. **strategies** - Trading Strategies
```sql
CREATE TABLE strategies (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    strategy_type VARCHAR(50),
    code TEXT,
    parameters JSONB,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
```
**Indexes:** `user_id`, `strategy_type`

---

#### 3. **backtest_tasks** - Backtest Tasks
```sql
CREATE TABLE backtest_tasks (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    strategy_id INTEGER REFERENCES strategies(id) ON DELETE SET NULL,
    task_id VARCHAR(100) UNIQUE NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    start_date DATE,
    end_date DATE,
    initial_capital DECIMAL(20, 2),
    parameters JSONB,
    result JSONB,
    error_message TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE
);
```
**Indexes:** `user_id`, `task_id`, `status`

**Status Values:** `pending`, `running`, `completed`, `failed`

---

#### 4. **positions** - Current Positions
```sql
CREATE TABLE positions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    symbol VARCHAR(20) NOT NULL,
    quantity DECIMAL(20, 8) NOT NULL,
    average_price DECIMAL(20, 4),
    current_price DECIMAL(20, 4),
    market_value DECIMAL(20, 2),
    profit_loss DECIMAL(20, 2),
    profit_loss_pct DECIMAL(10, 4),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
```
**Indexes:** `user_id`, `symbol`

**Symbol Format:** Prefix-based (e.g., `SH600036`, `SZ000001`)

---

#### 5. **orders** - Trading Orders
```sql
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    order_id VARCHAR(100) UNIQUE NOT NULL,
    symbol VARCHAR(20) NOT NULL,
    order_type VARCHAR(20) NOT NULL,
    side VARCHAR(10) NOT NULL,
    quantity DECIMAL(20, 8) NOT NULL,
    price DECIMAL(20, 4),
    status VARCHAR(50) DEFAULT 'pending',
    filled_quantity DECIMAL(20, 8) DEFAULT 0,
    filled_price DECIMAL(20, 4),
    commission DECIMAL(20, 4) DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    filled_at TIMESTAMP WITH TIME ZONE
);
```
**Indexes:** `user_id`, `order_id`, `symbol`, `status`

**Order Types:** `market`, `limit`, `stop`, `stop_limit`  
**Sides:** `buy`, `sell`  
**Status Values:** `pending`, `submitted`, `filled`, `cancelled`, `rejected`

---

#### 6. **stock_info** - Stock Basic Information
```sql
CREATE TABLE stock_info (
    symbol VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100),
    exchange VARCHAR(20),
    sector VARCHAR(50),
    industry VARCHAR(50),
    list_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
```
**Indexes:** `exchange`

**Sample Data:**
- `SH600036` - 招商银行 (银行/金融)
- `SZ000001` - 平安银行 (银行/金融)
- `SH600519` - 贵州茅台 (白酒/消费)
- `SZ000858` - 五粮液 (白酒/消费)

---

### Management Commands

```bash
# Connect to database
psql -U quantmind -d quantmind

# List all tables
psql -U quantmind -d quantmind -c "\dt"

# Count records in users table
psql -U quantmind -d quantmind -c "SELECT COUNT(*) FROM users;"

# View table structure
psql -U quantmind -d quantmind -c "\d users"

# Execute SQL file
psql -U quantmind -d quantmind -f scripts/init-local-db.sql

# Service management
brew services start postgresql@15   # Start
brew services stop postgresql@15    # Stop
brew services restart postgresql@15 # Restart
```

---

## Redis

### Connection Details
```
Host:     localhost
Port:     6379
Password: (none)
URL:      redis://localhost:6379
```

### Database Allocation

QuantMind uses multiple Redis databases for different purposes:

| DB | Purpose | Description |
|----|---------|-------------|
| **0** | General Cache | 通用缓存 - API responses, temporary data |
| **1** | Authentication | 用户认证 - Sessions, tokens, login state |
| **2** | Trade Data | 交易数据 - Order cache, position updates |
| **3** | Market Data | 市场数据 - Real-time quotes, ticker cache |
| **4** | Backtest Results | 回测结果 - Task progress, interim results |
| **5** | Other Cache | 其他缓存 - Misc application cache |

### Key Naming Conventions

```
# DB 1: Authentication
session:<session_id>     # User session data
token:<token_value>      # JWT token info
user:<user_id>:auth      # User auth state

# DB 2: Trade
order:<order_id>         # Order details
position:<user_id>       # User positions
portfolio:<user_id>      # Portfolio cache

# DB 3: Market Data
quote:<symbol>           # Latest quote
ticker:<symbol>          # Ticker data
kline:<symbol>:<period>  # K-line data

# DB 4: Backtest
backtest:<task_id>       # Backtest progress
result:<task_id>         # Interim results
```

### Management Commands

```bash
# Connect to Redis
redis-cli

# Connect to specific database
redis-cli -n 1  # Connect to DB 1 (Auth)

# Check server status
redis-cli ping

# Check database size
redis-cli DBSIZE           # Current DB
redis-cli -n 1 DBSIZE      # DB 1

# View all keys in current DB
redis-cli KEYS "*"

# Get specific key
redis-cli -n 1 GET "session:sample"

# Clear all data (DANGEROUS!)
redis-cli FLUSHALL         # All databases
redis-cli FLUSHDB          # Current database only

# Monitor commands in real-time
redis-cli MONITOR

# Get server info
redis-cli INFO

# View logs
tail -f /tmp/redis-quantmind.log

# Service management
redis-server ~/.redis/redis-quantmind.conf  # Start
redis-cli shutdown                          # Stop
```

### Configuration File

Location: `~/.redis/redis-quantmind.conf`

Key settings:
- **Port:** 6379
- **Databases:** 16 (0-15)
- **Max Memory:** 512MB
- **Eviction Policy:** allkeys-lru
- **Persistence:** AOF enabled
- **Data Directory:** `/tmp/redis-quantmind`

---

## Environment Variables

Create a `.env` file with these database settings:

```bash
# PostgreSQL
DB_DRIVER=asyncpg
DB_HOST=localhost
DB_PORT=5432
DB_NAME=quantmind
DB_USER=quantmind
DB_PASSWORD=quantmind2026
DATABASE_URL=postgresql+asyncpg://quantmind:quantmind2026@localhost:5432/quantmind

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=
```

---

## Troubleshooting

### PostgreSQL

**Problem:** Connection refused
```bash
# Check if PostgreSQL is running
brew services list | grep postgresql

# Start if not running
brew services start postgresql@15

# Check logs
tail -f ~/Library/Application\ Support/Postgres/var-15/postgresql.log
```

**Problem:** Database doesn't exist
```bash
# Create database
psql postgres -c "CREATE DATABASE quantmind OWNER quantmind;"

# Re-run initialization
bash scripts/init-all-dbs.sh
```

**Problem:** User authentication failed
```bash
# Reset user password
psql postgres -c "ALTER USER quantmind WITH PASSWORD 'quantmind2026';"
```

---

### Redis

**Problem:** Connection refused
```bash
# Check if Redis is running
ps aux | grep redis

# Start Redis
redis-server ~/.redis/redis-quantmind.conf

# Check logs
tail -f /tmp/redis-quantmind.log
```

**Problem:** Out of memory
```bash
# Check memory usage
redis-cli INFO memory

# Clear unused databases
redis-cli -n 5 FLUSHDB

# Or increase max memory in config file
# Edit: ~/.redis/redis-quantmind.conf
# Change: maxmemory 512mb → maxmemory 1024mb
```

---

## Backup & Restore

### PostgreSQL Backup
```bash
# Backup database
pg_dump -U quantmind quantmind > backup_$(date +%Y%m%d).sql

# Restore database
psql -U quantmind -d quantmind < backup_20260525.sql
```

### Redis Backup
```bash
# Manual save (creates dump.rdb)
redis-cli SAVE

# Background save
redis-cli BGSAVE

# Copy backup file
cp /tmp/redis-quantmind/dump.rdb ~/backups/redis_backup_$(date +%Y%m%d).rdb

# Restore (stop Redis, replace dump.rdb, restart)
redis-cli shutdown
cp ~/backups/redis_backup_20260525.rdb /tmp/redis-quantmind/dump.rdb
redis-server ~/.redis/redis-quantmind.conf
```

---

## Testing Database Setup

```bash
# Quick verification script
bash scripts/check-local-db.sh

# Or manual checks:

# PostgreSQL: Count users
psql -U quantmind -d quantmind -c "SELECT COUNT(*) FROM users;"

# Redis: Test write/read
redis-cli SET test_key "test_value"
redis-cli GET test_key
redis-cli DEL test_key
```

---

## See Also

- [CLAUDE.md](./CLAUDE.md) - Project overview and commands
- [DEV_SETUP.md](./DEV_SETUP.md) - Development environment setup
- [docker-compose.yml](./docker-compose.yml) - Docker database configuration
- [scripts/init-local-db.sql](./scripts/init-local-db.sql) - Database initialization SQL

---

**Last Updated:** 2026-05-25
