#!/bin/bash
# 本地 Redis 安装和配置脚本（macOS）

set -e

echo "📦 Redis 本地开发环境配置"
echo "=================================="
echo ""

# 检查是否已安装 Redis
if command -v redis-server &> /dev/null; then
    echo "✅ Redis 已安装"
    redis-server --version
else
    echo "📦 安装 Redis..."

    # 检查 Homebrew
    if ! command -v brew &> /dev/null; then
        echo "❌ 需要先安装 Homebrew"
        echo "   访问: https://brew.sh"
        exit 1
    fi

    # 安装 Redis
    brew install redis
    echo "✅ Redis 安装完成"
fi

echo ""
echo "🔧 配置 Redis..."

# 创建配置目录
mkdir -p ~/.redis

# 创建本地 Redis 配置文件
cat > ~/.redis/redis-quantmind.conf << 'EOF'
# QuantMind 本地开发 Redis 配置

# 端口
port 6379

# 绑定地址（本地开发）
bind 127.0.0.1

# 后台运行
daemonize yes

# PID 文件
pidfile /tmp/redis-quantmind.pid

# 日志文件
logfile /tmp/redis-quantmind.log

# 数据库数量
databases 16

# 持久化
save 900 1
save 300 10
save 60 10000

# AOF 持久化
appendonly yes
appendfilename "appendonly.aof"

# 工作目录
dir /tmp/redis-quantmind

# 最大内存（512MB）
maxmemory 512mb
maxmemory-policy allkeys-lru

# 禁用保护模式（仅本地开发）
protected-mode no
EOF

echo "✅ Redis 配置文件创建: ~/.redis/redis-quantmind.conf"

# 创建数据目录
mkdir -p /tmp/redis-quantmind

echo ""
echo "🚀 启动 Redis..."

# 停止可能正在运行的 Redis
if [ -f /tmp/redis-quantmind.pid ]; then
    OLD_PID=$(cat /tmp/redis-quantmind.pid)
    if ps -p $OLD_PID > /dev/null 2>&1; then
        echo "停止旧的 Redis 实例..."
        kill $OLD_PID
        sleep 1
    fi
fi

# 启动 Redis
redis-server ~/.redis/redis-quantmind.conf

# 等待启动
sleep 2

echo ""
echo "🔍 验证配置..."

# 测试连接
if redis-cli ping > /dev/null 2>&1; then
    echo "✅ Redis 连接测试成功"
    redis-cli INFO server | grep redis_version
else
    echo "❌ Redis 连接失败"
    exit 1
fi

echo ""
echo "=================================="
echo "✅ Redis 本地环境配置完成！"
echo ""
echo "连接信息:"
echo "  Host: localhost"
echo "  Port: 6379"
echo "  Database: 0-15 (共16个数据库)"
echo ""
echo "管理命令:"
echo "  启动: redis-server ~/.redis/redis-quantmind.conf"
echo "  停止: redis-cli shutdown"
echo "  连接: redis-cli"
echo "  查看日志: tail -f /tmp/redis-quantmind.log"
echo ""
echo "数据库分配 (QuantMind):"
echo "  DB 0: 通用缓存"
echo "  DB 1: 用户认证"
echo "  DB 2: 交易数据"
echo "  DB 3: 市场数据"
echo "  DB 4: 回测结果"
echo "  DB 5: 其他缓存"
echo "=================================="
