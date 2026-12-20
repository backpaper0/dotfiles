#!/usr/bin/env bash
input=$(cat)

MODEL=$(echo "$input" | jq -r '.model.display_name')
COST=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
FIVE_H_PCT=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty' | cut -d. -f1)
SEVEN_D_PCT=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty' | cut -d. -f1)
FIVE_H_RESET_AT=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
SEVEN_D_RESET_AT=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

CYAN='\033[36m'; GREEN='\033[32m'; YELLOW='\033[33m'; RED='\033[31m'; RESET='\033[0m'

# 使用率(0-100)に応じて色を選ぶ
color_for_pct() {
  local p="$1"
  if [ "$p" -ge 90 ]; then echo "$RED"
  elif [ "$p" -ge 70 ]; then echo "$YELLOW"
  else echo "$GREEN"; fi
}

# 使用率(0-100)からミニバーを作る(色付き文字列を返す)
# 塗り部分は背景色付きスペースで描き、セル間の切れ目が出ないようにする
bar_for_pct() {
  local p="$1"
  [ "$p" -gt 100 ] && p=100; [ "$p" -lt 0 ] && p=0
  local c
  if [ "$p" -ge 90 ]; then c=1; elif [ "$p" -ge 70 ]; then c=3; else c=2; fi
  local FILL_BG="\033[4${c}m" PART_FG="\033[3${c}m" TRACK_BG="\033[48;5;251m"
  # 1マス=10%、端数は1/8ブロックで表現
  local eighths=$((p * 80 / 100))
  local filled=$((eighths / 8)); local rem=$((eighths % 8))
  local partials=("" "▏" "▎" "▍" "▌" "▋" "▊" "▉")
  local part=""
  [ "$rem" -gt 0 ] && part="${TRACK_BG}${PART_FG}${partials[$rem]}"
  local empty=$((10 - filled - (rem > 0 ? 1 : 0)))
  printf -v fill "%${filled}s"; printf -v pad "%${empty}s"
  echo "${FILL_BG}${fill}${RESET}${part}${TRACK_BG}${pad}${RESET}"
}

# コンテキスト使用状況に基づいてバーの色を選択します

BAR=$(bar_for_pct "$PCT")

COST_FMT=$(printf '$%.2f' "$COST")

# USD -> JPY 為替レート(環境変数 USDJPY_RATE で設定、未設定時は既定値を使用)
USDJPY_RATE="${USDJPY_RATE:-150}"

JPY_VALUE=$(awk -v c="$COST" -v r="$USDJPY_RATE" 'BEGIN{printf "%.0f", c*r}')
JPY_FMT=$(printf '¥%s' "$JPY_VALUE" | sed ':a;s/\(¥[0-9]*\)\([0-9]\{3\}\)/\1,\2/;ta')
COST_FMT="${COST_FMT} (${JPY_FMT})"

# レート制限(5時間/7日間)の可視化
RATE_STR=""
if [ -n "$FIVE_H_PCT" ]; then
  FIVE_H_COLOR=$(color_for_pct "$FIVE_H_PCT")
  FIVE_H_BAR=$(bar_for_pct "$FIVE_H_PCT")
  FIVE_H_RESET_STR=""
  if [ -n "$FIVE_H_RESET_AT" ]; then
    FIVE_H_RESET_FMT=$(date -d "@${FIVE_H_RESET_AT}" "+%H:%M" 2>/dev/null || date -r "${FIVE_H_RESET_AT}" "+%H:%M" 2>/dev/null)
    [ -n "$FIVE_H_RESET_FMT" ] && FIVE_H_RESET_STR=" (→${FIVE_H_RESET_FMT})"
  fi
  RATE_STR="${RATE_STR} | 5h ${FIVE_H_BAR} ${FIVE_H_PCT}%${FIVE_H_RESET_STR}"
fi
if [ -n "$SEVEN_D_PCT" ]; then
  SEVEN_D_COLOR=$(color_for_pct "$SEVEN_D_PCT")
  SEVEN_D_BAR=$(bar_for_pct "$SEVEN_D_PCT")
  SEVEN_D_RESET_STR=""
  if [ -n "$SEVEN_D_RESET_AT" ]; then
    SEVEN_D_RESET_FMT=$(date -d "@${SEVEN_D_RESET_AT}" "+%m/%d %H:%M" 2>/dev/null || date -r "${SEVEN_D_RESET_AT}" "+%m/%d %H:%M" 2>/dev/null)
    [ -n "$SEVEN_D_RESET_FMT" ] && SEVEN_D_RESET_STR=" (→${SEVEN_D_RESET_FMT})"
  fi
  RATE_STR="${RATE_STR} | 7d ${SEVEN_D_BAR} ${SEVEN_D_PCT}%${SEVEN_D_RESET_STR}"
fi

echo -e "${CYAN}[$MODEL]${RESET} ${BAR} ${PCT}% | ${YELLOW}${COST_FMT}${RESET}${RATE_STR}"
