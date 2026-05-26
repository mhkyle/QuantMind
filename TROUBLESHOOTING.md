# QuantMind 故障排查指南

## 常见问题和解决方案

### 1. uv SSL 证书错误

**错误信息**:
```
error: Request failed after 3 retries in 5.6s
Caused by: invalid peer certificate: UnknownIssuer
```

**原因**: `uv` 尝试下载 Python 时遇到 SSL 证书验证失败。

**解决方案**:

我们已经配置项目不依赖 `uv` 的自动 Python 下载功能：

```bash
# 1. 使用系统 Python（已配置）
# .python-version 和 uv.toml 已设置

# 2. 不要使用 uv run 命令
# ❌ 错误
uv run dev.py
uv run backend/main_oss.py

# ✅ 正确
python dev.py
python backend/main_oss.py

# 3. 使用虚拟环境
source .venv/bin/activate
python dev.py
```

---

### 2. 端口被占用

**错误信息**:
```
OSError: [Errno 48] Address already in use
```

**解决方案**:

```bash
# 方法 1: 查找并杀掉占用端口的进程
lsof -i :8000
kill -9 <PID>

# 方法 2: 修改 .env 文件中的端口
vim .env
# API_PORT=8100
# ENGINE_PORT=8101
# TRADE_PORT=8102
# STREAM_PORT=8103

# 同时更新服务 URL
# TRADE_SERVICE_URL=http://127.0.0.1:8102
# ...

make dev
```

---

### 3. 数据库连接失败

**错误信息**:
```
psycopg2.OperationalError: could not connect to server
```

**解决方案**:

```bash
# 1. 检查 PostgreSQL 是否运行
docker compose ps db

# 2. 启动 PostgreSQL
make infra

# 3. 查看日志
docker compose logs db

# 4. 重启数据库
docker compose restart db

# 5. 检查 .env 配置
cat .env | grep DB_
```

---

### 4. Redis 连接失败

**错误信息**:
```
redis.exceptions.ConnectionError: Error connecting to Redis
```

**解决方案**:

```bash
# 1. 检查 Redis 是否运行
docker compose ps redis

# 2. 启动 Redis
make infra

# 3. 测试连接
redis-cli ping
# 应该返回 PONG

# 4. 重启 Redis
docker compose restart redis
```

---

### 5. python-dotenv 未安装

**错误信息**:
```
ModuleNotFoundError: No module named 'dotenv'
```

**解决方案**:

```bash
# 激活虚拟环境
source .venv/bin/activate

# 安装依赖
pip install python-dotenv>=1.0.0

# 或重新安装所有依赖
pip install -r requirements.txt
```

---

### 6. .env 文件不存在

**错误信息**:
```
⚠️  Warning: .env file not found!
```

**解决方案**:

```bash
# 复制模板文件
cp .env.dev.example .env

# 验证配置
make verify

# 启动服务
make dev
```

---

### 7. 依赖安装失败

**错误信息**:
```
ERROR: Could not install packages due to an EnvironmentError
```

**解决方案**:

```bash
# 1. 清理虚拟环境
rm -rf .venv

# 2. 重新创建虚拟环境
python3 -m venv .venv
source .venv/bin/activate

# 3. 升级 pip
pip install --upgrade pip

# 4. 重新安装依赖
pip install -r requirements.txt

# 5. 如果某个包安装失败，尝试单独安装
pip install <package-name>
```

---

### 8. 服务启动后无响应

**症状**: 服务启动成功，但访问 http://localhost:8000 无响应

**排查步骤**:

```bash
# 1. 检查服务是否真的在运行
ps aux | grep uvicorn

# 2. 检查端口是否被监听
lsof -i :8000

# 3. 检查防火墙
# macOS
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# 4. 尝试使用 127.0.0.1 而不是 localhost
curl http://127.0.0.1:8000/health

# 5. 查看服务日志
# 日志会直接输出到终端
```

---

### 9. 热重载不工作

**症状**: 修改代码后服务没有自动重启

**解决方案**:

```bash
# 1. 确认使用的是 dev.py 启动
python dev.py  # ✅ 正确
python backend/main_oss.py  # ❌ 这个不支持热重载

# 2. 确认修改的是 backend/ 目录下的文件
# 只有 backend/ 目录被监控

# 3. 检查 uvicorn 是否使用了 --reload 参数
# dev.py 中已经配置

# 4. 尝试手动重启
# Ctrl+C 停止服务
# python dev.py 重新启动
```

---

### 10. Celery Worker 启动失败

**错误信息**:
```
celery.exceptions.ImproperlyConfigured
```

**解决方案**:

```bash
# 1. 确保 Redis 正在运行
docker compose ps redis

# 2. 检查 Celery 配置
cat backend/services/engine/qlib_app/celery_config.py

# 3. 单独启动 Celery Worker 测试
python dev.py celery

# 4. 查看详细错误信息
python -m celery -A backend.services.engine.qlib_app.celery_config:celery_app worker --loglevel=debug
```

---

### 11. Docker 容器无法启动

**错误信息**:
```
ERROR: Cannot start service db
```

**解决方案**:

```bash
# 1. 检查 Docker 是否运行
docker info

# 2. 清理 Docker 资源
docker compose down -v
docker system prune -a

# 3. 重新启动
make infra

# 4. 查看详细日志
docker compose logs -f db redis

# 5. 检查端口冲突
lsof -i :5432  # PostgreSQL
lsof -i :6379  # Redis
```

---

### 12. 虚拟环境激活失败

**症状**: `source .venv/bin/activate` 不工作

**解决方案**:

```bash
# 方法 1: 重新创建虚拟环境
rm -rf .venv
python3 -m venv .venv
source .venv/bin/activate

# 方法 2: 使用绝对路径
source /Users/minghyuan/myRepos/QuantMind/.venv/bin/activate

# 方法 3: 检查 shell 类型
echo $SHELL
# 如果是 zsh，可能需要不同的激活方式

# Windows 用户
.venv\Scripts\activate
```

---

## 验证环境配置

运行验证脚本检查所有配置：

```bash
make verify
```

这将检查：
- .env 文件是否存在
- 必要的环境变量是否配置
- Python 依赖是否安装
- dev.py 语法是否正确
- 脚本权限
- Docker 状态

---

## 获取帮助

1. **查看文档**:
   - [快速开发指南](./QUICKSTART_DEV.md)
   - [开发环境配置](./DEV_SETUP.md)
   - [环境变量配置](./ENV_CONFIG_GUIDE.md)
   - [开发速查表](./DEV_CHEATSHEET.md)

2. **检查服务状态**:
   ```bash
   bash scripts/check-services.sh
   ```

3. **查看所有可用命令**:
   ```bash
   make help
   ```

4. **重置环境**（最后手段）:
   ```bash
   # 停止所有服务
   make infra-down
   
   # 清理所有临时文件
   make clean
   
   # 重新配置
   make setup
   
   # 启动服务
   make dev
   ```

---

**提示**: 遇到问题时，首先运行 `make verify` 检查环境配置！
