# Ollama 环境变量配置

## 需要添加到 `.env` 文件的配置

将以下配置添加到你的 `.env` 文件中（建议添加在第 60 行之后，AI API 配置部分）：

```bash
# ============ Ollama 本地 LLM 配置 ============
# LLM 提供商: ollama (本地), qwen (云端), deepseek (云端)
LLM_PROVIDER=ollama

# Ollama 服务地址 (默认本地)
OLLAMA_BASE_URL=http://localhost:11434

# Ollama 模型名称
# 推荐: qwen2.5:latest (通用), qwen2.5-coder:latest (代码专用)
OLLAMA_MODEL=qwen2.5:latest

# ============ 可选: LLM 回退配置 ============
# 当 Ollama 不可用时，自动回退到云端 LLM
# LLM_FALLBACK_PROVIDERS=qwen,deepseek

# ============ 可选: 性能优化 ============
# 最大并发请求数
# LLM_MAX_CONCURRENCY=4

# 请求超时时间(秒)
# LLM_TIMEOUT=180
```

## 完整配置示例

如果你想同时保留云端 LLM 作为备用，可以这样配置：

```bash
# ============ LLM 配置 ============
# 主提供商: 本地 Ollama
LLM_PROVIDER=ollama
OLLAMA_BASE_URL=http://localhost:11434
OLLAMA_MODEL=qwen2.5:latest

# 回退提供商1: Qwen 云端 (需要时取消注释)
# DASHSCOPE_API_KEY=sk-your-api-key-here
# QWEN_MODEL=qwen-turbo

# 回退提供商2: DeepSeek 云端 (需要时取消注释)
# DEEPSEEK_API_KEY=sk-your-api-key-here
# DEEPSEEK_MODEL=deepseek-chat

# 回退顺序
LLM_FALLBACK_PROVIDERS=qwen,deepseek
```

## 快速切换提供商

### 使用 Ollama 本地模型
```bash
LLM_PROVIDER=ollama
```

### 切换回 Qwen 云端
```bash
LLM_PROVIDER=qwen
DASHSCOPE_API_KEY=sk-your-api-key
```

### 使用 DeepSeek 云端
```bash
LLM_PROVIDER=deepseek
DEEPSEEK_API_KEY=sk-your-api-key
```

## 注意事项

1. **Ollama 模式不需要 API Key** - 完全本地运行
2. **首次使用需要拉取模型** - 运行 `./scripts/setup_ollama.sh`
3. **模型大小约 4GB** - 确保有足够磁盘空间
4. **重启服务生效** - 修改配置后需要 `docker-compose restart`

## 验证配置

修改 `.env` 后，运行以下命令验证：

```bash
# 1. 检查 Ollama 服务
curl http://localhost:11434/api/tags

# 2. 重启后端
docker-compose restart engine

# 3. 查看日志确认使用的提供商
docker-compose logs engine | grep -i "llm_provider\|ollama"
```

## 更多信息

详细配置说明请参阅 [OLLAMA_SETUP.md](./OLLAMA_SETUP.md)
