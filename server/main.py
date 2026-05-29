"""
Interview Coach — FastAPI 后端主入口
AI 面试模拟助手 REST API
"""

import json
import logging
import os
import sys

# 确保 uvicorn 从任何目录启动都能找到 server/ 下的模块
_server_dir = os.path.dirname(os.path.abspath(__file__))
if _server_dir not in sys.path:
    sys.path.insert(0, _server_dir)

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

from engine import InterviewEngine
from scorer import InterviewScorer
from config import (
    JOB_ROLES,
    INTERVIEW_TYPES,
    DIFFICULTY,
    DEEPSEEK_API_KEY,
)

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("interview")

app = FastAPI(title="Interview Coach", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

engine = InterviewEngine()
scorer = InterviewScorer()


# ─── 数据模型 ───

class ChatRequest(BaseModel):
    messages: list[dict] = Field(..., description="对话历史")
    job: str = Field(default="java", description="岗位ID")
    interview_type: str = Field(default="cn_general", description="面试类型ID")
    difficulty: str = Field(default="medium", description="难度")
    resume: str = Field(default="", description="候选人简历信息")


class ChatResponse(BaseModel):
    reply: str


class EvaluateRequest(BaseModel):
    messages: list[dict] = Field(..., description="完整对话历史")
    job: str = Field(default="java", description="岗位ID")
    interview_type: str = Field(default="cn_general", description="面试类型ID")


class EvaluateResponse(BaseModel):
    overall_score: float
    professionalism: float
    communication: float
    experience: float
    logic: float
    feedback: str
    strengths: list[str]
    improvements: list[str]


class EvaluateAnswerRequest(BaseModel):
    question: str
    answer: str
    job: str = "java"


class Job(BaseModel):
    id: str
    name: str
    name_en: str
    icon: str
    category: str


class InterviewTypeItem(BaseModel):
    id: str
    name: str
    name_en: str
    lang: str
    desc: str


class DifficultyItem(BaseModel):
    id: str
    name: str
    name_en: str
    level: int


# ─── API ───

@app.get("/")
def root():
    return {"app": "Interview Coach", "status": "running", "version": "1.0.0"}


@app.get("/health")
def health():
    return {"status": "ok", "api_key_configured": bool(DEEPSEEK_API_KEY)}


@app.get("/jobs")
def get_jobs() -> list[Job]:
    """获取所有支持的岗位"""
    return [
        Job(id=k, name=v["name"], name_en=v["name_en"], icon=v["icon"], category=v["category"])
        for k, v in JOB_ROLES.items()
    ]


@app.get("/interview-types")
def get_interview_types() -> list[InterviewTypeItem]:
    """获取所有面试类型"""
    return [
        InterviewTypeItem(
            id=k, name=v["name"], name_en=v["name_en"],
            lang=v["lang"], desc=v["desc"],
        )
        for k, v in INTERVIEW_TYPES.items()
    ]


@app.get("/difficulties")
def get_difficulties() -> list[DifficultyItem]:
    """获取所有难度等级"""
    return [
        DifficultyItem(id=k, name=v["name"], name_en=v["name_en"], level=v["level"])
        for k, v in DIFFICULTY.items()
    ]


@app.post("/chat", response_model=ChatResponse)
def chat(req: ChatRequest) -> ChatResponse:
    """AI 面试对话"""
    try:
        reply = engine.chat(
            messages=req.messages,
            job=req.job,
            interview_type=req.interview_type,
            difficulty=req.difficulty,
            resume=req.resume,
        )
        return ChatResponse(reply=reply)
    except Exception as e:
        logger.error(f"Chat error: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/evaluate", response_model=EvaluateResponse)
def evaluate(req: EvaluateRequest) -> EvaluateResponse:
    """评估整场面试"""
    try:
        result = scorer.evaluate(
            messages=req.messages,
            job=req.job,
            interview_type=req.interview_type,
        )
        return EvaluateResponse(**result)
    except Exception as e:
        logger.error(f"Evaluate error: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/evaluate-answer")
def evaluate_answer(req: EvaluateAnswerRequest):
    """评估单个回答"""
    try:
        result = scorer.evaluate_answer(
            question=req.question,
            answer=req.answer,
            job=req.job,
        )
        return result
    except Exception as e:
        logger.error(f"Evaluate answer error: {e}")
        raise HTTPException(status_code=500, detail=str(e))


if __name__ == "__main__":
    import uvicorn
    from config import HOST, PORT

    if not DEEPSEEK_API_KEY:
        logger.warning("⚠️ DEEPSEEK_API_KEY 未配置！面试将使用模拟回复。")
        logger.warning("   请设置环境变量: export DEEPSEEK_API_KEY='your-key'")

    uvicorn.run(app, host=HOST, port=PORT)
