#!/usr/bin/env bash
# ==============================================================================
# shell-kit 跨平台离线一键安装脚本 (macOS + 全主流 Linux)
# 用法:
#   ./install.sh                  # 交互式菜单（简约版 / 完整版 / 自定义）
#   ./install.sh --minimal        # 简约版：仅 Zsh 美化 + 离线插件 + gitstatusd
#   ./install.sh --full           # 完整版：美化与插件 + fzf + bat + eza + tmux + Mac字体配色
#   ./install.sh --with-fzf --with-bat --with-eza --with-tmux --with-fonts
# ==============================================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.shell-kit-backup-$(date +%Y%m%d_%H%M%S)"
STATE_FILE="$HOME/.shell-kit-state"
LOCAL_BIN="$HOME/.local/bin"

# 默认安装开关
MODE=""
WITH_FZF=0
WITH_BAT=0
WITH_EZA=0
WITH_TMUX=0
WITH_FONTS=0
WITH_ITERM_COLORS=0
DO_CHSH=1
INJECT_EXEC_ZSH=0
AUTO_YES=0

# 彩色徽章日志 (Catppuccin Mocha 统一背景渲染)
info()  { printf '\033[1;48;2;137;180;250;38;2;17;17;27m INFO \033[0m %s\n' "$*"; }
ok()    { printf '\033[1;48;2;166;227;161;38;2;17;17;27m  OK  \033[0m %s\n' "$*"; }
warn()  { printf '\033[1;48;2;249;226;175;38;2;17;17;27m WARN \033[0m %s\n' "$*"; }
err()   { printf '\033[1;48;2;243;139;168;38;2;17;17;27m ERR  \033[0m %s\n' "$*" >&2; }

usage() {
  cat <<'EOF'
shell-kit 跨平台离线终端美化安装器 (零 GitHub 依赖)

用法:
  ./install.sh [选项]

预设模式:
  --minimal             简约版：仅 Zsh 美化 (p10k) + 离线插件 + gitstatusd
  --full                完整版：简约版 + fzf + bat + eza + tmux + Mac字体与iTerm2配色

按需自定义选项 (可自由组合):
  --with-fzf            安装离线 fzf (解锁 Ctrl+R/Ctrl+T 与 fzf-tab 补全)
  --with-bat            安装离线 bat (Catppuccin Mocha 语法高亮 cat)
  --with-eza            安装离线 eza (图标与 Git 状态的彩色 ls)
  --with-tmux           安装配套 ~/.tmux.conf
  --with-fonts          [仅 macOS] 安装 VictorMono + Maple Mono 字体
  --with-iterm-colors   [仅 macOS] 安装 Catppuccin Mocha iTerm2 配色

行为控制:
  --exec-zsh            在 ~/.bashrc 尾部安全注入自动进入 zsh（适合无法 chsh 的受限账号）
  --no-chsh             不自动修改默认登录 Shell
  -y, --yes             跳过确认提示
  -h, --help            显示此帮助信息
EOF
}

# 解析参数
while [[ $# -gt 0 ]]; do
  case "$1" in
    --minimal)           MODE="minimal" ;;
    --full)              MODE="full" ;;
    --with-fzf)          WITH_FZF=1; MODE="${MODE:-custom}" ;;
    --with-bat)          WITH_BAT=1; MODE="${MODE:-custom}" ;;
    --with-eza)          WITH_EZA=1; MODE="${MODE:-custom}" ;;
    --with-tmux)         WITH_TMUX=1; MODE="${MODE:-custom}" ;;
    --with-fonts)        WITH_FONTS=1; MODE="${MODE:-custom}" ;;
    --with-iterm-colors) WITH_ITERM_COLORS=1; MODE="${MODE:-custom}" ;;
    --exec-zsh)          INJECT_EXEC_ZSH=1 ;;
    --no-chsh)           DO_CHSH=0 ;;
    -y|--yes)            AUTO_YES=1 ;;
    -h|--help)           usage; exit 0 ;;
    *) err "未知参数: $1"; usage; exit 1 ;;
  esac
  shift
done

# 探测平台
detect_platform() {
  local os arch
  os="$(uname -s | tr '[:upper:]' '[:lower:]')"
  arch="$(uname -m)"
  case "$os" in
    darwin*) OS="darwin" ;;
    linux*)  OS="linux" ;;
    *) err "暂不支持的操作系统: $os"; exit 1 ;;
  esac
  case "$arch" in
    x86_64|amd64)  ARCH="x86_64" ;;
    arm64|aarch64) ARCH=$([[ "$OS" == "darwin" ]] && echo "arm64" || echo "aarch64") ;;
    *) err "暂不支持的 CPU 架构: $arch"; exit 1 ;;
  esac
  PLATFORM="${OS}-${ARCH}"
}

