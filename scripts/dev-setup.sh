#!/bin/bash
# 本地开发环境一键配置脚本

set -e

echo "🔧 QuantMind Local Development Setup"
echo "===================================="
echo ""

# 1. 检查 uv 是否安装
echo "📦 Step 1: Checking Python installation..."
if ! command -v python3 &> /dev/null; then
  echo "❌ Python 3 not found. Please install Python 3.9 or higher."
  exit 1
else
  echo "✅ Python is installed ($(python3 --version))"
fi
echo ""

# 2. 创建虚拟环境并安装依赖
echo "📦 Step 2: Setting up Python environment..."
if [ ! -d ".venv" ]; then
  echo "Creating virtual environment..."
  python3 -m venv .venv
fi

echo "Activating virtual environment..."
source .venv/bin/activate

echo "Installing dependencies..."
pip install -r requirements.txt

echo "✅ Python dependencies installed!"
echo ""

# 3. 创建 .env 文件
echo "📝 Step 3: Setting up environment variables..."
if [ ! -f ".env" ]; then
  if [ -f ".env.dev.example" ]; then
    echo "Creating .env from .env.dev.example template..."
    cp .env.dev.example .env
    echo "✅ .env file created"
  else
    echo "❌ Error: .env.dev.example not found!"
    exit 1
  fi
else
  echo "⚠️  .env file already exists, skipping..."
fi
echo ""

# 4. 创建必要的目录
echo "📁 Step 4: Creating data directories..."
mkdir -p data/backtest_results
mkdir -p logs
mkdir -p models
mkdir -p db
mkdir -p user_pools_local
mkdir -p strategy_templates
echo "✅ Directories created"
echo ""

# 5. 启动基础设施
echo "🐳 Step 5: Starting infrastructure (PostgreSQL + Redis)..."
bash scripts/start-local-infra.sh
echo ""

# 6. 等待数据库就绪
echo "⏳ Waiting for PostgreSQL to be ready..."
sleep 5

# 7. 初始化数据库 (可选，如果有初始化脚本)
if [ -f "scripts/init-db.sh" ]; then
  echo "🗄️  Initializing database..."
  bash scripts/init-db.sh
fi
echo ""

echo "===================================="
echo "✅ Development environment setup complete!"
echo ""
echo "🚀 Quick Start:"
echo "   1. Start all services:    uv run dev.py"
echo "   2. Start single service:  uv run dev.py api"
echo "   3. Start celery worker:   uv run dev.py celery"
echo ""
echo "📚 Available services:"
echo "   - API Gateway:  http://localhost:8000"
echo "   - Engine:       http://localhost:8001"
echo "   - Trade:        http://localhost:8002"
echo "   - Stream:       http://localhost:8003"
echo ""
echo "🔥 Hot-reload is enabled - your code changes will auto-restart services!"
echo "===================================="
