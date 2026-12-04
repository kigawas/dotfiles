#!/bin/sh
input=$(cat)
model=$(printf '%s' "$input" | jq -r '.model.display_name')
pct=$(printf '%s' "$input" | jq -r '.context_window.used_percentage // 0 | floor')
filled=$((pct / 10)); [ "$filled" -gt 10 ] && filled=10
bar=''; i=0
while [ $i -lt 10 ]; do
  if [ $i -lt "$filled" ]; then bar="${bar}█"; else bar="${bar}░"; fi
  i=$((i + 1))
done
printf '\033[36m%s\033[0m \033[37m%s %s%%\033[0m' "$model" "$bar" "$pct"
