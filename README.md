# shell-kit

跨平台、**零 GitHub 运行时依赖**的离线终端美化套装（适配 **macOS** 与 **全主流 Linux**）。

* **视觉风格**：Catppuccin Mocha 圆角胶囊 + 暗夜黑金配色（Mac 显示苹果图标 + 驼峰草书 `TenguWang`；Linux 自动显示发行版 Logo + `user@host`，`root` 自动红底警示）。
* **全离线自包含**：内置全部 Zsh 插件源码及四平台（`linux-x86_64`、`linux-aarch64`、`darwin-arm64`、`darwin-x86_64`）静态预编译工具链，内网无外网环境秒装。
* **按需自由选配**：支持交互式菜单与一键参数，自由选择**简约版**、**完整版**或**自定义组件**。

---

## 快速安装

### 1. 交互式菜单（自由选简约 / 完整 / 自定义）

```bash
# 国内服务器推荐（Gitee）
git clone https://gitee.com/tenguwang/shell-kit.git ~/.shell-kit && ~/.shell-kit/install.sh

# 海外 / GitHub
git clone https://github.com/tenguwang/shell-kit.git ~/.shell-kit && ~/.shell-kit/install.sh
```

### 2. 一行命令直接安装

```bash
# 简约版：仅 Zsh 美化 + 全部离线插件 + gitstatusd
git clone https://gitee.com/tenguwang/shell-kit.git ~/.shell-kit && ~/.shell-kit/install.sh --minimal

# 完整版：美化与插件 + fzf + bat + eza + tmux + Mac 字体与 iTerm2 配色
git clone https://gitee.com/tenguwang/shell-kit.git ~/.shell-kit && ~/.shell-kit/install.sh --full

# 按需组合（例如只要 fzf + bat）
git clone https://gitee.com/tenguwang/shell-kit.git ~/.shell-kit && ~/.shell-kit/install.sh --with-fzf --with-bat
```

> 若服务器账号无法执行 `chsh`，可追加 `--exec-zsh` 参数自动在 `~/.bashrc` 尾部安全注入跳转。

---

## 包含内容

| 模块 | 简约版 (`--minimal`) | 完整版 (`--full`) | 说明 |
| :--- | :---: | :---: | :--- |
| Powerlevel10k + Catppuccin Mocha 暗夜黑金 | ✓ | ✓ | 离线直载 + 内置 `gitstatusd` |
| 离线插件全家桶 | ✓ | ✓ | `zsh-completions` / `fzf-tab` / `autosuggestions` / `fast-syntax-highlighting` / `autopair` / `history-substring-search` / `z.lua`（无 lua 自动降级 `zsh-z`）/ 11 个 OMZ 插件 |
| 离线 `fzf` | 可选 | ✓ | Ctrl+R / Ctrl+T / `fzf-tab` 预览 |
| 离线 `bat` | 可选 | ✓ | Catppuccin Mocha 语法高亮 `cat` |
| 离线 `eza` | 可选 | ✓ | 图标 + Git 状态彩色 `ls` |
| `~/.tmux.conf` | 可选 | ✓ | 鼠标准备 + 快捷键分屏 + TrueColor |
| Mac 字体 & iTerm2 配色 | 可选 | ✓ | `VictorMono` + `Maple Mono NF CN` + `catppuccin-mocha.itermcolors` |
| 无 `zsh` 自动兜底 | ✓ | ✓ | 装不了 `zsh` 时自动启用 `config/bashrc.fallback` |

---

## 日常同步与卸载

* **跨机更新**：`cd ~/.shell-kit && git pull`
* **本机私有配置**：写在 `~/.zshrc.local` 中（永不被仓库覆盖），可在其中设置 `export SHELL_KIT_MAC_NAME="你的昵称"`。
* **一键卸载并还原备份**：`~/.shell-kit/uninstall.sh`
