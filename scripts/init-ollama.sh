#!/bin/bash
set -e

echo "Ollama 서버 시작..."
ollama serve &
OLLAMA_PID=$!

echo "Ollama 서비스 시작 대기 중..."
until ollama list >/dev/null 2>&1; do
  echo "Ollama 서비스 준비 중... (재시도 중)"
  sleep 2
done

MODEL_NAME=${OLLAMA_MODEL:-llama2}
if ! ollama list | grep -q "$MODEL_NAME"; then
  ollama pull "$MODEL_NAME"
fi

echo "모델 준비 완료! 서버 재시작..."
kill "$OLLAMA_PID"
exec ollama serve