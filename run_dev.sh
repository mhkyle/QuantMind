#!/bin/bash
# QuantMind 开发模式启动脚本
# 自动设置 PYTHONPATH 和加载 .env

# 获取脚本所在目录（项目根目录）
PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"

# 设置 PYTHONPATH
export PYTHONPATH="$PROJECT_ROOT"

# 检查虚拟环境
if [ -z "$VIRTUAL_ENV" ]; then
  echo "⚠️  Warning: Virtual environment not activated"
  echo "   Please run: source .venv/bin/activate"
  exit 1
fi

# 检查 .env 文件
if [ ! -f "$PROJECT_ROOT/.env" ]; then
  echo "❌ Error: .env file not found"
  echo "   Please run: cp .env.dev.example .env"
  exit 1
fi

# 解析命令行参数
if [ $# -eq 0 ]; then
  # 无参数：启动所有服务
  python "$PROJECT_ROOT/backend/main_oss.py"
else
  # 有参数：启动指定服务
  SERVICE_MODE=$1 python "$PROJECT_ROOT/backend/main_oss.py"
fi
