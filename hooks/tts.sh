#!/bin/bash
# Claude Code Stop hook → OpenAI TTS read-aloud

INPUT=$(cat)

# 無限ループ防止
STOP_ACTIVE=$(echo "$INPUT" | jq -r '.stop_hook_active // false')
if [ "$STOP_ACTIVE" = "true" ]; then
  exit 0
fi

# API キーは ~/.claude/hooks/tts.env から読み込む (chmod 600 推奨)
if [ -f ~/.claude/hooks/tts.env ]; then
  source ~/.claude/hooks/tts.env
fi

if [ -z "$OPENAI_API_KEY" ]; then
  echo "[tts.sh] OPENAI_API_KEY not set" >&2
  exit 0
fi

# 最後のメッセージを取得
MESSAGE=$(echo "$INPUT" | jq -r '.last_assistant_message // empty')
if [ -z "$MESSAGE" ]; then
  exit 0
fi

# 長すぎる場合は最初の500文字だけ読む
SHORT=$(echo "$MESSAGE" | head -c 500)

# JSON ペイロード生成 (jq でエスケープ)
PAYLOAD=$(jq -nc \
  --arg text "$SHORT" \
  '{model:"tts-1", voice:"nova", input:$text, response_format:"mp3"}')

# OpenAI TTS → ffplay で再生 (バックグラウンドで Stop hook をブロックしない)
{
  curl -sS https://api.openai.com/v1/audio/speech \
    -H "Authorization: Bearer $OPENAI_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD" \
  | ffplay -nodisp -autoexit -loglevel quiet -
} &

disown
exit 0
