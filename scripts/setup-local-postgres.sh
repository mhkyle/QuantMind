#!/bin/bash
# 本地 PostgreSQL 安装和初始化脚本（macOS）

set -e

echo "🐘 PostgreSQL 本地开发环境配置"
echo "=================================="
echo ""

# 检查是否已安装 PostgreSQL
if command -v psql &> /dev/null; then
    echo "✅ PostgreSQL 已安装"
    psql --version
else
    echo "📦 安装 PostgreSQL..."

    # 检查 Homebrew
    if ! command -v brew &> /dev/null; then
        echo "❌ 需要先安装 Homebrew"
        echo "   访问: https://brew.sh"
        exit 1
    fi

    # 安装 PostgreSQL
    brew install postgresql@15
    echo "✅ PostgreSQL 安装完成"
fi

echo ""
echo "🔧 配置 PostgreSQL..."

# 启动 PostgreSQL 服务
if brew services list | grep postgresql@15 | grep started > /dev/null; then
    echo "✅ PostgreSQL 服务已运行"
else
    echo "📦 启动 PostgreSQL 服务..."
    brew services start postgresql@15
    sleep 3
    echo "✅ PostgreSQL 服务已启动"
fi

echo ""
echo "📊 创建数据库和用户..."

# 创建数据库用户（如果不存在）
psql postgres -tAc "SELECT 1 FROM pg_roles WHERE rolname='quantmind'" | grep -q 1 || \
psql postgres << EOF
CREATE USER quantmind WITH PASSWORD 'quantmind2026';
ALTER USER quantmind CREATEDB;
\echo '✅ 用户 quantmind 创建成功'
EOF

# 创建数据库（如果不存在）
psql postgres -lqt | cut -d \| -f 1 | grep -qw quantmind || \
psql postgres << EOF
CREATE DATABASE quantmind OWNER quantmind;
\echo '✅ 数据库 quantmind 创建成功'
EOF

echo ""
echo "🔍 验证配置..."

# 测试连接
if psql -U quantmind -d quantmind -c "SELECT 1" &> /dev/null; then
    echo "✅ 数据库连接测试成功"
else
    echo "❌ 数据库连接失败"
    exit 1
fi

echo ""
echo "=================================="
echo "✅ PostgreSQL 本地环境配置完成！"
echo ""
echo "连接信息:"
echo "  Host: localhost"
echo "  Port: 5432"
echo "  Database: quantmind"
echo "  User: quantmind"
echo "  Password: quantmind2026"
echo ""
echo "管理命令:"
echo "  启动: brew services start postgresql@15"
echo "  停止: brew services stop postgresql@15"
echo "  重启: brew services restart postgresql@15"
echo "  连接: psql -U quantmind -d quantmind"
echo "=================================="
