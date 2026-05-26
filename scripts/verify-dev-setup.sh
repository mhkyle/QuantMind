#!/bin/bash
# 验证开发环境配置是否正确

set -e

echo "🔍 QuantMind Development Setup Verification"
echo "==========================================="
echo ""

# 检查 .env 文件
echo "1️⃣  Checking .env file..."
if [ -f ".env" ]; then
  echo "   ✅ .env file exists"

  # 检查必要的环境变量
  required_vars=(
    "APP_ENV"
    "DB_HOST"
    "REDIS_HOST"
    "API_PORT"
  )

  missing=0
  for var in "${required_vars[@]}"; do
    if ! grep -q "^${var}=" .env; then
      echo "   ❌ Missing required variable: $var"
      missing=$((missing + 1))
    fi
  done

  if [ $missing -eq 0 ]; then
    echo "   ✅ All required variables present"
  else
    echo "   ⚠️  $missing required variables missing"
  fi
else
  echo "   ❌ .env file not found"
  echo "   Run: cp .env.dev.example .env"
  exit 1
fi
echo ""

# 检查 Python 依赖
echo "2️⃣  Checking Python dependencies..."
if python -c "import dotenv" 2>/dev/null; then
  echo "   ✅ python-dotenv installed"
else
  echo "   ❌ python-dotenv not installed"
  echo "   Run: pip install python-dotenv"
  exit 1
fi

if python -c "import uvicorn" 2>/dev/null; then
  echo "   ✅ uvicorn installed"
else
  echo "   ❌ uvicorn not installed"
  echo "   Run: pip install -r requirements.txt"
  exit 1
fi
echo ""

# 检查 dev.py 语法
echo "3️⃣  Checking dev.py syntax..."
if python -m py_compile dev.py 2>/dev/null; then
  echo "   ✅ dev.py syntax is valid"
else
  echo "   ❌ dev.py has syntax errors"
  exit 1
fi
echo ""

# 检查脚本权限
echo "4️⃣  Checking script permissions..."
scripts=(
  "scripts/dev-setup.sh"
  "scripts/start-local-infra.sh"
  "scripts/check-services.sh"
)

for script in "${scripts[@]}"; do
  if [ -x "$script" ]; then
    echo "   ✅ $script is executable"
  else
    echo "   ⚠️  $script is not executable (fixing...)"
    chmod +x "$script"
  fi
done
echo ""

# 检查 Docker
echo "5️⃣  Checking Docker..."
if command -v docker &> /dev/null; then
  echo "   ✅ Docker is installed"

  if docker info > /dev/null 2>&1; then
    echo "   ✅ Docker daemon is running"
  else
    echo "   ⚠️  Docker daemon is not running"
    echo "   Please start Docker"
  fi
else
  echo "   ⚠️  Docker is not installed"
  echo "   Required for PostgreSQL and Redis"
fi
echo ""

echo "==========================================="
echo "✅ Verification complete!"
echo ""
echo "Next steps:"
echo "  1. Start infrastructure: make infra"
echo "  2. Start services: make dev"
echo "==========================================="
