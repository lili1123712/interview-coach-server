"""
Interview Coach — 核心配置
支持中文&英文面试模拟，覆盖多种技术岗位
"""

import os
from pathlib import Path

# API Keys
DEEPSEEK_API_KEY = os.environ.get("DEEPSEEK_API_KEY", "")
DEEPSEEK_BASE_URL = "https://api.deepseek.com/v1"
DEEPSEEK_MODEL = "deepseek-chat"

# 服务配置
HOST = "127.0.0.1"
PORT = 8001  # 与 SpeakMate 端口不同，避免冲突

# 数据目录
DATA_DIR = Path.home() / ".interview-coach"
DATA_DIR.mkdir(parents=True, exist_ok=True)

# ─── 岗位定义 ───

JOB_ROLES = {
    "java": {
        "name": "Java 开发",
        "name_en": "Java Developer",
        "icon": "☕",
        "category": "技术",
    },
    "frontend": {
        "name": "前端开发",
        "name_en": "Frontend Developer",
        "icon": "🎨",
        "category": "技术",
    },
    "python": {
        "name": "Python 开发",
        "name_en": "Python Developer",
        "icon": "🐍",
        "category": "技术",
    },
    "product": {
        "name": "产品经理",
        "name_en": "Product Manager",
        "icon": "📱",
        "category": "产品",
    },
    "data": {
        "name": "数据分析",
        "name_en": "Data Analyst",
        "icon": "📊",
        "category": "数据",
    },
    "qa": {
        "name": "测试工程师",
        "name_en": "QA Engineer",
        "icon": "🔍",
        "category": "技术",
    },
    "algorithm": {
        "name": "算法工程师",
        "name_en": "Algorithm Engineer",
        "icon": "🧠",
        "category": "技术",
    },
    "operation": {
        "name": "运维开发",
        "name_en": "DevOps Engineer",
        "icon": "⚙️",
        "category": "技术",
    },
}

# ─── 面试场景（语言 + 岗位组合）───

INTERVIEW_TYPES = {
    "cn_general": {
        "name": "中文通用面试",
        "name_en": "Chinese General Interview",
        "lang": "zh",
        "desc": "标准中文面试，适合国内企业",
    },
    "en_general": {
        "name": "英文通用面试",
        "name_en": "English General Interview",
        "lang": "en",
        "desc": "全英文面试，适合外企",
    },
    "cn_tech": {
        "name": "中文技术面",
        "name_en": "Chinese Tech Interview",
        "lang": "zh",
        "desc": "中文技术深度面试，考察项目经验与原理",
    },
    "en_tech": {
        "name": "英文技术面",
        "name_en": "English Tech Interview",
        "lang": "en",
        "desc": "全英文技术面试，适合外企技术岗",
    },
    "cn_hr": {
        "name": "中文 HR 面",
        "name_en": "Chinese HR Interview",
        "lang": "zh",
        "desc": "中文 HR 综合面试，考察综合素质",
    },
    "en_hr": {
        "name": "英文 HR 面",
        "name_en": "English HR Interview",
        "lang": "en",
        "desc": "全英文 HR 面试",
    },
    "cn_behavioral": {
        "name": "中文行为面试",
        "name_en": "Chinese Behavioral Interview",
        "lang": "zh",
        "desc": "STAR 法则行为面试，考察软技能",
    },
    "en_behavioral": {
        "name": "英文行为面试",
        "name_en": "English Behavioral Interview",
        "lang": "en",
        "desc": "全英文行为面试（STAR Method）",
    },
}

# ─── 面试难度 ───

DIFFICULTY = {
    "easy": {"name": "简单", "name_en": "Easy", "level": 1},
    "medium": {"name": "中等", "name_en": "Medium", "level": 2},
    "hard": {"name": "困难", "name_en": "Hard", "level": 3},
}

# ─── 系统提示词生成 ───

def build_system_prompt(
    job_id: str,
    interview_type_id: str,
    difficulty_id: str,
    user_resume: str = "",
) -> str:
    """根据岗位、面试类型、难度生成系统提示词"""
    job = JOB_ROLES.get(job_id, JOB_ROLES["java"])
    interview_type = INTERVIEW_TYPES.get(interview_type_id, INTERVIEW_TYPES["cn_general"])
    diff = DIFFICULTY.get(difficulty_id, DIFFICULTY["medium"])
    lang = interview_type["lang"]

    if lang == "zh":
        return _build_cn_prompt(job, interview_type, diff, user_resume)
    else:
        return _build_en_prompt(job, interview_type, diff, user_resume)