ask_yn() {
  local prompt="$1" default="${2:-N}" ans=""
  if [[ "$AUTO_YES" -eq 1 ]]; then
    [[ "$default" == "Y" ]] && return 0 || return 1
  fi
  local hint="[y/N]"
  [[ "$default" == "Y" ]] && hint="[Y/n]"
  read -r -p "$prompt $hint: " ans || true
  ans="${ans:-$default}"
  [[ "$ans" =~ ^[Yy]$ ]]
}

# 交互菜单
interactive_menu() {
  printf '\n\033[1;38;2;203;166;247m=========================================\033[0m\n'
  printf '\033[1;38;2;249;226;175m   shell-kit 跨平台离线终端美化安装器\033[0m\n'
  printf '\033[1;38;2;203;166;247m=========================================\033[0m\n'
  printf '当前环境: \033[38;2;137;180;250m%s\033[0m\n\n' "$PLATFORM"
  printf '请选择安装模式:\n'
  printf '  \033[1m1)\033[0m 简约版 (Minimal) — 仅 Zsh 美化 (p10k) + 全部离线插件 + gitstatusd\n'
  printf '  \033[1m2)\033[0m 完整版 (Full)    — 美化与插件 + fzf + bat + eza + tmux'
  [[ "$OS" == "darwin" ]] && printf ' + Mac字体与iTerm2配色'
  printf '\n'
  printf '  \033[1m3)\033[0m 自定义 (Custom)  — 按需自选安装组件\n\n'

  local choice=""
  read -r -p "请输入选项 [1/2/3] (默认 1): " choice || true
  choice="${choice:-1}"
  case "$choice" in
    1) MODE="minimal" ;;
    2) MODE="full" ;;
    3)
      MODE="custom"
      ask_yn "安装离线 fzf（Ctrl+R 历史搜索 & fzf-tab 补全）?" "Y" && WITH_FZF=1 || true
      ask_yn "安装离线 bat（Catppuccin Mocha 语法高亮 cat）?" "Y" && WITH_BAT=1 || true
      ask_yn "安装离线 eza（图标 + Git 状态彩色 ls）?" "Y" && WITH_EZA=1 || true
      ask_yn "安装配套 tmux 配置 (~/.tmux.conf)?" "N" && WITH_TMUX=1 || true
      if [[ "$OS" == "darwin" ]]; then
        ask_yn "安装草书斜体字体 (VictorMono + Maple Mono NF CN)?" "Y" && WITH_FONTS=1 || true
        ask_yn "安装 iTerm2 Catppuccin Mocha 配色文件?" "Y" && WITH_ITERM_COLORS=1 || true
      fi
      ;;
    *) err "无效选项: $choice"; exit 1 ;;
  esac
}

apply_mode_defaults() {
  if [[ "$MODE" == "full" ]]; then
    WITH_FZF=1
    WITH_BAT=1
    WITH_EZA=1
    WITH_TMUX=1
    if [[ "$OS" == "darwin" ]]; then
      WITH_FONTS=1
      WITH_ITERM_COLORS=1
    fi
  fi
}

backup_file() {
  local target="$1"
  if [[ -L "$target" ]]; then
    local link_dest
    link_dest="$(readlink "$target")"
    if [[ "$link_dest" == "$REPO_DIR/"* ]]; then
      return 0
    fi
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    mkdir -p "$BACKUP_DIR"
    cp -a "$target" "$BACKUP_DIR/$(basename "$target")" 2>/dev/null || cp -p "$target" "$BACKUP_DIR/$(basename "$target")"
    info "已备份 $target -> $BACKUP_DIR/$(basename "$target")"
  fi
}

# 尝试安装 zsh（仅 Linux 无 zsh 时）
ensure_zsh() {
  if command -v zsh >/dev/null 2>&1; then
    ok "检测到已安装 zsh: $(command -v zsh)"
    return 0
  fi

  warn "未检测到 zsh，尝试通过系统包管理器安装..."
  local sudo_cmd=""
  if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    if command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
      sudo_cmd="sudo"
    elif command -v sudo >/dev/null 2>&1 && [[ -t 0 ]]; then
      sudo_cmd="sudo"
    else
      warn "当前账号无免密 sudo 权限，无法自动安装 zsh"
      return 1
    fi
  fi

  if command -v apt-get >/dev/null 2>&1; then
    $sudo_cmd apt-get update -qq && $sudo_cmd apt-get install -y -qq zsh && return 0
  elif command -v dnf >/dev/null 2>&1; then
    $sudo_cmd dnf install -y -q zsh && return 0
  elif command -v yum >/dev/null 2>&1; then
    $sudo_cmd yum install -y -q zsh && return 0
  elif command -v apk >/dev/null 2>&1; then
    $sudo_cmd apk add --no-cache zsh && return 0
  elif command -v pacman >/dev/null 2>&1; then
    $sudo_cmd pacman -Sy --noconfirm zsh && return 0
  elif command -v zypper >/dev/null 2>&1; then
    $sudo_cmd zypper -n install zsh && return 0
  fi

  warn "自动安装 zsh 失败（可能无内网软件源）"
  return 1
}

