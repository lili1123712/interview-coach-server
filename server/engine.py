"""
Interview Coach — AI 面试对话引擎
调用 DeepSeek API 进行面试对话
"""

import json
import logging

import httpx

from config import DEEPSEEK_API_KEY, DEEPSEEK_BASE_URL, DEEPSEEK_MODEL, build_system_prompt

logger = logging.getLogger("interview.engine")


class InterviewEngine:
    """AI 面试引擎"""

    def __init__(self):
        self._client = httpx.Client(timeout=90)

    def chat(
        self,
        messages: list[dict],
        job: str = "java",
        interview_type: str = "cn_general",
        difficulty: str = "medium",
        resume: str = "",
    ) -> str:
        """发送面试对话"""
        system_prompt = build_system_prompt(job, interview_type, difficulty, resume)

        payload = {
            "model": DEEPSEEK_MODEL,
            "messages": [
                {"role": "system", "content": system_prompt},
                *messages,
            ],
            "temperature": 0.7,
            "max_tokens": 800,
            "stream": False,
        }

        if DEEPSEEK_API_KEY == "":
            # Mock 模式 — 返回示例回复
            return _mock_reply(job, len(messages))

        try:
            resp = self._client.post(
                f"{DEEPSEEK_BASE_URL}/chat/completions",
                headers={
                    "Authorization": f"Bearer {DEEPSEEK_API_KEY}",
                    "Content-Type": "application/json",
                },
                json=payload,
            )
            resp.raise_for_status()
            data = resp.json()
            reply = data["choices"][0]["message"]["content"]
            return reply.strip()

        except httpx.HTTPStatusError as e:
            logger.error(f"API error: {e.response.status_code} - {e.response.text[:200]}")
            raise
        except Exception as e:
            logger.error(f"Engine error: {e}")
            raise


def _mock_reply(job: str, msg_count: int) -> str:
    """无 API Key 时的模拟回复"""
    if msg_count <= 1:
        return (
            "你好！我是你的 AI 面试官。今天我们来模拟一场面试。\n"
            "请先做一个简短的自我介绍吧。"
        )
    if msg_count <= 3:
        return (
            "很好的自我介绍。那么我想问一下，你为什么对我们公司这个职位感兴趣？\n"
            "[评分: -/10]"
        )
    if msg_count <= 5:
        return (
            "思路不错。那我们来聊聊技术方面的问题：\n"
            "请描述一下你最近参与的一个项目，你在其中扮演什么角色，遇到了什么挑战？\n"
            "[评分: -/10]"
        )
    if msg_count <= 7:
        return (
            "很好的分享。我想问一个关于团队协作的问题：\n"
            "如果你和同事在产品方案上有分歧，你会怎么处理？\n"
            "[评分: -/10]"
        )
    if msg_count <= 9:
        return (
            "谢谢你的回答。最后一个问题：\n"
            "你未来 3-5 年的职业规划是什么？\n"
            "[评分: -/10]"
        )
    return (
        "好的，我们的面试到此结束。感谢你的时间！\n\n"
        "总结一下整体表现：\n"
        "1. 自我介绍清晰，重点突出\n"
        "2. 项目经验描述有结构\n"
        "3. 团队协作意识不错\n\n"
        "建议在回答技术问题时更具体一些，结合代码示例会更有说服力。\n"
        "祝你在真实面试中表现出色！"
    )
