# Database Quick Reference

Quick command reference for managing QuantMind databases.

---

## 🚀 Quick Start

```bash
# Initialize all databases (first time)
bash scripts/init-all-dbs.sh

# Check database status
bash scripts/check-local-db.sh

# Start development
uv run dev.py
```

---

## 📊 PostgreSQL

### Connection String
```
postgresql://quantmind:quantmind2026@localhost:5432/quantmind
```

### Common Commands
```bash
# Connect
psql -U quantmind -d quantmind

# Quick queries
psql -U quantmind -d quantmind -c "SELECT COUNT(*) FROM users;"
psql -U quantmind -d quantmind -c "\dt"  # List tables
psql -U quantmind -d quantmind -c "\d users"  # Table structure

# Service control
brew services start postgresql@15
brew services stop postgresql@15
brew services restart postgresql@15

# Backup/Restore
pg_dump -U quantmind quantmind > backup.sql
psql -U quantmind -d quantmind < backup.sql
```

### Default Test Users
| Username | Password | Role |
|----------|----------|------|
| admin | admin123 | Superuser |
| demo | admin123 | Regular User |

---

## 📦 Redis

### Connection String
```
redis://localhost:6379
```

### Database Allocation
```
DB 0: General Cache
DB 1: Authentication
DB 2: Trade Data
DB 3: Market Data
DB 4: Backtest Results
DB 5: Other Cache
```

### Common Commands
```bash
# Connect
redis-cli
redis-cli -n 1  # Connect to DB 1

# Basic operations
redis-cli ping
redis-cli KEYS "*"
redis-cli DBSIZE
redis-cli -n 1 DBSIZE  # Check DB 1

# Service control
redis-server ~/.redis/redis-quantmind.conf
redis-cli shutdown

# Clear data (CAUTION!)
redis-cli FLUSHALL  # Clear all databases
redis-cli FLUSHDB   # Clear current database
redis-cli -n 1 FLUSHDB  # Clear DB 1

# Monitor
redis-cli MONITOR
tail -f /tmp/redis-quantmind.log
```

---

## 🔍 Health Checks

### PostgreSQL
```bash
# Quick check
psql -U quantmind -d quantmind -c "SELECT 1"

# Table count
psql -U quantmind -d quantmind -t -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public';"

# User count
psql -U quantmind -d quantmind -t -c "SELECT COUNT(*) FROM users;"
```

### Redis
```bash
# Quick check
redis-cli ping

# Memory usage
redis-cli INFO memory | grep used_memory_human

# Database sizes
for db in {0..5}; do echo -n "DB $db: "; redis-cli -n $db DBSIZE; done
```

---

## 🛠️ Troubleshooting

### PostgreSQL Won't Start
```bash
# Check if already running
ps aux | grep postgres

# View logs
tail -f ~/Library/Application\ Support/Postgres/var-15/postgresql.log

# Restart
brew services restart postgresql@15
```

### Redis Won't Start
```bash
# Check if already running
ps aux | grep redis

# View logs
tail -f /tmp/redis-quantmind.log

# Kill and restart
pkill redis-server
redis-server ~/.redis/redis-quantmind.conf
```

### Connection Refused
```bash
# PostgreSQL
brew services start postgresql@15
sleep 3
psql -U quantmind -d quantmind -c "SELECT 1"

# Redis
redis-server ~/.redis/redis-quantmind.conf &
sleep 2
redis-cli ping
```

### Reset Everything
```bash
# CAUTION: This destroys all data!

# Stop services
brew services stop postgresql@15
redis-cli shutdown

# Remove data
rm -rf /tmp/redis-quantmind
dropdb -U quantmind quantmind 2>/dev/null || true

# Reinitialize
bash scripts/init-all-dbs.sh
```

---

## 📝 Environment Variables

Add to `.env` file:

```bash
# PostgreSQL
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

## 🔗 Useful Queries

### PostgreSQL

```sql
-- List all tables with sizes
SELECT
    schemaname AS schema,
    tablename AS table_name,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Count records in all tables
SELECT
    schemaname AS schema,
    tablename AS table_name,
    (xpath('/row/cnt/text()', xml_count))[1]::text::int AS row_count
FROM (
    SELECT table_name, table_schema,
        query_to_xml(format('SELECT COUNT(*) AS cnt FROM %I.%I', table_schema, table_name), false, true, '') AS xml_count
    FROM information_schema.tables
    WHERE table_schema = 'public'
) t;

-- Find recent activities
SELECT * FROM users ORDER BY created_at DESC LIMIT 10;
SELECT * FROM orders ORDER BY created_at DESC LIMIT 10;
SELECT * FROM backtest_tasks ORDER BY created_at DESC LIMIT 10;
```

### Redis

```bash
# Find keys by pattern
redis-cli KEYS "session:*"
redis-cli KEYS "token:*"

# Get key type and value
redis-cli TYPE session:sample
redis-cli GET session:sample
redis-cli TTL session:sample

# Database stats
redis-cli INFO stats
redis-cli INFO keyspace
```

---

## 📚 See Also

- **[DATABASE_REFERENCE.md](./DATABASE_REFERENCE.md)** - Detailed schema and documentation
- **[DB_INIT_SUMMARY.md](./DB_INIT_SUMMARY.md)** - Initialization summary
- **[DEV_SETUP.md](./DEV_SETUP.md)** - Development environment setup
