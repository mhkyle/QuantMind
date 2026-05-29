"""
Ollama LLM Provider - 本地大模型服务

支持通过本地 Ollama 运行的各种开源模型（如 qwen, llama, deepseek 等）
"""

from __future__ import annotations

import os
from typing import TYPE_CHECKING, Any

import requests

if TYPE_CHECKING:
  from ..models import StrategyConversionRequest, StrategyConversionResponse

from ..models import StrategyGenerationRequest, StrategyGenerationResult
from .base import BaseLLMProvider, normalize_name


class OllamaLLM:
  """Ollama LLM - 本地大模型客户端"""

  def __init__(self, api_key: str | None = None):
    from ..ai_strategy_config import get_config as _gc

    ai_strategy_config = _gc()

    self._config = ai_strategy_config

    # Ollama 本地服务默认地址
    self.base_url = os.getenv("OLLAMA_BASE_URL", "http://localhost:11434").rstrip("/")
    self.endpoint = f"{self.base_url}/api/chat"

    # 模型配置 - 默认使用 qwen3.5
    self.model = os.getenv("OLLAMA_MODEL", "qwen3.5:latest")

    # 生成参数
    self.max_tokens = self._config.LLM_MAX_TOKENS
    self.temperature = self._config.LLM_TEMPERATURE

  def generate_code(self, prompt: str, mode: str = "simple") -> tuple[str, dict[str, Any]]:
    """使用 Ollama 生成代码"""
    payload = {
      "model": self.model,
      "messages": [
        {
          "role": "system",
          "content": "You are an expert AI coding assistant specialized in quantitative trading strategies. Generate clean, efficient Python code.",
        },
        {"role": "user", "content": prompt},
      ],
      "stream": False,
      "options": {
        "temperature": self.temperature,
        "num_predict": self.max_tokens,
      },
    }

    try:
      r = requests.post(self.endpoint, json=payload, timeout=180)
      r.raise_for_status()
      data = r.json()

      # Ollama 返回格式
      content = (data.get("message") or {}).get("content") or ""

      meta = {
        "model_used": data.get("model", self.model),
        "total_duration": data.get("total_duration"),
        "load_duration": data.get("load_duration"),
        "prompt_eval_count": data.get("prompt_eval_count"),
        "eval_count": data.get("eval_count"),
      }
      return content, meta
    except requests.exceptions.ConnectionError:
      raise RuntimeError(
        f"无法连接到 Ollama 服务 ({self.base_url})。请确保 Ollama 正在运行。"
      )
    except Exception as e:
      raise RuntimeError(f"Ollama request failed: {e}")


