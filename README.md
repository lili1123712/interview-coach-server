# Interview Coach — AI 面试模拟助手 🎯

一个面向求职者的 AI 面试模拟手机 App。支持**中文&英文面试**，覆盖多种技术岗位，AI 面试官实时评分 + 给出改进建议。

## 功能介绍

| 功能 | 说明 |
|------|------|
| 🎯 **多岗位支持** | Java、前端、Python、产品经理、数据分析、测试、算法、运维 |
| 🌐 **中英双语** | 中文面试 / 英文面试 / 技术面 / HR面 / 行为面试 |
| 📊 **AI 实时评分** | 每道题即时评分 + 完整面试报告 |
| 🎤 **语音输入** | 长按说话，自动转文字（中文/英文） |
| 🔊 **TTS 朗读** | AI 问题自动朗读（英文面试） |
| 📝 **简历定制** | 输入简历后 AI 针对性提问 |

## 支持的面试类型

- **中文通用面试** — 标准中文面试
- **英文通用面试** — 全英文面试（外企）
- **中文/英文技术面** — 技术深度考察
- **中文/英文 HR 面** — 综合素质评估
- **中文/英文行为面试** — STAR 法则行为面试

## 项目结构

```
interview-coach/
├── server/                  # Python 后端（FastAPI）
│   ├── main.py              # API 主入口
│   ├── engine.py            # AI 面试对话引擎
│   ├── scorer.py            # 评分系统
│   ├── config.py            # 岗位配置 + 提示词
│   └── requirements.txt     # Python 依赖
├── mobile/                  # Flutter 手机 App
│   └── lib/
│       ├── main.dart                    # 入口 + 主题
│       ├── models.dart                  # 数据模型
│       ├── api_service.dart             # API 通信层
│       ├── interview_provider.dart      # 状态管理
│       └── screens/
│           ├── setup_screen.dart        # 面试设置页
│           ├── interview_screen.dart    # 面试对话页
│           └── evaluate_screen.dart     # 评分结果页
├── start.sh                 # 一键启动后端
└── README.md
```

## 快速启动

### 1. 启动后端

```bash
# 设置 API Key（可选，不设置则用模拟回复）
export DEEPSEEK_API_KEY='your-key-here'

# 一键启动
cd interview-coach
bash start.sh

# 或手动启动
cd server
pip install -r requirements.txt
python main.py
```

后端运行在 `http://127.0.0.1:8001`

### 2. 启动 Flutter App

```bash
cd mobile
flutter pub get
flutter run        # 调试运行
flutter build apk --release  # 编译 APK
```

### 3. API 文档

| 端点 | 方法 | 说明 |
|------|------|------|
| `/` | GET | 服务信息 |
| `/health` | GET | 健康检查 |
| `/jobs` | GET | 岗位列表 |
| `/interview-types` | GET | 面试类型列表 |
| `/difficulties` | GET | 难度等级列表 |
| `/chat` | POST | 面试对话 |
| `/evaluate` | POST | 整场面试评估 |
| `/evaluate-answer` | POST | 单题评分 |

## 技术栈

- **后端**: Python FastAPI + httpx（调用 DeepSeek API）
- **前端**: Flutter (Dart) + Provider 状态管理
- **语音**: speech_to_text（输入）+ flutter_tts（朗读）
- **部署**: Railway（后端）/ App Store + 应用商店（App）

## 云部署

```bash
# 1. 创建 GitHub 仓库
# 2. 推送到 GitHub
cd interview-coach
git init && git add . && git commit -m "initial"
git remote add origin https://github.com/你的用户名/interview-coach-server.git
git push -u origin main

# 3. Railway 部署
# 在 https://railway.com 新建项目 → Deploy from GitHub
# 设置环境变量 DEEPSEEK_API_KEY
# 生成域名

# 4. 修改 Flutter 中的 API 地址
# mobile/lib/api_service.dart → 修改 _prodUrl
```

## 后续规划

- [ ] 面试历史记录（本地保存评分报告）
- [ ] 常见面试题题库
- [ ] 模拟面试录音回放
- [ ] 面试准备知识点
- [ ] 多语言支持拓展
