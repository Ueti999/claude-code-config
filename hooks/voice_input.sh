#!/bin/bash
# Toggle-style voice input via OpenAI Whisper.
# 1st invocation: start recording (background, detached).
# 2nd invocation: stop recording, transcribe, type into focused window.
# Forces English transcription (language=en).

PIDFILE=/tmp/claude_voice_input.pid
WAVFILE=/tmp/claude_voice_input.wav

# API キー読み込み
if [ -f ~/.claude/hooks/tts.env ]; then
  source ~/.claude/hooks/tts.env
fi

if [ -z "$OPENAI_API_KEY" ]; then
  notify-send "Voice input" "OPENAI_API_KEY not set" -u critical
  exit 1
fi

# ========== 既存の録音プロセスがあるかチェック ==========
if [ -f "$PIDFILE" ]; then
  PID=$(cat "$PIDFILE")

  if kill -0 "$PID" 2>/dev/null; then
    # ===== STOP & TRANSCRIBE =====
    rm -f "$PIDFILE"

    # SIGINT で arecord を停止 (WAV ヘッダが正しく書かれる)
    kill -INT "$PID" 2>/dev/null

    # arecord 終了待ち (最大 1 秒)
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      kill -0 "$PID" 2>/dev/null || break
      sleep 0.1
    done

    if [ ! -s "$WAVFILE" ]; then
      notify-send "Voice input" "No audio captured" -u critical
      rm -f "$WAVFILE"
      exit 1
    fi

    notify-send "Voice input" "Transcribing..." -t 1500

    # OpenAI Whisper API (英語固定)
    RESPONSE=$(curl -sS https://api.openai.com/v1/audio/transcriptions \
      -H "Authorization: Bearer $OPENAI_API_KEY" \
      -F file=@"$WAVFILE" \
      -F model=whisper-1 \
      -F language=en)

    rm -f "$WAVFILE"

    TEXT=$(echo "$RESPONSE" | jq -r '.text // empty')

    if [ -z "$TEXT" ]; then
      ERR=$(echo "$RESPONSE" | jq -r '.error.message // "unknown error"')
      notify-send "Voice input" "Transcription failed: $ERR" -u critical
      exit 1
    fi

    # フォーカス中のウィンドウへ入力
    if command -v xdotool >/dev/null; then
      xdotool type --delay 0 -- "$TEXT"
    else
      printf '%s' "$TEXT" | xclip -selection clipboard
      notify-send "Voice input" "Copied to clipboard"
    fi

    exit 0
  fi

  # PIDFILE が残っているがプロセスは死んでいる → 古いゴミ、掃除して新規録音へ
  rm -f "$PIDFILE" "$WAVFILE"
fi

# ========== START RECORDING ==========
# setsid + 全 fd を /dev/null へ → 親スクリプト終了後も生存
setsid arecord -q -f cd -t wav "$WAVFILE" </dev/null >/dev/null 2>&1 &
RECORD_PID=$!
echo "$RECORD_PID" > "$PIDFILE"
disown 2>/dev/null

notify-send "🎙 Voice input" "Recording... (press Super+V to stop)" -t 2000
