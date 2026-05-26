#!/bin/bash
# QuantMind 完全本地开发环境一键配置脚本

set -e

echo "🚀 QuantMind 完全本地开发环境配置"
echo "=========================================="
echo ""
echo "此脚本将配置："
echo "  1. 本地 PostgreSQL 数据库"
echo "  2. 本地 Redis 缓存"
echo "  3. Python 虚拟环境和依赖"
echo "  4. 环境变量配置"
echo "  5. 数据库初始化"
echo ""
read -p "是否继续? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ 已取消"
    exit 1
fi

echo ""
echo "=========================================="
echo "📦 步骤 1/5: 配置 PostgreSQL"
echo "=========================================="
bash scripts/setup-local-postgres.sh

echo ""
echo "=========================================="
echo "📦 步骤 2/5: 配置 Redis"
echo "=========================================="
bash scripts/setup-local-redis.sh

echo ""
echo "=========================================="
echo "📦 步骤 3/5: 配置 Python 环境"
echo "=========================================="

if [ ! -d ".venv" ]; then
    echo "创建虚拟环境..."
    python3 -m venv .venv
fi

echo "激活虚拟环境并安装依赖..."
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

echo "✅ Python 环境配置完成"

echo ""
echo "=========================================="
echo "📦 步骤 4/5: 配置环境变量"
echo "=========================================="

if [ ! -f ".env" ]; then
    echo "创建 .env 文件..."
    cp .env.local.example .env
    echo "✅ .env 文件已创建"
else
    echo "⚠️  .env 文件已存在，跳过"
fi

echo ""
echo "=========================================="
echo "📦 步骤 5/5: 初始化数据库"
echo "=========================================="

# 检查数据库是否已有数据
TABLE_COUNT=$(psql -U quantmind -d quantmind -tAc "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='public'")

if [ "$TABLE_COUNT" -gt 0 ]; then
    echo "⚠️  数据库已有 $TABLE_COUNT 个表"
    read -p "是否重新初始化数据库？这将清空现有数据! (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "重新初始化数据库..."
        psql -U quantmind -d quantmind -f scripts/init-local-db.sql
    else
        echo "跳过数据库初始化"
    fi
else
    echo "初始化数据库..."
    psql -U quantmind -d quantmind -f scripts/init-local-db.sql
fi

echo ""
echo "=========================================="
echo "✅ 完全本地开发环境配置完成！"
echo "=========================================="
echo ""
echo "📊 环境信息:"
echo "  PostgreSQL: localhost:5432"
echo "  Redis: localhost:6379"
echo "  数据库: quantmind"
echo "  用户: quantmind"
echo ""
echo "🧪 测试账户:"
echo "  用户名: admin / demo"
echo "  密码: admin123"
echo ""
echo "🚀 快速启动:"
echo "  1. 激活虚拟环境: source .venv/bin/activate"
echo "  2. 检查数据库: bash scripts/check-local-db.sh"
echo "  3. 启动服务: make dev"
echo ""
echo "📚 详细文档:"
echo "  查看 LOCAL_DEV_GUIDE.md"
echo ""
echo "=========================================="
