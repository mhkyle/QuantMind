#!/bin/bash
# 停止本地数据库服务

set -e

echo "🛑 停止本地数据库服务"
echo "=================================="
echo ""

# 停止 PostgreSQL
echo "🐘 停止 PostgreSQL..."
if brew services list | grep postgresql@15 | grep started > /dev/null; then
    brew services stop postgresql@15
    echo "   ✅ PostgreSQL 已停止"
else
    echo "   ✅ PostgreSQL 未运行"
fi

echo ""

# 停止 Redis
echo "📦 停止 Redis..."
if redis-cli ping &> /dev/null; then
    redis-cli shutdown
    echo "   ✅ Redis 已停止"
else
    echo "   ✅ Redis 未运行"
fi

echo ""
echo "=================================="
echo "✅ 本地数据库服务已全部停止"
echo "=================================="