install_bin_tar() {
  local tool="$1" dest_dir="$2"
  local tgz="$REPO_DIR/bin/$PLATFORM/${tool}.tar.gz"
  if [[ -f "$tgz" ]]; then
    mkdir -p "$dest_dir"
    tar -xzf "$tgz" -C "$dest_dir" 2>/dev/null || tar -xzf "$tgz" -C "$dest_dir"
    ok "已部署离线 $tool ($PLATFORM) -> $dest_dir"
    return 0
  fi
  return 1
}

install_selected_tools() {
  mkdir -p "$LOCAL_BIN"

  # gitstatusd 必装（防 p10k 联网下载卡死）
  install_bin_tar "gitstatusd" "$HOME/.cache/gitstatus" || warn "未找到 $PLATFORM 的离线 gitstatusd"

  if [[ "$WITH_FZF" -eq 1 ]]; then
    install_bin_tar "fzf" "$LOCAL_BIN" || warn "未找到 $PLATFORM 的离线 fzf"
  fi

  if [[ "$WITH_BAT" -eq 1 ]]; then
    install_bin_tar "bat" "$LOCAL_BIN" || warn "未找到 $PLATFORM 的离线 bat"
  fi

  if [[ "$WITH_EZA" -eq 1 ]]; then
    if ! install_bin_tar "eza" "$LOCAL_BIN"; then
      if [[ "$OS" == "darwin" ]] && command -v brew >/dev/null 2>&1; then
        info "macOS 使用 Homebrew 安装 eza..."
        brew list eza >/dev/null 2>&1 || brew install eza
        ok "eza 已就绪"
      else
        warn "未找到 $PLATFORM 的离线 eza，可手动通过包管理器安装"
      fi
    fi
  fi

  if [[ "$WITH_TMUX" -eq 1 ]]; then
    backup_file "$HOME/.tmux.conf"
    ln -sfn "$REPO_DIR/config/tmux.conf" "$HOME/.tmux.conf"
    ok "已挂载 ~/.tmux.conf"
  fi

  if [[ "$OS" == "darwin" && "$WITH_FONTS" -eq 1 ]]; then
    if command -v brew >/dev/null 2>&1; then
      info "检查并安装 macOS 草书斜体字体 (VictorMono + Maple Mono NF CN)..."
      brew list --cask font-victor-mono-nerd-font >/dev/null 2>&1 || brew install --cask font-victor-mono-nerd-font
      brew list --cask font-maple-mono-nf-cn >/dev/null 2>&1 || brew install --cask font-maple-mono-nf-cn
      ok "字体已就绪（请在终端设置中选择 VictorMono Nerd Font 或 Maple Mono NF CN）"
    else
      warn "未检测到 Homebrew，跳过自动字体安装"
    fi
  fi

  if [[ "$OS" == "darwin" && "$WITH_ITERM_COLORS" -eq 1 ]]; then
    mkdir -p "$HOME/.config/catppuccin"
    cp "$REPO_DIR/config/catppuccin-mocha.itermcolors" "$HOME/.config/catppuccin/catppuccin-mocha.itermcolors"
    ok "已复制 iTerm2 配色到 ~/.config/catppuccin/catppuccin-mocha.itermcolors（可运行 open 导入）"
  fi
}

