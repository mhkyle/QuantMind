"""Ollama 集成测试"""

import os
import pytest
import requests
from unittest.mock import Mock, patch

# 测试前检查 Ollama 是否可用
OLLAMA_AVAILABLE = False
try:
    response = requests.get("http://localhost:11434/api/tags", timeout=2)
    OLLAMA_AVAILABLE = response.status_code == 200
except Exception:
    pass


@pytest.mark.skipif(not OLLAMA_AVAILABLE, reason="Ollama service not available")
class TestOllamaIntegration:
    """Ollama 集成测试（需要 Ollama 服务运行）"""

    def test_ollama_provider_registered(self):
        """测试 Ollama 提供商已注册"""
        from ..provider_registry import REGISTRY

        assert "ollama" in REGISTRY
        assert callable(REGISTRY["ollama"])

    def test_ollama_llm_initialization(self):
        """测试 OllamaLLM 初始化"""
        from ..llm.ollama import OllamaLLM

        llm = OllamaLLM()
        assert llm.base_url == "http://localhost:11434"
        assert llm.model == os.getenv("OLLAMA_MODEL", "qwen2.5:latest")
        assert llm.endpoint == "http://localhost:11434/api/chat"

    def test_ollama_provider_initialization(self):
        """测试 OllamaProvider 初始化"""
        from ..llm.ollama import OllamaProvider

        provider = OllamaProvider()
        assert provider.name == "ollama"
        assert provider.base_url == "http://localhost:11434"
        assert provider.model == os.getenv("OLLAMA_MODEL", "qwen2.5:latest")

    @pytest.mark.asyncio
    async def test_ollama_chat_basic(self):
        """测试 Ollama 基础聊天功能"""
        from ..llm.ollama import OllamaProvider

        provider = OllamaProvider()
        messages = [
            {"role": "user", "content": "请说 'Hello World'，不要其他内容"}
        ]

        try:
            result = await provider.chat(messages, max_tokens=50)
            assert result is not None
            assert "content" in result
        except Exception as e:
            pytest.fail(f"Ollama chat failed: {e}")

    def test_resilient_router_includes_ollama(self):
        """测试弹性路由器包含 Ollama"""
        from ..services.llm_resilience import ResilientLLMRouter

        router = ResilientLLMRouter()
        assert "ollama" in router._provider_factories

    def test_provider_registry_default_is_ollama(self):
        """测试默认提供商是 Ollama（本地开发）"""
        from ..provider_registry import get_provider_name

        # 在没有环境变量时，默认应该是 ollama
        with patch.dict(os.environ, {}, clear=True):
            assert get_provider_name() == "ollama"


class TestOllamaConfiguration:
    """Ollama 配置测试（不需要 Ollama 服务）"""

    def test_config_validation_skips_api_key_for_ollama(self):
        """测试 Ollama 模式不需要 API Key"""
        from ..ai_strategy_config import validate_required_config, AIStrategyConfig

        # Mock config with Ollama provider
        with patch.dict(
            os.environ,
            {
                "LLM_PROVIDER": "ollama",
                "DATABASE_URL": "postgresql://user:pass@localhost/db",
            },
        ):
            config = AIStrategyConfig()

            # Should not raise even without LLM_API_KEY
            try:
                validate_required_config(config)
            except ValueError as e:
                if "LLM_API_KEY" in str(e):
                    pytest.fail("Ollama should not require LLM_API_KEY")

    def test_config_validation_requires_api_key_for_qwen(self):
        """测试 Qwen 模式需要 API Key"""
        from ..ai_strategy_config import validate_required_config, AIStrategyConfig

        with patch.dict(
            os.environ,
            {
                "LLM_PROVIDER": "qwen",
                "DATABASE_URL": "postgresql://user:pass@localhost/db",
            },
        ):
            config = AIStrategyConfig()

            with pytest.raises(ValueError, match="LLM_API_KEY"):
                validate_required_config(config)

    def test_ollama_custom_base_url(self):
        """测试自定义 Ollama 服务地址"""
        from ..llm.ollama import OllamaLLM

        custom_url = "http://192.168.1.100:11434"
        with patch.dict(os.environ, {"OLLAMA_BASE_URL": custom_url}):
            llm = OllamaLLM()
            assert llm.base_url == custom_url
            assert llm.endpoint == f"{custom_url}/api/chat"

    def test_ollama_custom_model(self):
        """测试自定义 Ollama 模型"""
        from ..llm.ollama import OllamaLLM

        custom_model = "qwen2.5-coder:latest"
        with patch.dict(os.environ, {"OLLAMA_MODEL": custom_model}):
            llm = OllamaLLM()
            assert llm.model == custom_model

    def test_fallback_order_ollama_first(self):
        """测试 Ollama 优先的回退顺序"""
        from ..services.llm_resilience import ResilientLLMRouter

        with patch.dict(os.environ, {"LLM_PROVIDER": "ollama"}):
            router = ResilientLLMRouter()
            order = router._provider_order()
            assert order[0] == "ollama"
            assert "qwen" in order
            assert "deepseek" in order


@pytest.mark.skipif(OLLAMA_AVAILABLE, reason="Testing error handling when Ollama unavailable")
class TestOllamaErrorHandling:
    """Ollama 错误处理测试（Ollama 服务不可用时）"""

    @pytest.mark.asyncio
    async def test_connection_error_message(self):
        """测试连接错误时的提示信息"""
        from ..llm.ollama import OllamaProvider

        provider = OllamaProvider()
        messages = [{"role": "user", "content": "test"}]

        with pytest.raises(RuntimeError, match="无法连接到 Ollama 服务"):
            await provider.chat(messages)

    def test_generate_code_connection_error(self):
        """测试代码生成时的连接错误"""
        from ..llm.ollama import OllamaLLM

        llm = OllamaLLM()

        with pytest.raises(RuntimeError, match="无法连接到 Ollama 服务|Ollama request failed"):
            llm.generate_code("print('hello')", mode="simple")


if __name__ == "__main__":
    pytest.main([__file__, "-v", "-s"])
