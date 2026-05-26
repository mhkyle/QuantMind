#!/bin/bash
# 检查本地数据库状态
# Check local database status

set -e

echo "🔍 QuantMind Database Status Check"
echo "===================================="
echo ""

# Check PostgreSQL
echo "📊 PostgreSQL Status:"
if psql -U quantmind -d quantmind -c "SELECT 1" &> /dev/null; then
  echo "  ✅ PostgreSQL is running"

  # Count tables
  TABLE_COUNT=$(psql -U quantmind -d quantmind -t -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public';" | xargs)
  echo "  📋 Tables: $TABLE_COUNT"

  # Count users
  USER_COUNT=$(psql -U quantmind -d quantmind -t -c "SELECT COUNT(*) FROM users;" | xargs)
  echo "  👤 Users: $USER_COUNT"

  # List sample data
  echo ""
  echo "  Sample Users:"
  psql -U quantmind -d quantmind -t -c "SELECT '    - ' || username || ' (ID: ' || id || ', Super: ' || is_superuser || ')' FROM users ORDER BY id LIMIT 5;"
else
  echo "  ❌ PostgreSQL is not running or not accessible"
  echo "     Run: brew services start postgresql@15"
fi

echo ""

# Check Redis
echo "📦 Redis Status:"
if redis-cli ping &> /dev/null; then
  echo "  ✅ Redis is running"

  # Redis version
  REDIS_VERSION=$(redis-cli INFO server | grep redis_version | cut -d: -f2 | tr -d '\r')
  echo "  📌 Version: $REDIS_VERSION"

  echo ""
  echo "  Database Key Counts:"
  for db in {0..5}; do
    KEY_COUNT=$(redis-cli -n $db DBSIZE)
    case $db in
      0) DB_NAME="General Cache" ;;
      1) DB_NAME="Authentication" ;;
      2) DB_NAME="Trade Data" ;;
      3) DB_NAME="Market Data" ;;
      4) DB_NAME="Backtest Results" ;;
      5) DB_NAME="Other Cache" ;;
    esac
    printf "    DB %d (%s): %d keys\n" "$db" "$DB_NAME" "$KEY_COUNT"
  done

  # Show sample keys from DB 1 (Auth)
  SAMPLE_KEYS=$(redis-cli -n 1 KEYS "*" | head -3)
  if [ ! -z "$SAMPLE_KEYS" ]; then
    echo ""
    echo "  Sample Keys (DB 1 - Auth):"
    echo "$SAMPLE_KEYS" | while read key; do
      echo "    - $key"
    done
  fi
else
  echo "  ❌ Redis is not running"
  echo "     Run: redis-server ~/.redis/redis-quantmind.conf"
fi

echo ""
echo "===================================="
echo ""

# Summary
PG_OK=0
REDIS_OK=0

psql -U quantmind -d quantmind -c "SELECT 1" &> /dev/null && PG_OK=1
redis-cli ping &> /dev/null && REDIS_OK=1

if [ $PG_OK -eq 1 ] && [ $REDIS_OK -eq 1 ]; then
  echo "✅ All databases are healthy!"
  echo ""
  echo "🚀 Ready to start development:"
  echo "   uv run dev.py              # Start all services"
  echo "   docker-compose up -d       # Or use Docker"
elif [ $PG_OK -eq 0 ] && [ $REDIS_OK -eq 0 ]; then
  echo "❌ Both databases are down!"
  echo ""
  echo "🔧 Run initialization:"
  echo "   bash scripts/init-all-dbs.sh"
else
  if [ $PG_OK -eq 0 ]; then
    echo "⚠️  PostgreSQL is down!"
    echo "   bash scripts/setup-local-postgres.sh"
  fi
  if [ $REDIS_OK -eq 0 ]; then
    echo "⚠️  Redis is down!"
    echo "   redis-server ~/.redis/redis-quantmind.conf"
  fi
fi

echo ""
