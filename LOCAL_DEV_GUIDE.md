# QuantMind 完全本地开发指南


**适用场景**：
- 日常开发和调试
- 数据库结构开发
- 性能优化
- 不依赖 Docker 的环境

## 📋 前置要求

- macOS (本指南基于 macOS，Linux 类似)
- Homebrew
- Python 3.10+

## 🚀 一键配置

### 方式 1: 完全自动化（推荐）

```bash
# 1. 安装和配置 PostgreSQL
bash scripts/setup-local-postgres.sh

# 2. 安装和配置 Redis
bash scripts/setup-local-redis.sh

# 3. 初始化数据库
psql -U quantmind -d quantmind -f scripts/init-local-db.sql

# 4. 复制本地配置
cp .env.local.example .env

# 5. 启动服务
source .venv/bin/activate
make dev
```

### 方式 2: 手动配置（了解每个步骤）

详见下文分步骤说明。

## 📦 步骤 1: 安装 PostgreSQL

### 自动安装（推荐）

```bash
bash scripts/setup-local-postgres.sh
```

### 手动安装

```bash
# 1. 安装 PostgreSQL 15
brew install postgresql@15

# 2. 启动服务
brew services start postgresql@15

# 3. 创建用户和数据库
psql postgres << EOF
CREATE USER quantmind WITH PASSWORD 'quantmind2026';
ALTER USER quantmind CREATEDB;
CREATE DATABASE quantmind OWNER quantmind;
EOF

# 4. 验证
psql -U quantmind -d quantmind -c "SELECT version()"
```

## 📦 步骤 2: 安装 Redis

### 自动安装（推荐）

```bash
bash scripts/setup-local-redis.sh
```

### 手动安装

```bash
# 1. 安装 Redis
brew install redis

# 2. 启动服务
redis-server ~/.redis/redis-quantmind.conf

# 3. 验证
redis-cli ping
# 应该返回: PONG
```

## 🗄️ 步骤 3: 初始化数据库

```bash
# 运行初始化脚本
psql -U quantmind -d quantmind -f scripts/init-local-db.sql
```

**初始化脚本会创建**：
- 用户和认证表
- 策略表
- 回测任务表
- 持仓和交易订单表
- 市场数据表
- 测试用户和数据

**测试账户**：
- 用户名: `admin` 或 `demo`
- 密码: `admin123`

## ⚙️ 步骤 4: 配置环境变量

```bash
# 使用本地配置模板
cp .env.local.example .env

# 查看配置
cat .env
```

**关键配置**：
```bash
DB_HOST=localhost          # 本地 PostgreSQL
DB_PORT=5432
DB_NAME=quantmind
DB_USER=quantmind
DB_PASSWORD=quantmind2026

REDIS_HOST=localhost       # 本地 Redis
REDIS_PORT=6379
```

## 🚀 步骤 5: 启动服务

```bash
# 1. 激活虚拟环境
source .venv/bin/activate

# 2. 启动所有后端服务
make dev

# 或使用启动脚本
bash run_dev.sh
```

## 🛠️ 日常管理

### 启动/停止数据库

```bash
# 启动所有数据库
bash scripts/start-local-db.sh

# 停止所有数据库
bash scripts/stop-local-db.sh

# 查看数据库状态
bash scripts/check-local-db.sh
```

### PostgreSQL 管理

```bash
# 连接到数据库
psql -U quantmind -d quantmind

# 查看所有表
\dt

# 查看表结构
\d users

# 执行 SQL
SELECT * FROM users;

# 退出
\q
```

### Redis 管理

```bash
# 连接到 Redis
redis-cli

# 查看所有键
KEYS *

# 切换数据库
SELECT 1

# 查看信息
INFO

# 退出
exit
```

### 数据库备份

```bash
# 备份 PostgreSQL
pg_dump -U quantmind quantmind > backup_$(date +%Y%m%d).sql

# 恢复 PostgreSQL
psql -U quantmind -d quantmind < backup_20260524.sql

# 备份 Redis
redis-cli SAVE
# 数据文件位置: /tmp/redis-quantmind/dump.rdb
```

## 🔄 开发模式对比

| 特性 | Docker 模式 | 本地数据库模式 |
|------|------------|--------------|
| **启动速度** | 慢 (~30s) | 快 (~5s) |
| **资源占用** | 高 (~1GB) | 低 (~200MB) |
| **数据持久化** | 需要配置 Volume | 自动持久化 |
| **数据库工具** | 需要端口映射 | 直接使用 |
| **调试便利性** | 一般 | 优秀 |
| **环境隔离** | 完全隔离 | 与系统共享 |
| **适用场景** | 生产部署测试 | 日常开发 |

## 📊 数据库架构

### PostgreSQL 数据库

```
quantmind
├── users                # 用户表
├── strategies           # 策略表
├── backtest_tasks       # 回测任务表
├── positions            # 持仓表
├── orders               # 订单表
└── stock_info           # 股票信息表
```

### Redis 数据库分配

```
DB 0: 通用缓存
DB 1: 用户认证 (Session, Token)
DB 2: 交易数据 (实时持仓、订单)
DB 3: 市场数据 (行情缓存)
DB 4: 回测结果 (临时结果)
DB 5: 其他缓存
```

## 🐛 故障排查

### PostgreSQL 无法启动

```bash
# 检查服务状态
brew services list

# 查看日志
tail -f /opt/homebrew/var/log/postgr<EMAIL_ADDRESS>

# 重启服务
brew services restart postgresql@15
```

### Redis 无法启动

```bash
# 检查进程
ps aux | grep redis

# 查看日志
tail -f /tmp/redis-quantmind.log

# 杀掉旧进程
pkill redis-server

# 重新启动
redis-server ~/.redis/redis-quantmind.conf
```

### 数据库连接失败

```bash
# 检查连接
psql -U quantmind -d quantmind -c "SELECT 1"

# 检查 .env 配置
cat .env | grep DB_

# 测试 Redis
redis-cli ping
```

### 端口被占用

```bash
# 检查 PostgreSQL 端口
lsof -i :5432

# 检查 Redis 端口
lsof -i :6379

# 杀掉占用进程
kill -9 <PID>
```

## 🔄 切换到 Docker 模式

如果需要切换回 Docker 模式：

```bash
# 1. 停止本地数据库
bash scripts/stop-local-db.sh

# 2. 使用 Docker 配置
cp .env.dev.example .env

# 3. 启动 Docker 容器
docker compose up -d db redis

# 4. 启动后端服务
make dev
```

## 📝 最佳实践

1. **开发环境隔离**
   - 使用独立的数据库用户和密码
   - 不要在本地数据库存储生产数据

2. **定期备份**
   - 每天备份开发数据库
   - 使用 git 管理数据库迁移脚本

3. **数据库版本管理**
   - 使用 Alembic 或类似工具管理数据库变更
   - 所有表结构变更都要有迁移脚本

4. **性能优化**
   - 定期 VACUUM 数据库
   - 监控慢查询
   - 合理使用索引

5. **安全性**
   - 不要在 .env 中使用生产密码
   - 定期更新数据库密码
   - 限制数据库远程访问

## 🔗 相关资源

- [PostgreSQL 官方文档](https://www.postgresql.org/docs/)
- [Redis 官方文档](https://redis.io/docs/)
- [Homebrew](https://brew.sh/)

---

**提示**: 完全本地开发模式适合日常开发，但部署前请使用 Docker 模式进行测试！
