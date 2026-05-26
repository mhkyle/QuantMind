#!/bin/bash
# 一键初始化所有数据库 (PostgreSQL + Redis)
# Initialize all databases for QuantMind project

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "🚀 QuantMind Database Initialization"
echo "===================================="
echo ""
echo "Project Root: $PROJECT_ROOT"
echo ""

# ============================================================================
# Step 1: Setup PostgreSQL
# ============================================================================
echo "📊 Step 1: Setting up PostgreSQL..."
echo "------------------------------------"
if [ -f "$SCRIPT_DIR/setup-local-postgres.sh" ]; then
  bash "$SCRIPT_DIR/setup-local-postgres.sh"
else
  echo "❌ Error: setup-local-postgres.sh not found!"
  exit 1
fi
echo ""

# ============================================================================
# Step 2: Initialize PostgreSQL Tables
# ============================================================================
echo "📋 Step 2: Initializing PostgreSQL tables..."
echo "------------------------------------"
if [ -f "$SCRIPT_DIR/init-local-db.sql" ]; then
  echo "Running database initialization script..."

  # Run the SQL initialization script
  psql -U quantmind -d quantmind -f "$SCRIPT_DIR/init-local-db.sql"

  if [ $? -eq 0 ]; then
    echo "✅ PostgreSQL tables initialized successfully!"
  else
    echo "❌ Error: Database initialization failed!"
    exit 1
  fi
else
  echo "⚠️  Warning: init-local-db.sql not found, skipping table creation..."
fi
echo ""

# ============================================================================
# Step 3: Setup Redis
# ============================================================================
echo "📦 Step 3: Setting up Redis..."
echo "------------------------------------"
if [ -f "$SCRIPT_DIR/setup-local-redis.sh" ]; then
  bash "$SCRIPT_DIR/setup-local-redis.sh"
else
  echo "❌ Error: setup-local-redis.sh not found!"
  exit 1
fi
echo ""

# ============================================================================
# Step 4: Initialize Redis Databases
# ============================================================================
echo "🔧 Step 4: Initializing Redis databases..."
echo "------------------------------------"

# Check if Redis is running
if ! redis-cli ping > /dev/null 2>&1; then
  echo "❌ Error: Redis is not running!"
  echo "   Please start Redis first: redis-server ~/.redis/redis-quantmind.conf"
  exit 1
fi

echo "Flushing existing Redis data (clean start)..."
redis-cli FLUSHALL

echo "Setting up Redis database allocation..."
echo ""
echo "Redis Database Allocation:"
echo "  DB 0: General cache (通用缓存)"
echo "  DB 1: Authentication (用户认证)"
echo "  DB 2: Trade data (交易数据)"
echo "  DB 3: Market data (市场数据)"
echo "  DB 4: Backtest results (回测结果)"
echo "  DB 5: Other cache (其他缓存)"
echo ""

# Initialize sample data in different databases
echo "Initializing sample Redis data..."

# DB 1: Auth - Store sample session info
redis-cli -n 1 SET "session:sample" '{"user_id": 1, "username": "admin"}' EX 3600
redis-cli -n 1 SET "token:sample" "sample_token_value" EX 3600

echo "✅ Redis databases initialized successfully!"
echo ""

# ============================================================================
# Step 5: Verification
# ============================================================================
echo "🔍 Step 5: Verification..."
echo "------------------------------------"

# Verify PostgreSQL
echo "PostgreSQL Status:"
if psql -U quantmind -d quantmind -c "SELECT COUNT(*) FROM users;" > /dev/null 2>&1; then
  USER_COUNT=$(psql -U quantmind -d quantmind -t -c "SELECT COUNT(*) FROM users;")
  echo "  ✅ Connected successfully"
  echo "  📊 Users table has $USER_COUNT records"

  # List all tables
  echo ""
  echo "  Available tables:"
  psql -U quantmind -d quantmind -c "\dt" | grep "public" | awk '{print "    - " $3}'
else
  echo "  ❌ PostgreSQL connection failed!"
  exit 1
fi

echo ""

# Verify Redis
echo "Redis Status:"
if redis-cli ping > /dev/null 2>&1; then
  echo "  ✅ Connected successfully"

  # Check database keys
  for db in {0..5}; do
    KEY_COUNT=$(redis-cli -n $db DBSIZE | awk '{print $2}')
    echo "  📊 DB $db: $KEY_COUNT keys"
  done
else
  echo "  ❌ Redis connection failed!"
  exit 1
fi

echo ""

# ============================================================================
# Summary
# ============================================================================
echo "===================================="
echo "✅ All databases initialized successfully!"
echo ""
echo "📊 PostgreSQL:"
echo "   Connection: postgresql://quantmind:quantmind2026@localhost:5432/quantmind"
echo "   Default users:"
echo "     - Username: admin / Password: admin123"
echo "     - Username: demo / Password: admin123"
echo ""
echo "📦 Redis:"
echo "   Connection: redis://localhost:6379"
echo "   Databases: 0-15 (allocation shown above)"
echo ""
echo "🔧 Management Commands:"
echo "   PostgreSQL:"
echo "     - Connect: psql -U quantmind -d quantmind"
echo "     - Stop:    brew services stop postgresql@15"
echo "     - Start:   brew services start postgresql@15"
echo ""
echo "   Redis:"
echo "     - Connect: redis-cli"
echo "     - Stop:    redis-cli shutdown"
echo "     - Start:   redis-server ~/.redis/redis-quantmind.conf"
echo ""
echo "🚀 Next Steps:"
echo "   1. Start backend services: uv run dev.py"
echo "   2. Or use Docker: docker-compose up -d"
echo "===================================="
