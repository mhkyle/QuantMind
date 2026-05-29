#!/bin/bash
# Ollama 本地 LLM 设置脚本

set -e

echo "========================================="
echo "QuantMind Ollama 本地 LLM 设置"
echo "========================================="
echo ""

# 检查 Ollama 是否已安装
if ! command -v ollama &> /dev/null; then
  echo "❌ Ollama 未安装"
  echo ""
  echo "请访问 https://ollama.ai 下载安装，或使用以下命令:"
  echo "  macOS:   brew install ollama"
  echo "  Linux:   curl -fsSL https://ollama.ai/install.sh | sh"
  echo ""
  exit 1
fi

echo "✅ Ollama 已安装: $(ollama --version)"
echo ""

# 检查 Ollama 服务是否运行
if ! curl -s http://localhost:11434/api/tags &> /dev/null; then
  echo "⚠️  Ollama 服务未运行，正在启动..."
  echo ""

  # macOS 后台启动 Ollama
  if [[ "$OSTYPE" == "darwin"* ]]; then
    nohup ollama serve > /tmp/ollama.log 2>&1 &
    sleep 3
  else
    echo "请在另一个终端运行: ollama serve"
    exit 1
  fi
fi

echo "✅ Ollama 服务运行中"
echo ""

# 拉取推荐模型
MODEL="qwen2.5:latest"
echo "📥 正在拉取模型: $MODEL"
echo "   (首次拉取可能需要几分钟，模型大小约 4GB)"
echo ""

ollama pull $MODEL

echo ""
echo "========================================="
echo "✅ 设置完成！"
echo "========================================="
echo ""
echo "模型已就绪: $MODEL"
echo ""
echo "后续步骤:"
echo "1. 确保 .env 文件中已配置:"
echo "   LLM_PROVIDER=ollama"
echo "   OLLAMA_MODEL=qwen2.5:latest"
echo ""
echo "2. 启动后端服务:"
echo "   docker-compose up -d"
echo "   或: SERVICE_MODE=engine python backend/main_oss.py"
echo ""
echo "3. 验证配置:"
echo "   curl http://localhost:11434/api/tags"
echo ""
