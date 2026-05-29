"""
Interview Coach — 面试评分系统
对整场面试进行全面评估
"""

import json
import logging
import re

import httpx

from config import DEEPSEEK_API_KEY, DEEPSEEK_BASE_URL, DEEPSEEK_MODEL

logger = logging.getLogger("interview.scorer")


class InterviewScorer:
    """面试评估器"""

    def __init__(self):
        self._client = httpx.Client(timeout=60)

    def evaluate(
        self,
        messages: list[dict],
        job: str = "java",
        interview_type: str = "cn_general",
    ) -> dict:
        """评估整个面试对话，返回评分结果"""
        # 提取对话内容
        conversation_text = self._format_conversation(messages)
        lang = "中文" if "cn" in interview_type else "English"

        prompt = f"""You are an expert interview coach. Evaluate the following {lang} interview conversation for a {job} position.

Return ONLY a JSON object with the following fields:
- overall_score: float (0-100) — 综合面试表现
- professionalism: float (0-100) — 专业能力深度
- communication: float (0-100) — 沟通表达能力
- experience: float (0-100) — 项目经验描述质量
- logic: float (0-100) — 逻辑思维能力
- feedback: str — 总体评价（200字以内）
- strengths: list[str] — 优点列表（3-5条）
- improvements: list[str] — 改进建议列表（3-5条）

INTERVIEW CONVERSATION:
{conversation_text}
"""

        if DEEPSEEK_API_KEY == "":
            return self._mock_evaluate()

        try:
            resp = self._client.post(
                f"{DEEPSEEK_BASE_URL}/chat/completions",
                headers={
                    "Authorization": f"Bearer {DEEPSEEK_API_KEY}",
                    "Content-Type": "application/json",
                },
                json={
                    "model": DEEPSEEK_MODEL,
                    "messages": [
                        {"role": "system", "content": "You are an expert interview coach. Return ONLY valid JSON."},
                        {"role": "user", "content": prompt},
                    ],
                    "temperature": 0.3,
                    "max_tokens": 1500,
                    "stream": False,
                },
            )
            resp.raise_for_status()
            data = resp.json()
            content = data["choices"][0]["message"]["content"]
            return self._parse_json(content)

        except Exception as e:
            logger.error(f"Evaluate error: {e}")
            return self._mock_evaluate()

    def _format_conversation(self, messages: list[dict]) -> str:
        """格式化对话记录"""
        lines = []
        for m in messages:
            role = "面试官" if m["role"] == "assistant" else "候选人"
            lines.append(f"{role}: {m['content']}")
        return "\n".join(lines)

    def _parse_json(self, text: str) -> dict:
        """解析 JSON（带降级策略）"""
        # 尝试提取 JSON 代码块
        match = re.search(r'```(?:json)?\s*([\s\S]*?)```', text)
        if match:
            text = match.group(1)

        try:
            return json.loads(text)
        except json.JSONDecodeError:
            pass

        # 尝试找第一个 { 到最后一个 }
        start = text.find('{')
        end = text.rfind('}')
        if start != -1 and end != -1:
            try:
                return json.loads(text[start:end + 1])
            except json.JSONDecodeError:
                pass

        return self._mock_evaluate()

    def _mock_evaluate(self) -> dict:
        """Mock 评分结果"""
        return {
            "overall_score": 75.0,
            "professionalism": 70.0,
            "communication": 80.0,
            "experience": 72.0,
            "logic": 78.0,
            "feedback": "整体表现良好。候选人展示了扎实的专业基础和良好的沟通能力。"
                        "项目经验描述较有结构，但在技术深度方面还有提升空间。"
                        "建议在回答问题时多结合具体案例，展示解决问题的思路。",
            "strengths": [
                "沟通表达清晰，有条理",
                "专业基础扎实",
                "学习能力较强",
            ],
            "improvements": [
                "技术深度可以进一步加强",
                "回答问题时可更多结合具体项目经验",
                "准备一些 STAR 法则的案例",
            ],
        }

    def evaluate_answer(
        self,
        question: str,
        answer: str,
        job: str = "java",
    ) -> dict:
        """对单个回答进行即时评分"""
        prompt = f"""Evaluate this interview answer for a {job} position.

Question: {question}
Answer: {answer}

Return ONLY JSON:
{{
  "score": float (0-10),
  "feedback": str (brief feedback in Chinese or English),
  "suggestion": str (how to improve),
  "key_points": list[str] (what was good)
}}"""

        if DEEPSEEK_API_KEY == "":
            return {
                "score": 7.0,
                "feedback": "回答基本到位，可以更具体一些。",
                "suggestion": "建议加入具体的项目案例来支撑你的观点。",
                "key_points": ["思路清晰", "表达流畅"],
            }

        try:
            resp = self._client.post(
                f"{DEEPSEEK_BASE_URL}/chat/completions",
                headers={
                    "Authorization": f"Bearer {DEEPSEEK_API_KEY}",
                    "Content-Type": "application/json",
                },
                json={
                    "model": DEEPSEEK_MODEL,
                    "messages": [
                        {"role": "system", "content": "Return ONLY valid JSON."},
                        {"role": "user", "content": prompt},
                    ],
                    "temperature": 0.3,
                    "max_tokens": 500,
                },
            )
            resp.raise_for_status()
            data = resp.json()
            return self._parse_json(data["choices"][0]["message"]["content"])
        except Exception as e:
            logger.error(f"Answer eval error: {e}")
            return {"score": 7.0, "feedback": "回答基本到位。", "suggestion": "加油！", "key_points": []}
