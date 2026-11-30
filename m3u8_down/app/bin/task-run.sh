#!/bin/bash
# 在独立目录下载，完成后逐个登记成品，避免把同时写入的其他文件算进本任务。

META="$1"
LOG="$2"
BIN="$3"
shift 3

OUT_DIR="$(sed -n 's/^realOutDir=//p' "$META" | head -n 1)"
STAGE="$(sed -n 's/^stageDir=//p' "$META" | head -n 1)"
echo "startedAt=$(date -Is)" >> "$META"

# 后台日志重定向时，为进度渲染器提供终端尺寸。
COLUMNS=160 LINES=45 TERM=xterm "$BIN" "$@" > "$LOG" 2>&1
RC=$?

if [ "$RC" -eq 0 ]; then
  if [ "$(realpath -e -- "$OUT_DIR")" != "$OUT_DIR" ] || [ ! -d "$STAGE" ]; then
    printf '\nERROR: 下载目录已不可用\n' >> "$LOG"
    echo "exitCode=1" >> "$META"
    exit 1
  fi
  shopt -s nullglob dotglob
  for source in "$STAGE"/*; do
    [ -f "$source" ] && [ ! -L "$source" ] || continue
    name="${source##*/}"
    case "$name" in *$'\n'*|*$'\r'*|*\\*) continue ;; esac
    dest="$OUT_DIR/$name"
    # mv -n 保留已有文件，重名时为新文件加上任务编号。
    mv -nT -- "$source" "$dest"
    if [ -e "$source" ]; then
      name="${META##*/}"
      name="${name%.meta}-${source##*/}"
      dest="$OUT_DIR/$name"
      mv -nT -- "$source" "$dest"
    fi
    if [ -e "$source" ]; then
      printf '\nERROR: 无法保存成品 %s\n' "${source##*/}" >> "$LOG"
      RC=1
      break
    fi
    printf 'outputFile=%s\n' "$name" >> "$META"
  done
  # 跳过合并时保留分片目录，用户可在飞牛文件管理中查看。
  rmdir -- "$STAGE" 2>/dev/null || true
fi

echo "exitCode=$RC" >> "$META"
echo "finishedAt=$(date -Is)" >> "$META"
