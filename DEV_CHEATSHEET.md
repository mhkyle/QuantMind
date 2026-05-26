# QuantMind 开发速查表

## 🚀 快速命令

```bash
# 一键启动开发环境
make setup && make dev

# 验证环境配置
make verify

# 启动所有服务
make dev                    # 使用 backend/main_oss.py

# 启动单个服务调试
make dev-api                 # API (8000)
make dev-engine              # Engine (8001)
make dev-trade               # Trade (8002)
make dev-stream              # Stream (8003)
make dev-celery              # Celery Worker

# 基础设施管理
make infra          # 启动 PostgreSQL + Redis
make infra-down     # 停止所有服务

# 测试
make test           # 所有测试
make test-unit      # 单元测试
make test-integration  # 集成测试
make test-trade-long-short  # QMT 多空链路测试

# 代码质量
make lint           # 检查代码
make format         # 格式化代码
make clean          # 清理临时文件
```

## 📊 服务地址

| 服务 | 地址 | 说明 |
|------|------|------|
| API | http://localhost:8000 | 主入口 |
| API Docs | http://localhost:8000/docs | Swagger UI |
| Engine | http://localhost:8001 | 回测引擎 |
| Trade | http://localhost:8002 | 交易服务 |
| Stream | http://localhost:8003 | 实时行情 |

## 🔧 开发模式对比

| 模式 | 命令 | 热重载 | 调试 | 场景 |
|------|------|--------|------|------|
| **本地** | `make dev` | ❌ | ✅ | 日常开发 |
| **Docker** | `docker compose up` | ❌ | ❌ | 生产部署 |

## 🛠️ 常用操作

### 修改代码

```bash
# 方式 1: 使用单服务模式调试
make dev-api  # 启动 API 服务

# 编辑代码
vim backend/services/api/routes/user.py

# 保存后请手动重启服务

# 测试
curl http://localhost:8000/api/v1/users

# 方式 2: 使用标准模式（所有服务）
make dev  # 启动所有服务

# 编辑代码后需要手动重启
# Ctrl+C 停止，然后重新 make dev
```

### 调试服务

```bash
# 方法 1: 终端直接运行（查看日志）
make dev-api

# 方法 2: VS Code 断点调试
# 按 F5 → 选择 "Debug API Service"

# 方法 3: 手动运行（等同 make dev-api）
export PYTHONPATH=$(pwd) && SERVICE_MODE=api python backend/main_oss.py
```

### 查看状态

```bash
# 快速检查所有服务
bash scripts/check-services.sh

# 查看 Docker 服务
docker compose ps

# 查看进程
ps aux | grep uvicorn
```

### 故障排查

```bash
# 端口被占用
lsof -i :8000
kill -9 <PID>

# 数据库连接失败
docker compose restart db

# 依赖问题
rm -rf .venv && make setup

# 重置环境
make infra-down && make clean && make setup
```

## 📁 项目结构

```
QuantMind/
├── Makefile                  # 快捷命令 ⭐
├── .env.dev.example          # 环境配置模板
├── backend/
│   ├── main_oss.py          # 统一本地/容器入口
│   ├── services/            # 四个服务
│   │   ├── api/            # API Gateway
│   │   ├── engine/         # 回测引擎
│   │   ├── trade/          # 交易服务
│   │   └── stream/         # 实时行情
│   └── shared/             # 共享模块
└── scripts/
    ├── dev-setup.sh        # 一键配置
    ├── start-local-db.sh     # 启动本地数据库
    └── check-services.sh    # 检查服务状态
```

## 🧪 测试

```bash
# 所有测试
python backend/run_tests.py all

# 特定测试
python backend/run_tests.py unit
python backend/run_tests.py integration
python backend/run_tests.py trade-long-short

# 使用 pytest
pytest backend/tests/unit/
pytest backend/tests/integration/
```

## 📝 环境变量

开发模式建议（在 `.env` 中配置）：

```python
APP_ENV=development
DEBUG=true
LOG_LEVEL=DEBUG
DB_HOST=localhost
REDIS_HOST=localhost
API_PORT=8000
ENGINE_PORT=8001
TRADE_PORT=8002
STREAM_PORT=8003
```

覆盖环境变量：

```bash
# 创建 .env 文件
cp .env.dev.example .env

# 修改端口
echo "API_PORT=8100" >> .env

# 启动服务
make dev
```

## 💡 高效开发技巧

### 1. 只启动需要的服务

```bash
make infra          # 只启动 DB + Redis
make dev-api        # 只启动 API 服务
```

### 2. 使用 VS Code 调试

- 按 `F5` 启动调试
- 设置断点
- 查看变量值
- 单步执行

### 3. 快速测试 API

```bash
# 启动 API
make dev-api

# 打开浏览器
open http://localhost:8000/docs

# 或使用 curl
curl http://localhost:8000/health
```

### 4. 查看实时日志

```bash
# 启动服务（日志直接输出到终端）
make dev

# 或查看 Docker 日志
docker compose logs -f db redis
```

### 5. 代码格式化

```bash
# 格式化代码
make format

# 检查代码
make lint

# 提交前执行
make format && make lint && make test
```

## 🐳 Docker vs 本地开发

### Docker 模式

```bash
# 启动
docker compose up -d

# 查看日志
docker compose logs -f quantmind

# 重启服务
docker compose restart quantmind

# 停止
docker compose down
```

### 本地开发模式

```bash
# 启动
make dev

# 查看日志（直接输出）

# 重启服务（自动，代码修改后）

# 停止
Ctrl+C
```

## 🎯 最佳实践

1. **日常开发**: `make dev`
2. **调试单个服务**: `make dev-api`
3. **提交前**: `make format && make lint && make test`
4. **部署前**: `docker compose up` 验证

## 📚 更多资源

- [快速开发指南](./QUICKSTART_DEV.md) - 5 分钟上手
- [详细配置文档](./DEV_SETUP.md) - 完整配置说明
- [项目架构](./CLAUDE.md) - 架构和规范

---

**提示**: 保存此文件为书签，随时查阅！