setup_zsh_configs() {
  backup_file "$HOME/.zshrc"
  backup_file "$HOME/.p10k.zsh"

  ln -sfn "$REPO_DIR/config/zshrc" "$HOME/.zshrc"
  ln -sfn "$REPO_DIR/config/p10k.zsh" "$HOME/.p10k.zsh"
  ok "已挂载 ~/.zshrc 与 ~/.p10k.zsh"

  if [[ ! -f "$HOME/.zshrc.local" ]]; then
    cat > "$HOME/.zshrc.local" <<'EOF'
# ==============================================================================
# 本机私有 Zsh 配置（永不被 shell-kit 覆盖）
# 适合放置：本机专属 alias、环境变量、Token、Mac 专属工具补全等
# 如需自定义 Mac 左上角展示昵称，取消下行注释：
# export SHELL_KIT_MAC_NAME="TenguWang"
# ==============================================================================
EOF
    ok "已创建本机私有配置模板 ~/.zshrc.local"
  fi

  # 尝试切换默认 Shell（优先免密 sudo chsh，避免普通 chsh 卡密码）
  local zsh_path current_user
  zsh_path="$(command -v zsh)"
  current_user="${USER:-$(id -un)}"
  if [[ "$DO_CHSH" -eq 1 && "${SHELL:-}" != "$zsh_path" ]]; then
    if command -v chsh >/dev/null 2>&1 && grep -qx "$zsh_path" /etc/shells 2>/dev/null; then
      info "尝试将默认登录 Shell 切换为 $zsh_path..."
      if [[ "${EUID:-$(id -u)}" -eq 0 ]] && chsh -s "$zsh_path" "$current_user" 2>/dev/null; then
        ok "默认 Shell 已切换为 $zsh_path"
      elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null && sudo chsh -s "$zsh_path" "$current_user" 2>/dev/null; then
        ok "默认 Shell 已通过 sudo 切换为 $zsh_path"
      elif chsh -s "$zsh_path" </dev/null 2>/dev/null; then
        ok "默认 Shell 已切换为 $zsh_path"
      else
        warn "chsh 需要密码或受限，未自动修改 /etc/passwd"
        if [[ "$INJECT_EXEC_ZSH" -eq 0 && -t 0 ]]; then
          ask_yn "是否在 ~/.bashrc 尾部自动注入登录跳转 zsh（推荐，重连即生效）?" "Y" && INJECT_EXEC_ZSH=1 || true
        else
          warn "可手动执行: sudo chsh -s $zsh_path $current_user 或 ./install.sh --exec-zsh"
        fi
      fi
    else
      warn "无法自动 chsh（$zsh_path 未在 /etc/shells 中），可使用 ./install.sh --exec-zsh"
    fi
  fi

  if [[ "$INJECT_EXEC_ZSH" -eq 1 ]]; then
    backup_file "$HOME/.bashrc"
    if ! grep -q ">>> shell-kit exec zsh >>>" "$HOME/.bashrc" 2>/dev/null; then
      cat >> "$HOME/.bashrc" <<'EOF'

# >>> shell-kit exec zsh >>>
if [[ $- == *i* && -z "${SHELL_KIT_NO_EXEC_ZSH:-}" ]] && command -v zsh >/dev/null 2>&1; then
  export SHELL="$(command -v zsh)"
  exec "$SHELL" -l
fi
# <<< shell-kit exec zsh <<<
EOF
      ok "已在 ~/.bashrc 尾部安全注入自动切换 zsh"
    fi
  fi
}

setup_bash_fallback() {
  warn "启用 Bash 兜底美化模式 (config/bashrc.fallback)"
  backup_file "$HOME/.bashrc"
  if ! grep -q ">>> shell-kit bash fallback >>>" "$HOME/.bashrc" 2>/dev/null; then
    cat >> "$HOME/.bashrc" <<EOF

# >>> shell-kit bash fallback >>>
[[ -r "$REPO_DIR/config/bashrc.fallback" ]] && source "$REPO_DIR/config/bashrc.fallback"
# <<< shell-kit bash fallback <<<
EOF
  fi
  ok "已挂载 Bash 兜底美化到 ~/.bashrc，执行 source ~/.bashrc 立即生效"
}

save_state() {
  local saved_backup="$BACKUP_DIR"
  if [[ ! -d "$BACKUP_DIR" && -f "$STATE_FILE" ]]; then
    local prev_backup
    prev_backup="$(grep '^BACKUP_DIR=' "$STATE_FILE" 2>/dev/null | head -n1 | cut -d= -f2- | tr -d '"')"
    [[ -n "$prev_backup" && -d "$prev_backup" ]] && saved_backup="$prev_backup"
  fi
  cat > "$STATE_FILE" <<EOF
REPO_DIR="$REPO_DIR"
BACKUP_DIR="$saved_backup"
INSTALLED_AT="$(date +%Y-%m-%d_%H:%M:%S)"
MODE="$MODE"
EOF
}

main() {
  detect_platform
  if [[ -z "$MODE" ]]; then
    if [[ -t 0 ]]; then
      interactive_menu
    else
      MODE="minimal"
      info "非交互环境未指定模式，默认使用简约版 (--minimal)"
    fi
  fi
  apply_mode_defaults

  info "安装模式: $MODE | 平台: $PLATFORM | fzf=$WITH_FZF bat=$WITH_BAT eza=$WITH_EZA tmux=$WITH_TMUX fonts=$WITH_FONTS"

  install_selected_tools

  if ensure_zsh; then
    setup_zsh_configs
    save_state
    printf '\n\033[1;38;2;166;227;161m✓ 安装完成！\033[0m执行 \033[1mexec zsh\033[0m 或重新登录即可生效。\n'
  else
    setup_bash_fallback
    save_state
    printf '\n\033[1;38;2;249;226;175m✓ 已通过 Bash 兜底模式完成美化！\033[0m执行 \033[1msource ~/.bashrc\033[0m 即可生效。\n'
  fi
}

main "$@"
