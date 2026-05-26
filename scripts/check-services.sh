#!/bin/bash
# 检查所有服务的运行状态

echo "🔍 Checking QuantMind Services Status"
echo "====================================="
echo ""

# 检查 PostgreSQL
echo "📊 PostgreSQL:"
if docker compose ps db | grep -q "Up"; then
  echo "   ✅ Running (docker)"
  docker compose exec db psql -U quantmind -d quantmind -c "SELECT version();" -t | head -1 | xargs
elif pg_isready -h localhost -p 5432 > /dev/null 2>&1; then
  echo "   ✅ Running (local)"
else
  echo "   ❌ Not running"
fi
echo ""

# 检查 Redis
echo "📦 Redis:"
if docker compose ps redis | grep -q "Up"; then
  echo "   ✅ Running (docker)"
  docker compose exec redis redis-cli ping
elif redis-cli -h localhost -p 6379 ping > /dev/null 2>&1; then
  echo "   ✅ Running (local)"
else
  echo "   ❌ Not running"
fi
echo ""

# 检查各个后端服务
check_service() {
  local name=$1
  local port=$2

  if curl -s http://localhost:$port/health > /dev/null 2>&1 || \
     curl -s http://localhost:$port/docs > /dev/null 2>&1; then
    echo "   ✅ $name (port $port)"
  else
    echo "   ❌ $name (port $port) - Not responding"
  fi
}

echo "🚀 Backend Services:"
check_service "API Gateway" 8000
check_service "Engine" 8001
check_service "Trade" 8002
check_service "Stream" 8003
echo ""

# 检查进程
echo "🔄 Running Processes:"
ps aux | grep -E "uvicorn|celery|dev.py" | grep -v grep | awk '{print "   "$2, $11, $12, $13, $14}'
echo ""

echo "====================================="
echo "💡 Tips:"
echo "   - Start infra:  make infra"
echo "   - Start dev:    make dev"
echo "   - View logs:    docker compose logs -f"
