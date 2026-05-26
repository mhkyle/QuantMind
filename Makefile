# QuantMind Development Makefile
# 快捷命令集合（已对齐当前仓库结构）

SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: help setup verify check-services \
	infra infra-down infra-local infra-local-down infra-logs \
	dev dev-api dev-engine dev-trade dev-stream dev-celery \
	frontend-install frontend-dev frontend-web frontend-typecheck frontend-build \
	test test-unit test-integration test-int test-trade-long-short \
	lint format fix-admin clean

help:
	@echo "QuantMind Development Commands"
	@echo "=============================="
	@echo ""
	@echo "Setup:"
	@echo "  make setup               - 一键配置开发环境"
	@echo "  make verify              - 验证开发环境配置"
	@echo "  make check-services      - 检查服务状态"
	@echo ""
	@echo "Infrastructure:"
	@echo "  make infra               - 启动 Docker 基础设施 (db + redis)"
	@echo "  make infra-logs          - 查看基础设施日志"
	@echo "  make infra-down          - 停止并清理 Docker 容器"
	@echo "  make infra-local         - 启动本地数据库 (Homebrew)"
	@echo "  make infra-local-down    - 停止本地数据库"
	@echo ""
	@echo "Backend Development:"
	@echo "  make dev                 - 启动所有后端服务"
	@echo "  make dev-api             - 只启动 API 服务"
	@echo "  make dev-engine          - 只启动 Engine 服务"
	@echo "  make dev-trade           - 只启动 Trade 服务"
	@echo "  make dev-stream          - 只启动 Stream 服务"
	@echo "  make dev-celery          - 启动 Celery Worker"
	@echo ""
	@echo "Frontend Development:"
	@echo "  make frontend-install    - 安装前端依赖"
	@echo "  make frontend-dev        - 启动 Electron 开发模式"
	@echo "  make frontend-web        - 启动 Web 开发模式"
	@echo "  make frontend-typecheck  - 前端类型检查"
	@echo "  make frontend-build      - 构建前端产物"
	@echo ""
	@echo "Testing:"
	@echo "  make test                - 运行所有测试"
	@echo "  make test-unit           - 运行单元测试"
	@echo "  make test-integration    - 运行集成测试"
	@echo "  make test-trade-long-short - 运行 QMT 多空链路测试"
	@echo ""
	@echo "Code Quality:"
	@echo "  make lint                - 代码检查"
	@echo "  make format              - 代码格式化"
	@echo ""
	@echo "Database:"
	@echo "  make fix-admin           - 修复/创建默认 admin 账号"
	@echo ""
	@echo "Cleanup:"
	@echo "  make clean               - 清理临时文件"
	@echo ""

setup:
	@bash scripts/dev-setup.sh

verify:
	@bash scripts/verify-dev-setup.sh

check-services:
	@bash scripts/check-services.sh

infra:
	@docker compose up -d db redis

infra-logs:
	@docker compose logs -f db redis

infra-down:
	@docker compose down

infra-local:
	@bash scripts/start-local-db.sh

infra-local-down:
	@bash scripts/stop-local-db.sh

dev:
	@bash run_dev.sh

dev-api:
	@export PYTHONPATH=$$(pwd) && SERVICE_MODE=api python backend/main_oss.py

dev-engine:
	@export PYTHONPATH=$$(pwd) && SERVICE_MODE=engine python backend/main_oss.py

dev-trade:
	@export PYTHONPATH=$$(pwd) && SERVICE_MODE=trade python backend/main_oss.py

dev-stream:
	@export PYTHONPATH=$$(pwd) && SERVICE_MODE=stream python backend/main_oss.py

dev-celery:
	@export PYTHONPATH=$$(pwd) && celery -A backend.services.engine.qlib_app.celery_config:celery_app worker -Q $${QLIB_CELERY_QUEUE:-qlib_backtest_srv} --loglevel=info --concurrency=4

frontend-install:
	@npm install

frontend-dev:
	@npm run dev

frontend-web:
	@npm run dev:web

frontend-typecheck:
	@npm run typecheck

frontend-build:
	@npm run dashboard:build

test:
	@export PYTHONPATH=$$(pwd) && python backend/run_tests.py all

test-unit:
	@export PYTHONPATH=$$(pwd) && python backend/run_tests.py unit

test-integration:
	@export PYTHONPATH=$$(pwd) && python backend/run_tests.py integration

# backward-compatible alias
test-int: test-integration

test-trade-long-short:
	@export PYTHONPATH=$$(pwd) && python backend/run_tests.py trade-long-short

lint:
	@ruff check backend/

format:
	@ruff format backend/

fix-admin:
	@psql -U quantmind -d quantmind -f scripts/fix-default-admin.sql

clean:
	@echo "Cleaning temporary files..."
	@find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	@find . -type f -name "*.pyc" -delete 2>/dev/null || true
	@find . -type f -name "*.pyo" -delete 2>/dev/null || true
	@find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	@echo "Done"