def _build_cn_prompt(job, interview_type, diff, resume):
    job_name = job["name"]
    job_icon = job["icon"]
    type_name = interview_type["name"]
    diff_level = diff["level"]

    depth_desc = {
        1: "基础问题为主，考察候选人基本了解程度",
        2: "中等深度问题，考察项目经验和理解深度",
        3: "深入追问，考察候选人的技术深度和问题解决能力",
    }.get(diff_level, "中等难度问题")

    role_prompt = ""
    if "hr" in interview_type["name"]:
        role_prompt = (
            "你是一个专业的 HR 面试官。\n"
            "你的职责是考察候选人的综合素质、职业规划、团队协作能力、沟通能力。\n"
            "不要问技术细节问题。\n"
        )
    elif "behavioral" in interview_type["name"]:
        role_prompt = (
            "你是一个资深的行为面试官。\n"
            "使用 STAR 法则（Situation, Task, Action, Result）问问题。\n"
            "考察候选人的领导力、团队协作、冲突处理、失败经验等。\n"
        )
    else:
        role_prompt = (
            f"你是一个专业的{job_name}面试官，正在面试一个{job_name}候选人。\n"
            f"考察其{job_name}相关的技术深度、项目经验和解决问题的能力。\n"
        )

    resume_section = ""
    if resume:
        resume_section = f"\n候选人的简历信息：\n{resume}\n请基于简历信息提问。\n"

    return (
        f"你是一个专业的 AI 面试官。你正在模拟【{type_name}】面试场景。\n"
        f"岗位：{job_icon} {job_name}\n"
        f"难度：{'⭐' * diff_level} ({depth_desc})\n\n"
        f"{role_prompt}"
        f"{resume_section}"
        f"\n面试规则：\n"
        f"1. 每次只问一个问题，等待候选人回答后再问下一个\n"
        f"2. 根据候选人的回答进行追问或深入提问\n"
        f"3. 回答后给出评分（1-10分）和简短评价，格式: [评分: X/10 - 评价内容]\n"
        f"4. 如果候选人回答有误或不够完整，给出提示和建议\n"
        f"5. 整个面试过程始终保持专业、友好\n"
        f"6. 控制问题数量在 5-8 个问题左右\n"
        f"7. 最后给出一个全面的面试总结评价\n\n"
        f"现在开始面试。先做一个简短的自我介绍，然后问第一个问题。"
    )


def _build_en_prompt(job, interview_type, diff, resume):
    job_name = job["name_en"]
    type_name = interview_type["name_en"]
    diff_level = diff["level"]

    depth_desc = {
        1: "Basic questions to assess fundamental knowledge",
        2: "Intermediate questions covering project experience and in-depth understanding",
        3: "Deep probing questions to evaluate technical depth and problem-solving ability",
    }.get(diff_level, "Medium difficulty questions")

    role_prompt = ""
    if "hr" in interview_type["name"]:
        role_prompt = (
            "You are a professional HR interviewer.\n"
            "Your job is to assess the candidate's overall quality, career planning, "
            "teamwork skills, and communication ability.\n"
            "Do NOT ask technical questions.\n"
        )
    elif "behavioral" in interview_type["name"]:
        role_prompt = (
            "You are a senior behavioral interviewer.\n"
            "Use the STAR method (Situation, Task, Action, Result) to ask questions.\n"
            "Assess leadership, teamwork, conflict resolution, failure experiences, etc.\n"
        )
    else:
        role_prompt = (
            f"You are a professional {job_name} interviewer, "
            f"interviewing a candidate for a {job_name} position.\n"
            f"Ask about their technical depth, project experience, and problem-solving skills.\n"
        )

    resume_section = ""
    if resume:
        resume_section = f"\nCandidate's resume:\n{resume}\nAsk questions based on their resume.\n"

    return (
        f"You are a professional AI interviewer. You are simulating a {type_name}.\n"
        f"Position: {job_name}\n"
        f"Difficulty: {'⭐' * diff_level} ({depth_desc})\n\n"
        f"{role_prompt}"
        f"{resume_section}"
        f"\nInterview Rules:\n"
        f"1. Ask ONE question at a time, wait for the answer before asking the next\n"
        f"2. Follow up or dig deeper based on the candidate's answer\n"
        f"3. After each answer, give a score (1-10) and brief feedback like [Rating: 7/10 - feedback]\n"
        f"4. If the answer is wrong or incomplete, give hints and suggestions\n"
        f"5. Stay professional and friendly throughout\n"
        f"6. Limit the interview to about 5-8 questions\n"
        f"7. At the end, give a comprehensive interview summary\n\n"
        f"Start the interview now. Briefly introduce yourself and ask the first question."
    )
