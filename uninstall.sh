#!/usr/bin/env bash
# ==============================================================================
# shell-kit 一键卸载与备份还原脚本
# ==============================================================================
set -euo pipefail

STATE_FILE="$HOME/.shell-kit-state"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info() { printf '\033[1;48;2;137;180;250;38;2;17;17;27m INFO \033[0m %s\n' "$*"; }
ok()   { printf '\033[1;48;2;166;227;161;38;2;17;17;27m  OK  \033[0m %s\n' "$*"; }
warn() { printf '\033[1;48;2;249;226;175;38;2;17;17;27m WARN \033[0m %s\n' "$*"; }

BACKUP_DIR=""
if [[ -f "$STATE_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$STATE_FILE"
fi

# 移除指向本仓库的软链接
for f in "$HOME/.zshrc" "$HOME/.p10k.zsh" "$HOME/.tmux.conf"; do
  if [[ -L "$f" ]]; then
    target="$(readlink "$f")"
    if [[ "$target" == "$REPO_DIR/"* ]]; then
      rm -f "$f"
      ok "已移除软链接: $f"
    fi
  fi
done

# 清理 ~/.bashrc 中的注入块
if [[ -f "$HOME/.bashrc" ]]; then
  for marker in "shell-kit exec zsh" "shell-kit bash fallback"; do
    if grep -q ">>> $marker >>>" "$HOME/.bashrc"; then
      tmp="$(mktemp)"
      awk "/# >>> $marker >>>/{flag=1;next}/# <<< $marker <<</{flag=0;next}!flag" "$HOME/.bashrc" > "$tmp"
      mv "$tmp" "$HOME/.bashrc"
      ok "已清理 ~/.bashrc 中的 [$marker] 注入块"
    fi
  done
fi

# 尝试还原最近一次原始备份
if [[ -n "$BACKUP_DIR" && -d "$BACKUP_DIR" ]]; then
  info "发现备份目录: $BACKUP_DIR"
  for item in .zshrc .p10k.zsh .tmux.conf .bashrc; do
    if [[ -e "$BACKUP_DIR/$item" || -L "$BACKUP_DIR/$item" ]]; then
      cp -a "$BACKUP_DIR/$item" "$HOME/$item"
      ok "已还原 ~/$item"
    fi
  done
else
  warn "未找到自动备份目录，已清理 shell-kit 链接"
fi

rm -f "$STATE_FILE"
ok "卸载完成！执行 exec \$SHELL 或重开终端生效。"