class OllamaProvider(BaseLLMProvider):
  """Ollama LLM Provider - 本地大模型"""

  name: str = "ollama"

  def __init__(self):
    # Ollama 本地服务地址
    self.base_url = os.getenv("OLLAMA_BASE_URL", "http://localhost:11434").rstrip("/")
    self.endpoint = f"{self.base_url}/api/chat"

    # 模型配置
    self.model = os.getenv("OLLAMA_MODEL", "qwen3.5:latest")

  async def generate(self, req: StrategyGenerationRequest) -> StrategyGenerationResult:
    """使用 Ollama 生成策略代码"""

    strategy_name = normalize_name(req.description)

    # 构建提示词
    prompt = self._build_prompt(req)

    try:
      # 调用 Ollama API
      payload = {
        "model": self.model,
        "messages": [
          {
            "role": "system",
            "content": "你是一个量化交易策略专家，擅长生成高质量的Python策略代码。",
          },
          {"role": "user", "content": prompt},
        ],
        "stream": False,
        "options": {
          "temperature": 0.3,
          "num_predict": 4000,
        },
      }

      import asyncio

      def _call_api():
        r = requests.post(self.endpoint, json=payload, timeout=180)
        r.raise_for_status()
        return r.json()

      data = await asyncio.to_thread(_call_api)

      # Ollama 返回格式
      content = (data.get("message") or {}).get("content") or ""

      # 解析代码
      code = self._extract_code(content)

      return StrategyGenerationResult(
        strategy_name=strategy_name,
        rationale=f"使用 Ollama {self.model} 生成的策略",
        artifacts=[
          {
            "filename": f"{strategy_name}.py",
            "language": "python",
            "code": code,
          }
        ],
        metadata={
          "factors": ["Ollama生成"],
          "risk_controls": [],
          "assumptions": ["使用Ollama本地模型生成"],
          "notes": f"model={self.model}",
        },
        provider="ollama",
      )

    except requests.exceptions.ConnectionError:
      raise RuntimeError(
        f"无法连接到 Ollama 服务 ({self.base_url})。请确保 Ollama 正在运行。"
      )
    except Exception as e:
      raise RuntimeError(f"Ollama API调用失败: {str(e)}")

  async def chat(self, messages: list, **kwargs) -> Any:
    """通用聊天接口"""
    try:
      payload = {
        "model": self.model,
        "messages": messages,
        "stream": False,
        "options": {
          "temperature": kwargs.get("temperature", 0.3),
          "num_predict": kwargs.get("max_tokens", 4000),
        },
      }

      import asyncio

      def _call_api():
        r = requests.post(self.endpoint, json=payload, timeout=180)
        r.raise_for_status()
        return r.json()

      data = await asyncio.to_thread(_call_api)
      return data.get("message") or {}
    except requests.exceptions.ConnectionError:
      raise RuntimeError(
        f"无法连接到 Ollama 服务 ({self.base_url})。请确保 Ollama 正在运行。"
      )
    except Exception as e:
      raise RuntimeError(f"Ollama聊天失败: {str(e)}")

  async def convert(self, req: StrategyConversionRequest) -> StrategyConversionResponse:
    """转换第三方策略到Qlib格式"""
    from ..generators.qlib_strategy_generator import QlibStrategyCodeGenerator

    try:
      generator = QlibStrategyCodeGenerator(self)
      result = await generator.convert_strategy(
        source_code=req.source_code,
        source_platform=req.source_platform,
        user_requirements=req.user_requirements,
      )

      from ..models import StrategyConversionResponse

      return StrategyConversionResponse(**result)
    except Exception as e:
      from ..models import StrategyConversionResponse

      return StrategyConversionResponse(
        success=False,
        converted_code=f"# 转换失败: {str(e)}",
        conversion_notes=[],
        warnings=[f"发生异常: {str(e)}"],
        suggestions=[],
        platform_differences=[],
        estimated_compatibility=0,
      )

  def _build_prompt(self, req: StrategyGenerationRequest) -> str:
    """构建提示词"""
    strategy_name = normalize_name(req.description)
    prompt = f"""请生成一个量化交易策略。

策略名称: {strategy_name}
策略描述: {req.description or "无描述"}
市场: {req.market}
风险等级: {req.risk_level}
时间周期: {req.timeframe}
初始资金: {req.initial_capital}
单次仓位%: {req.position_size}
最大持仓数: {req.max_positions}
止损%: {req.stop_loss}
止盈%: {req.take_profit}
回测周期: {req.backtest_period}
"""

    if req.symbols:
      prompt += f"\n股票池: {', '.join(req.symbols)}"
    if req.style:
      prompt += f"\n策略风格: {req.style}"
    if req.max_drawdown is not None:
      prompt += f"\n最大回撤%: {req.max_drawdown}"
    if req.commission_rate is not None:
      prompt += f"\n手续费率: {req.commission_rate}"
    if req.slippage is not None:
      prompt += f"\n滑点: {req.slippage}"
    if req.benchmark:
      prompt += f"\n基准指数: {req.benchmark}"

    prompt += """

请生成完整的Python策略代码，包括:
1. 策略类定义
2. 初始化方法
3. 技术指标计算
4. 信号生成逻辑
5. 仓位管理
6. 风险控制

代码要求:
- 使用 pandas, numpy, talib 等标准库
- 包含完整的文档字符串
- 符合 PEP 8 规范
- 包含错误处理
- 参数可配置

请用 ```python 代码块包裹代码。
"""
    return prompt

  def _extract_code(self, content: str) -> str:
    """从响应中提取代码"""
    # 尝试提取 ```python 代码块
    if "```python" in content:
      start = content.find("```python") + 9
      end = content.find("```", start)
      if end != -1:
        return content[start:end].strip()

    # 尝试提取 ``` 代码块
    if "```" in content:
      start = content.find("```") + 3
      end = content.find("```", start)
      if end != -1:
        return content[start:end].strip()

    # 如果没有代码块标记，返回全部内容
    return content.strip()
