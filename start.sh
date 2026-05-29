#!/bin/bash
# Interview Coach — 一键启动后端
# 用法: ./start.sh [--port PORT]

PORT=${2:-8001}

echo "================================"
echo "  Interview Coach - Backend"
echo "================================"

# 检测 Python 命令
PYTHON=""
for cmd in python3 python; do
    if command -v $cmd &> /dev/null; then
        PYTHON=$cmd
        break
    fi
done

if [ -z "$PYTHON" ]; then
    echo "❌ 未找到 Python"
    exit 1
fi

# 检测虚拟环境
VENV_DIR=""
for dir in venv .venv ../venv ../.venv; do
    if [ -f "$dir/bin/activate" ]; then
        VENV_DIR=$dir
        break
    fi
done

if [ -n "$VENV_DIR" ]; then
    echo "📦 激活虚拟环境: $VENV_DIR"
    source "$VENV_DIR/bin/activate"
fi

# 安装依赖
echo "📥 检查依赖..."
cd "$(dirname "$0")/server"
$PYTHON -m pip install -q -r requirements.txt 2>/dev/null

# 检查 API Key
if [ -z "$DEEPSEEK_API_KEY" ]; then
    echo "⚠️  未设置 DEEPSEEK_API_KEY"
    echo "   面试将使用模拟回复"
    echo "   设置: export DEEPSEEK_API_KEY='your-key'"
    echo ""
fi

echo "🚀 启动后端 (端口: $PORT)..."
echo "   API: http://127.0.0.1:$PORT"
echo "   健康检查: http://127.0.0.1:$PORT/health"
echo "================================"

$PYTHON -m uvicorn main:app --host 127.0.0.1 --port $PORT --reload
