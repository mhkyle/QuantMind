-- QuantMind 本地开发数据库初始化脚本
-- 创建必要的表结构和初始数据

-- 连接到 quantmind 数据库
\c quantmind

-- 设置时区
SET timezone = 'Asia/Shanghai';

-- 创建扩展
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- 用户和认证表
-- ============================================================================

-- 用户表
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    is_superuser BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 向后兼容：将旧版 users 表升级到当前 user_app 模型所需字段
ALTER TABLE users ADD COLUMN IF NOT EXISTS user_id VARCHAR(64);
ALTER TABLE users ADD COLUMN IF NOT EXISTS tenant_id VARCHAR(64);
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_number VARCHAR(32);
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_admin BOOLEAN DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_locked BOOLEAN DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS last_login_at TIMESTAMP WITH TIME ZONE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS last_login_ip VARCHAR(64);
ALTER TABLE users ADD COLUMN IF NOT EXISTS login_count INTEGER DEFAULT 0;
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_deleted BOOLEAN DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMP WITH TIME ZONE;

-- 回填关键字段，确保登录查询可用
UPDATE users
SET
    tenant_id = COALESCE(tenant_id, 'default'),
    user_id = COALESCE(NULLIF(user_id, ''), 'U' || LPAD(id::TEXT, 8, '0')),
    is_verified = COALESCE(is_verified, FALSE),
    is_admin = COALESCE(is_admin, is_superuser, FALSE),
    is_locked = COALESCE(is_locked, FALSE),
    login_count = COALESCE(login_count, 0),
    is_deleted = COALESCE(is_deleted, FALSE);

ALTER TABLE users ALTER COLUMN tenant_id SET NOT NULL;
ALTER TABLE users ALTER COLUMN user_id SET NOT NULL;

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_user_id ON users(user_id);
CREATE INDEX IF NOT EXISTS idx_users_tenant_id ON users(tenant_id);
CREATE INDEX IF NOT EXISTS idx_users_is_deleted ON users(is_deleted);
CREATE UNIQUE INDEX IF NOT EXISTS uq_users_user_id ON users(user_id);
CREATE UNIQUE INDEX IF NOT EXISTS uq_users_tenant_username ON users(tenant_id, username);
CREATE UNIQUE INDEX IF NOT EXISTS uq_users_tenant_email ON users(tenant_id, email);
CREATE UNIQUE INDEX IF NOT EXISTS uq_users_tenant_phone ON users(tenant_id, phone_number);

-- ============================================================================
-- RBAC 表（登录/鉴权依赖）
-- ============================================================================

CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(64) UNIQUE NOT NULL,
    code VARCHAR(64) UNIQUE NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    is_system BOOLEAN DEFAULT FALSE,
    priority INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE IF NOT EXISTS permissions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(128) UNIQUE NOT NULL,
    code VARCHAR(128) UNIQUE NOT NULL,
    resource VARCHAR(64) NOT NULL,
    action VARCHAR(32) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE IF NOT EXISTS user_roles (
    user_id VARCHAR(64) NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id)
);

