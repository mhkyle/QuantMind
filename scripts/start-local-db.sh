#!/bin/bash
# 启动本地数据库服务（PostgreSQL + Redis）

set -e

echo "🚀 启动本地数据库服务"
echo "=================================="
echo ""

# 启动 PostgreSQL
echo "🐘 启动 PostgreSQL..."
if brew services list | grep postgresql@15 | grep started > /dev/null; then
    echo "   ✅ PostgreSQL 已在运行"
else
    brew services start postgresql@15
    sleep 2
    echo "   ✅ PostgreSQL 已启动"
fi

# 测试 PostgreSQL 连接
if psql -U quantmind -d quantmind -c "SELECT 1" &> /dev/null; then
    echo "   ✅ PostgreSQL 连接正常"
else
    echo "   ⚠️  PostgreSQL 连接失败，请检查配置"
fi

echo ""

# 启动 Redis
echo "📦 启动 Redis..."
if redis-cli ping &> /dev/null; then
    echo "   ✅ Redis 已在运行"
else
    if [ -f ~/.redis/redis-quantmind.conf ]; then
        redis-server ~/.redis/redis-quantmind.conf
        sleep 2
        echo "   ✅ Redis 已启动"
    else
        echo "   ❌ Redis 配置文件不存在"
        echo "   请先运行: bash scripts/setup-local-redis.sh"
        exit 1
    fi
fi

# 测试 Redis 连接
if redis-cli ping &> /dev/null; then
    echo "   ✅ Redis 连接正常"
else
    echo "   ⚠️  Redis 连接失败，请检查配置"
fi

echo ""
echo "=================================="
echo "✅ 本地数据库服务已全部启动！"
echo ""
echo "PostgreSQL:"
echo "  地址: localhost:5432"
echo "  数据库: quantmind"
echo "  用户: quantmind"
echo ""
echo "Redis:"
echo "  地址: localhost:6379"
echo ""
echo "管理命令:"
echo "  停止: bash scripts/stop-local-db.sh"
echo "  查看状态: bash scripts/check-local-db.sh"
echo "=================================="
