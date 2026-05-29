# Ollama 本地 LLM 集成指南

本文档介绍如何在 QuantMind 中使用 Ollama 本地大模型进行策略代码生成。

## 概述

Ollama 是一个开源的本地大模型运行框架，支持在本地运行各种开源 LLM 模型，无需 API Key，保护数据隐私。

### 优势

- ✅ **完全免费** - 无需 API Key，无调用限制
- ✅ **数据隐私** - 所有数据在本地处理，不发送到云端
- ✅ **快速响应** - 本地推理，无网络延迟
- ✅ **离线可用** - 无需互联网连接
- ✅ **易于切换** - 支持多种开源模型（Qwen、DeepSeek、Llama 等）

## 快速开始

### 1. 安装 Ollama

**macOS:**
```bash
brew install ollama
```

**Linux:**
```bash
curl -fsSL https://ollama.ai/install.sh | sh
```

**Windows:**
访问 [https://ollama.ai](https://ollama.ai) 下载安装包

### 2. 拉取模型

使用自动化脚本：
```bash
./scripts/setup_ollama.sh
```

或手动拉取：
```bash
# 启动 Ollama 服务
ollama serve

# 拉取推荐模型（约 4GB）
ollama pull qwen3.5:latest
```

### 3. 配置环境变量

在项目根目录的 `.env` 文件中添加（或确认已存在）：

```bash
# Ollama 配置
LLM_PROVIDER=ollama
OLLAMA_BASE_URL=http://localhost:11434
OLLAMA_MODEL=qwen3.5:latest
```

**注意：** 如果 `.env` 文件中已经有 `LLM_PROVIDER=qwen` 或其他值，请修改为 `ollama`。

### 4. 启动服务

```bash
# Docker 方式
docker-compose up -d

# 或本地方式
SERVICE_MODE=engine python backend/main_oss.py
```

### 5. 验证配置

```bash
# 检查 Ollama 服务
curl http://localhost:11434/api/tags

# 应返回已安装的模型列表
```

## 推荐模型

| 模型 | 大小 | 用途 | 推荐度 |
|-----|------|------|--------|
| `qwen2.5:latest` | ~4GB | 通用代码生成（默认） | ⭐⭐⭐⭐⭐ |
| `qwen2.5-coder:latest` | ~4GB | 专注代码生成 | ⭐⭐⭐⭐ |
| `deepseek-coder:latest` | ~4GB | 专注代码生成 | ⭐⭐⭐⭐ |
| `llama3.1:latest` | ~4GB | 通用任务 | ⭐⭐⭐ |
| `codellama:latest` | ~4GB | 代码生成 | ⭐⭐⭐ |

### 切换模型

```bash
# 拉取新模型
ollama pull qwen2.5-coder:latest

# 更新 .env 文件
OLLAMA_MODEL=qwen2.5-coder:latest

# 重启服务
docker-compose restart
```

## 高级配置

### 自定义 Ollama 服务地址

如果 Ollama 运行在其他主机或端口：

```bash
OLLAMA_BASE_URL=http://192.168.1.100:11434
```

### 回退策略

系统支持多 LLM 提供商自动回退，默认顺序：

1. Ollama（本地）
2. Qwen（云端，需要 API Key）
3. DeepSeek（云端，需要 API Key）

配置自定义回退顺序：

```bash
LLM_FALLBACK_PROVIDERS=qwen,deepseek
```

### 性能优化

#### GPU 加速

如果有 NVIDIA GPU：

```bash
# Linux 安装 nvidia-container-toolkit
# macOS 使用 Metal（自动启用）

# Ollama 会自动检测并使用 GPU
```

#### 并发控制

调整并发请求数：

```bash
LLM_MAX_CONCURRENCY=8  # 默认 4
```

#### 超时设置

```bash
LLM_TIMEOUT=180  # 秒，默认 60
```

## 故障排查

### 问题 1: "无法连接到 Ollama 服务"

**原因：** Ollama 服务未启动

**解决：**
```bash
# 启动 Ollama
ollama serve

# 或后台启动
nohup ollama serve > /tmp/ollama.log 2>&1 &
```

### 问题 2: "模型未找到"

**原因：** 模型未拉取

**解决：**
```bash
# 检查已安装模型
ollama list

# 拉取所需模型
ollama pull qwen2.5:latest
```

### 问题 3: 生成速度慢

**原因：** CPU 推理，未使用 GPU

**解决：**
- macOS: 确保使用 Metal（自动）
- Linux: 安装 CUDA 和 nvidia-container-toolkit
- 或考虑使用更小的模型（如 `qwen2.5:7b`）

### 问题 4: 内存不足

**原因：** 模型过大

**解决：**
```bash
# 使用量化版本（更小，速度更快）
ollama pull qwen2.5:7b-q4_0  # 4-bit 量化
```

## 监控与日志

### 查看 Ollama 日志

```bash
# macOS/Linux
tail -f /tmp/ollama.log

# 或查看实时状态
ollama ps
```

### 查看后端日志

```bash
docker-compose logs -f engine
```

## 生产环境部署

### 切换回云端 LLM

在生产环境，建议使用云端 LLM（更稳定、更快）：

```bash
# 生产环境 .env
LLM_PROVIDER=qwen
DASHSCOPE_API_KEY=sk-xxx...
QWEN_MODEL=qwen-turbo
```

### 混合部署

本地开发使用 Ollama，生产环境使用云端：

```bash
# 开发环境
export LLM_PROVIDER=ollama

# 生产环境
export LLM_PROVIDER=qwen
export DASHSCOPE_API_KEY=sk-xxx...
```

## 常见问题 (FAQ)

**Q: Ollama 需要 API Key 吗？**  
A: 不需要。Ollama 完全本地运行，无需任何 API Key。

**Q: Ollama 支持 Windows 吗？**  
A: 支持。从 [ollama.ai](https://ollama.ai) 下载 Windows 安装包。

**Q: 可以同时运行多个模型吗？**  
A: 可以，但会占用更多内存。使用 `ollama run` 可以同时加载多个模型。

**Q: Ollama 生成质量如何？**  
A: `qwen2.5:latest` 在代码生成任务上与云端 `qwen-turbo` 质量相近，但速度取决于硬件。

**Q: 如何卸载 Ollama？**  
A: macOS: `brew uninstall ollama`，Linux: `sudo systemctl disable ollama && sudo rm /usr/local/bin/ollama`

## 参考资源

- [Ollama 官方文档](https://ollama.ai/docs)
- [Ollama GitHub](https://github.com/ollama/ollama)
- [支持的模型列表](https://ollama.ai/library)
- [QuantMind 项目文档](../README.md)

## 更新记录

- **2026-05-29**: 初始版本，添加 Ollama 集成支持
- 默认模型: `qwen2.5:latest`
- 支持自动回退到云端 LLM
