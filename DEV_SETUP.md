# QuantMind Local Development Setup

本文档介绍如何在本地使用 `uv` 进行开发，支持代码热重载（hot-reload）。

## 前置要求

- Python 3.10+
- Docker & Docker Compose (用于运行 PostgreSQL 和 Redis)
- [uv](https://github.com/astral-sh/uv) (快速 Python 包管理器)

## 快速开始

### 一键配置（推荐）

```bash
# 运行一键配置脚本
bash scripts/dev-setup.sh
```

此脚本会：
1. 安装 `uv`（如果未安装）
2. 创建虚拟环境并安装依赖
3. 创建 `.env` 配置文件
4. 启动 PostgreSQL 和 Redis
5. 初始化必要的目录

### 手动配置

如果你想手动设置开发环境：

#### 1. 安装 uv

```bash
# macOS/Linux
curl -LsSf https://astral.sh/uv/install.sh | sh

# Windows
powershell -c "irm https://astral.sh/uv/install.ps1 | iex"

# 或使用 pip
pip install uv
```

#### 2. 安装依赖

```bash
# 创建虚拟环境
uv venv

# 安装依赖
uv pip install -r requirements.txt
```

#### 3. 配置环境变量

```bash
# 复制示例配置
cp .env.dev.example .env

# 根据需要修改 .env 文件
# 注意: dev.py 会自动从 .env 文件加载环境变量
```

**重要**: `dev.py` 使用 `python-dotenv` 加载 `.env` 文件，不再在代码中硬编码环境变量。所有配置都在 `.env` 文件中管理。

#### 4. 启动基础设施

```bash
# 启动 PostgreSQL 和 Redis
bash scripts/start-local-infra.sh

# 或手动启动
docker compose up -d db redis
```

## 运行服务

### 启动所有服务（推荐用于完整开发）

```bash
uv run dev.py
```

启动后可访问：
- **API Gateway**: http://localhost:8000
- **Engine Service**: http://localhost:8001
- **Trade Service**: http://localhost:8002
- **Stream Service**: http://localhost:8003

### 启动单个服务（推荐用于调试特定服务）

```bash
# 只启动 API 服务
uv run dev.py api

# 只启动 Engine 服务
uv run dev.py engine

# 只启动 Trade 服务
uv run dev.py trade

# 只启动 Stream 服务
uv run dev.py stream

# 只启动 Celery Worker
uv run dev.py celery
```

## 特性说明

### 🔥 热重载（Hot-Reload）

- **自动重启**: 修改 `backend/` 目录下的代码后，相关服务会自动重启
- **无需手动重启**: 大幅提升开发效率
- **基于 uvicorn**: 使用 `--reload` 参数监控文件变化

### 📝 调试模式

- **日志级别**: DEBUG
- **详细输出**: 显示所有请求和响应细节
- **错误堆栈**: 完整的错误堆栈信息

### 🔧 开发友好

- **单进程模式**: 每个服务使用单 worker，便于调试
- **本地数据库**: 使用本地 PostgreSQL 和 Redis
- **独立启动**: 可单独启动某个服务进行调试

## 对比：Docker vs 本地开发

| 特性 | Docker 模式 | 本地开发模式 |
|------|------------|-------------|
| **启动速度** | 慢 (需构建镜像) | 快 |
| **代码热重载** | ❌ 不支持 | ✅ 支持 |
| **调试友好** | ❌ 需要进入容器 | ✅ 直接调试 |
| **隔离性** | ✅ 完全隔离 | ⚠️ 依赖本地环境 |
| **适用场景** | 生产部署、集成测试 | 日常开发、快速迭代 |

## 常见问题

### 1. 端口被占用

如果遇到端口冲突，可以修改 `.env` 文件中的端口配置：

```bash
# .env
API_PORT=8000   # 改为其他端口，如 8100
ENGINE_PORT=8001
TRADE_PORT=8002
STREAM_PORT=8003
```

### 2. 数据库连接失败

确保 PostgreSQL 和 Redis 正在运行：

```bash
# 检查服务状态
docker compose ps

# 查看日志
docker compose logs db redis
```

### 3. 依赖安装失败

尝试清理缓存并重新安装：

```bash
# 删除虚拟环境
rm -rf .venv

# 重新创建并安装
uv venv
uv pip install -r requirements.txt
```

### 4. Celery Worker 无法启动

确保 Redis 已启动，并检查 Redis 连接配置：

```bash
# 测试 Redis 连接
redis-cli ping

# 应该返回 PONG
```

## 开发工作流

### 典型开发流程

```bash
# 1. 启动基础设施（首次或重启后）
bash scripts/start-local-infra.sh

# 2. 启动需要开发的服务
uv run dev.py api  # 或启动所有服务

# 3. 修改代码
# 编辑 backend/ 下的文件，保存后服务自动重启

# 4. 测试
# 使用 Postman/curl 或前端测试

# 5. 运行测试
python backend/run_tests.py unit

# 6. 提交代码
git add .
git commit -m "feat: add new feature"
```

### 与 Docker 模式切换

```bash
# 切换到 Docker 模式
docker compose down  # 停止本地服务
docker compose up -d  # 启动 Docker 容器

# 切换回本地开发模式
docker compose down quantmind celery-worker  # 只停止应用容器
bash scripts/start-local-infra.sh  # 启动基础设施
uv run dev.py  # 启动本地服务
```

## 性能优化建议

### 1. 使用本地数据库快照

如果数据库较大，可以使用快照加速启动：

```bash
# 导出数据库快照
docker compose exec db pg_dump -U quantmind quantmind > snapshot.sql

# 恢复快照
docker compose exec -T db psql -U quantmind quantmind < snapshot.sql
```

### 2. 启用 Python 缓存

确保 `PYTHONPATH` 已设置，避免重复导入：

```bash
export PYTHONPATH=/path/to/QuantMind
```

### 3. 使用 SSD

确保项目目录位于 SSD 上，以获得更快的文件监控和重载速度。

## 下一步

- 查看 [CLAUDE.md](./CLAUDE.md) 了解项目架构
- 查看 [backend/README.md](./backend/README.md) 了解后端服务详情
- 运行测试：`python backend/run_tests.py all`

## 贡献

欢迎提交 Issue 和 Pull Request！