CREATE TABLE IF NOT EXISTS role_permissions (
    role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    permission_id INTEGER NOT NULL REFERENCES permissions(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (role_id, permission_id)
);

CREATE INDEX IF NOT EXISTS idx_roles_code ON roles(code);
CREATE INDEX IF NOT EXISTS idx_permissions_code ON permissions(code);
CREATE INDEX IF NOT EXISTS idx_permissions_resource ON permissions(resource);
CREATE INDEX IF NOT EXISTS idx_user_roles_user_id ON user_roles(user_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_role_id ON user_roles(role_id);
CREATE INDEX IF NOT EXISTS idx_role_permissions_role_id ON role_permissions(role_id);
CREATE INDEX IF NOT EXISTS idx_role_permissions_permission_id ON role_permissions(permission_id);

-- ============================================================================
-- 策略表
-- ============================================================================

-- 策略表
CREATE TABLE IF NOT EXISTS strategies (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    strategy_type VARCHAR(50),
    code TEXT,
    parameters JSONB,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_strategies_user_id ON strategies(user_id);
CREATE INDEX IF NOT EXISTS idx_strategies_type ON strategies(strategy_type);

-- ============================================================================
-- 回测表
-- ============================================================================

-- 回测任务表
CREATE TABLE IF NOT EXISTS backtest_tasks (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    strategy_id INTEGER REFERENCES strategies(id) ON DELETE SET NULL,
    task_id VARCHAR(100) UNIQUE NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    start_date DATE,
    end_date DATE,
    initial_capital DECIMAL(20, 2),
    parameters JSONB,
    result JSONB,
    error_message TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_backtest_tasks_user_id ON backtest_tasks(user_id);
CREATE INDEX IF NOT EXISTS idx_backtest_tasks_task_id ON backtest_tasks(task_id);
CREATE INDEX IF NOT EXISTS idx_backtest_tasks_status ON backtest_tasks(status);

-- ============================================================================
-- 持仓和交易表
-- ============================================================================

-- 持仓表
CREATE TABLE IF NOT EXISTS positions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    symbol VARCHAR(20) NOT NULL,
    quantity DECIMAL(20, 8) NOT NULL,
    average_price DECIMAL(20, 4),
    current_price DECIMAL(20, 4),
    market_value DECIMAL(20, 2),
    profit_loss DECIMAL(20, 2),
    profit_loss_pct DECIMAL(10, 4),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_positions_user_id ON positions(user_id);
CREATE INDEX IF NOT EXISTS idx_positions_symbol ON positions(symbol);

-- 交易订单表
CREATE TABLE IF NOT EXISTS orders (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    order_id VARCHAR(100) UNIQUE NOT NULL,
    symbol VARCHAR(20) NOT NULL,
    order_type VARCHAR(20) NOT NULL,
    side VARCHAR(10) NOT NULL,
    quantity DECIMAL(20, 8) NOT NULL,
    price DECIMAL(20, 4),
    status VARCHAR(50) DEFAULT 'pending',
    filled_quantity DECIMAL(20, 8) DEFAULT 0,
    filled_price DECIMAL(20, 4),
    commission DECIMAL(20, 4) DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    filled_at TIMESTAMP WITH TIME ZONE
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_order_id ON orders(order_id);
CREATE INDEX IF NOT EXISTS idx_orders_symbol ON orders(symbol);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);

-- ============================================================================
-- 市场数据表（简化版）
-- ============================================================================

-- 股票基本信息
CREATE TABLE IF NOT EXISTS stock_info (
    symbol VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100),
    exchange VARCHAR(20),
    sector VARCHAR(50),
    industry VARCHAR(50),
    list_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_stock_info_exchange ON stock_info(exchange);

-- ============================================================================
-- 插入测试数据
-- ============================================================================

-- 插入测试用户（密码: admin123）
INSERT INTO users (
    user_id,
    tenant_id,
    username,
    email,
    password_hash,
    is_active,
    is_verified,
    is_admin,
    is_locked,
    login_count,
    is_deleted
)
VALUES
    (
        'U00000001',
        'default',
        'admin',
        'admin@quantmind.local',
        '$2b$12$Y/5tEyFpk/fA1CaNCT6zruCkHerwwFlQ7u.sLYLLaisPjaGY7Bz5.',
        TRUE,
        TRUE,
        TRUE,
        FALSE,
        0,
        FALSE
    ),
    (
        'U00000002',
        'default',
        'demo',
        'demo@quantmind.local',
        '$2b$12$Y/5tEyFpk/fA1CaNCT6zruCkHerwwFlQ7u.sLYLLaisPjaGY7Bz5.',
        TRUE,
        TRUE,
        FALSE,
        FALSE,
        0,
        FALSE
    )
ON CONFLICT (tenant_id, username) DO NOTHING;

-- 默认角色
INSERT INTO roles (name, code, description, is_active, is_system, priority)
VALUES
    ('管理员', 'admin', '系统管理员，拥有所有权限', TRUE, TRUE, 100),
    ('普通用户', 'user', '普通用户，基础权限', TRUE, TRUE, 10)
ON CONFLICT (code) DO NOTHING;

-- 为 default/admin 账号绑定管理员角色
INSERT INTO user_roles (user_id, role_id)
SELECT u.user_id, r.id
FROM users u
JOIN roles r ON r.code = 'admin'
WHERE u.tenant_id = 'default' AND u.username = 'admin'
ON CONFLICT (user_id, role_id) DO NOTHING;

-- 插入测试股票数据
INSERT INTO stock_info (symbol, name, exchange, sector, industry, list_date)
VALUES
    ('SH600036', '招商银行', 'SH', '金融', '银行', '2002-04-09'),
    ('SZ000001', '平安银行', 'SZ', '金融', '银行', '1991-04-03'),
    ('SH600519', '贵州茅台', 'SH', '消费', '白酒', '2001-08-27'),
    ('SZ000858', '五粮液', 'SZ', '消费', '白酒', '1998-04-27')
ON CONFLICT (symbol) DO NOTHING;

-- ============================================================================
-- 创建更新时间触发器函数
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 为所有表添加更新时间触发器
DO $$
DECLARE
    t text;
BEGIN
    FOR t IN
        SELECT table_name
        FROM information_schema.columns
        WHERE column_name = 'updated_at'
        AND table_schema = 'public'
    LOOP
        EXECUTE format('DROP TRIGGER IF EXISTS update_%I_updated_at ON %I', t, t);
        EXECUTE format('CREATE TRIGGER update_%I_updated_at
                       BEFORE UPDATE ON %I
                       FOR EACH ROW
                       EXECUTE FUNCTION update_updated_at_column()', t, t);
    END LOOP;
END;
$$ language 'plpgsql';

-- ============================================================================
-- 授权
-- ============================================================================

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO quantmind;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO quantmind;

-- ============================================================================
-- 完成
-- ============================================================================

\echo '✅ 数据库初始化完成！'
\echo ''
\echo '测试账户:'
\echo '  用户名: admin / demo'
\echo '  密码: admin123'
\echo ''
\echo '数据库信息:'
SELECT
    schemaname AS schema,
    tablename AS table_name,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
