# 🚀 QuantMind 快速开发指南

> 5 分钟快速启动本地开发环境

## 🎯 一键启动

```bash
# 1. 激活虚拟环境
source .venv/bin/activate

# 2. 配置环境变量
cp .env.dev.example .env

# 3. 启动基础设施
make infra

# 4. 启动所有服务（本地开发模式）
make dev
# 等同于: python backend/main_oss.py
```

就这么简单！访问 http://localhost:8000 查看 API 文档。

---

## 📋 详细步骤

### 第一步：安装依赖

```bash
# 确保已安装 Docker
docker --version

# 如果未安装 uv，脚本会自动安装
make setup
```

### 第二步：启动服务

**本地开发模式使用 `backend/main_oss.py` 入口**

```bash
# 方式 1: 启动所有服务（推荐）
make dev
# 等同于: bash run_dev.sh
# 或: export PYTHONPATH=$(pwd) && python backend/main_oss.py

# 方式 2: 只启动某个服务（调试时使用）
make dev-api      # API Gateway (端口 8000)
make dev-engine   # Engine Service (端口 8001)
make dev-trade    # Trade Service (端口 8002)
make dev-stream   # Stream Service (端口 8003)
make dev-celery   # Celery Worker

# 方式 3: 使用启动脚本（自动设置 PYTHONPATH）
bash run_dev.sh          # 所有服务
bash run_dev.sh api      # 只启动 API 服务

# 方式 4: 直接运行（需要手动设置 PYTHONPATH）
export PYTHONPATH=$(pwd)
SERVICE_MODE=all python backend/main_oss.py
SERVICE_MODE=api python backend/main_oss.py
```

### 第三步：开始开发

**本地开发模式特点**:

1. 打开编辑器，修改 `backend/` 下的代码
2. 保存文件
3. **手动重启服务** - Ctrl+C 停止，然后 `make dev` 重新启动

**注意**: 本地开发模式统一使用 `backend/main_oss.py` 启动（通过 `SERVICE_MODE` 控制服务）。修改代码后需要手动重启服务。

---

## 🔧 常用命令

| 命令 | 说明 |
|------|------|
| `make help` | 显示所有可用命令 |
| `make dev` | 启动所有服务 |
| `make infra` | 启动基础设施 (PostgreSQL + Redis) |
| `make test` | 运行所有测试 |
| `make lint` | 代码检查 |
| `make format` | 代码格式化 |
| `make clean` | 清理临时文件 |

---

## 🌐 服务地址

启动成功后，可访问：

| 服务 | 地址 | 说明 |
|------|------|------|
| **API Gateway** | http://localhost:8000 | 主入口 |
| **API 文档** | http://localhost:8000/docs | Swagger UI |
| **Engine** | http://localhost:8001 | 回测引擎 |
| **Trade** | http://localhost:8002 | 交易服务 |
| **Stream** | http://localhost:8003 | 实时行情 |

---

## 🐛 调试技巧

### 1. 查看服务状态

```bash
# 快速检查所有服务
bash scripts/check-services.sh

# 查看 Docker 服务
docker compose ps

# 查看服务日志
docker compose logs -f db redis
```

### 2. 只启动某个服务调试

```bash
# 启动基础设施
make infra

# 只启动 API 服务（便于调试）
make dev-api
```

### 3. 重启服务

```bash
# Ctrl+C 停止服务

# 重新启动
make dev
```

---

## 🔧 开发模式说明

**本地开发模式 (backend/main_oss.py)**:

- ✅ 完整的服务功能
- ✅ DEBUG 日志级别（按 `.env` 配置）
- ✅ 错误堆栈完整显示
- ✅ 支持断点调试
- ⚠️ 修改代码后需要手动重启服务

```bash
# 启动所有服务
make dev

# 启动单个服务
make dev-api
make dev-engine
make dev-trade
make dev-stream
```

---

## 📊 测试

```bash
# 运行所有测试
make test

# 只运行单元测试
make test-unit

# 只运行集成测试
make test-int

# 运行特定测试
python backend/run_tests.py trade-long-short
```

---

## 🔄 开发模式对比

| 特性 | Docker 模式 | 本地开发模式 (backend/main_oss.py) |
|------|------------|-------------------------------|
| **启动速度** | 慢 (~60s) | 快 (~10s) |
| **代码热重载** | ❌ 不支持 | ❌ 需手动重启 |
| **调试友好度** | ❌ 需进入容器 | ✅ 直接调试 |
| **完整功能** | ✅ 生产环境 | ✅ 完整功能 |
| **适用场景** | 生产部署、集成测试 | 🎯 日常开发、调试 |

**推荐使用**：
- **日常开发**: `make dev`（启动所有服务）
- **单服务调试**: `make dev-api`（按需替换为 engine/trade/stream）
- **部署测试**: `docker compose up`（Docker 模式）

---

## ❓ 常见问题

### 端口被占用

修改 `.env` 文件中的端口：

```bash
# 编辑 .env 文件
vim .env

# 修改端口配置
API_PORT=8100  # 改为其他端口

# 重启服务
make dev
```

### 数据库连接失败

```bash
# 重启基础设施
docker compose restart db redis

# 检查日志
docker compose logs db
```

### 依赖安装失败

```bash
# 激活虚拟环境
source .venv/bin/activate

# 清理并重装
rm -rf .venv
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

---

## 📚 更多文档

- [完整开发文档](./DEV_SETUP.md)
- [项目架构说明](./CLAUDE.md)
- [测试文档](./backend/run_tests.py)

---

## 🎉 开始开发吧！

```bash
# 一键启动
make setup && make dev
```

Happy Coding! 🚀
