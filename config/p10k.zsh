# ==============================================================================
# Powerlevel10k Configuration — Catppuccin Mocha (圆角胶囊 · 暗夜黑金 · 跨平台版)
# Mac:   深灰紫底 + 奶油金苹果 + 玫瑰白加粗草书 TenguWang
# Linux: 深灰紫底 + 发行版 Logo + 玫瑰白加粗斜体 user@host (root 自动樱桃红警示)
# ==============================================================================
'builtin' 'local' '-a' 'p10k_config_opts'
[[ ! -o 'aliases'         ]] || p10k_config_opts+=('aliases')
[[ ! -o 'sh_glob'         ]] || p10k_config_opts+=('sh_glob')
[[ ! -o 'no_brace_expand' ]] || p10k_config_opts+=('no_brace_expand')
'builtin' 'setopt' 'no_aliases' 'no_sh_glob' 'brace_expand'

() {
  emulate -L zsh -o extended_glob

  unset -m '(POWERLEVEL9K_*|DEFAULT_USER)~POWERLEVEL9K_GITSTATUS_DIR'
  [[ $ZSH_VERSION == (5.<1->*|<6->.*) ]] || return

  # ----------------------------------------------------------------------------
  # Catppuccin Mocha 官方莫兰迪暗夜色盘 (24-bit TrueColor)
  # ----------------------------------------------------------------------------
  local c_crust='#11111b'
  local c_surface0='#313244'
  local c_surface1='#45475a'
  local c_surface2='#585b70'
  local c_text='#cdd6f4'
  local c_rosewater='#f5e0dc'
  local c_mauve='#cba6f7'
  local c_red='#f38ba8'
  local c_peach='#fab387'
  local c_yellow='#f9e2af'
  local c_green='#a6e3a1'
  local c_teal='#94e2d5'
  local c_sky='#89dceb'
  local c_sapphire='#74c7ec'
  local c_blue='#89b4fa'
  local c_lavender='#b4befe'

  # ----------------------------------------------------------------------------
  # 左右 Prompt 组成元素
  # ----------------------------------------------------------------------------
  typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
    os_icon                   # Mac 苹果 / Linux 发行版图标 + 身份标识
    dir                       # 当前目录
    vcs                       # Git 状态
    newline                   # 第二行
    prompt_char               # 输入提示符 ❯
  )

  typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
    status
    command_execution_time
    background_jobs
    direnv
    virtualenv
    anaconda
    pyenv
    goenv
    nvm
    node_version
    go_version
    rust_version
    kubecontext
    terraform
    aws
    time
    newline
  )

  # ----------------------------------------------------------------------------
  # 几何样式：圆角胶囊 + 柔和双行框线 + 呼吸感空行
  # ----------------------------------------------------------------------------
  typeset -g POWERLEVEL9K_MODE=nerdfont-v3
  typeset -g POWERLEVEL9K_ICON_PADDING=moderate
  typeset -g POWERLEVEL9K_ICON_BEFORE_CONTENT=true
  typeset -g POWERLEVEL9K_PROMPT_ADD_NEWLINE=true

  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_PREFIX="%F{${c_surface2}}╭─"
  typeset -g POWERLEVEL9K_MULTILINE_NEWLINE_PROMPT_PREFIX="%F{${c_surface2}}├─"
  typeset -g POWERLEVEL9K_MULTILINE_LAST_PROMPT_PREFIX="%F{${c_surface2}}╰─"
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_SUFFIX="%F{${c_surface2}}─╮"
  typeset -g POWERLEVEL9K_MULTILINE_NEWLINE_PROMPT_SUFFIX="%F{${c_surface2}}─┤"
  typeset -g POWERLEVEL9K_MULTILINE_LAST_PROMPT_SUFFIX=
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR='·'
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_FOREGROUND=$c_surface1
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_BACKGROUND=
  typeset -g POWERLEVEL9K_MULTILINE_NEWLINE_PROMPT_GAP_BACKGROUND=

  typeset -g POWERLEVEL9K_LEFT_SUBSEGMENT_SEPARATOR='%F{#313244}\uE0B5'
  typeset -g POWERLEVEL9K_RIGHT_SUBSEGMENT_SEPARATOR='%F{#313244}\uE0B7'
  typeset -g POWERLEVEL9K_LEFT_SEGMENT_SEPARATOR='\uE0B4'
  typeset -g POWERLEVEL9K_RIGHT_SEGMENT_SEPARATOR='\uE0B6'
  typeset -g POWERLEVEL9K_LEFT_PROMPT_FIRST_SEGMENT_START_SYMBOL='\uE0B6'
  typeset -g POWERLEVEL9K_LEFT_PROMPT_LAST_SEGMENT_END_SYMBOL='\uE0B4'
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_FIRST_SEGMENT_START_SYMBOL='\uE0B6'
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_LAST_SEGMENT_END_SYMBOL='\uE0B4'
  typeset -g POWERLEVEL9K_EMPTY_LINE_LEFT_PROMPT_LAST_SEGMENT_END_SYMBOL=

  # ----------------------------------------------------------------------------
  # OS 图标 + 跨平台身份标识 (通过 Logo 自动区分 Mac / Linux / root)
  # ----------------------------------------------------------------------------
  if [[ "$OSTYPE" == darwin* && -z "$SSH_CONNECTION" ]]; then
    # macOS 本机：暗夜黑金（奶油金苹果 + 玫瑰白加粗草书 TenguWang）
    local _mac_name="${SHELL_KIT_MAC_NAME:-TenguWang}"
    typeset -g POWERLEVEL9K_OS_ICON_BACKGROUND=$c_surface0
    typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND=$c_yellow
    typeset -g POWERLEVEL9K_OS_ICON_CONTENT_EXPANSION='${P9K_CONTENT} %F{#f5e0dc}'$'%{\e[1;3m%}'"${_mac_name}"$'%{\e[22;23m%}'
  elif (( EUID == 0 )); then
    # Linux / 远程 root：樱桃红图标警示 + user@host
    typeset -g POWERLEVEL9K_OS_ICON_BACKGROUND=$c_red
    typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND=$c_crust
    typeset -g POWERLEVEL9K_OS_ICON_CONTENT_EXPANSION='${P9K_CONTENT} '$'%{\e[1;3m%}%n@%m%{\e[22;23m%}'
  else
    # Linux / 远程普通用户：暗夜黑金 + 发行版 Logo + user@host
    typeset -g POWERLEVEL9K_OS_ICON_BACKGROUND=$c_surface0
    typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND=$c_yellow
    typeset -g POWERLEVEL9K_OS_ICON_CONTENT_EXPANSION='${P9K_CONTENT} %F{#f5e0dc}'$'%{\e[1;3m%}%n@%m%{\e[22;23m%}'
  fi

  # ----------------------------------------------------------------------------
  # 第二行输入提示符 (❯)
  # ----------------------------------------------------------------------------
  typeset -g POWERLEVEL9K_PROMPT_CHAR_BACKGROUND=
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=$c_mauve
  typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=$c_red
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIINS_CONTENT_EXPANSION='❯'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VICMD_CONTENT_EXPANSION='❮'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIVIS_CONTENT_EXPANSION='V'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIOWR_CONTENT_EXPANSION='▶'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OVERWRITE_STATE=true
  typeset -g POWERLEVEL9K_PROMPT_CHAR_LEFT_PROMPT_LAST_SEGMENT_END_SYMBOL=
  typeset -g POWERLEVEL9K_PROMPT_CHAR_LEFT_PROMPT_FIRST_SEGMENT_START_SYMBOL=
  typeset -g POWERLEVEL9K_PROMPT_CHAR_LEFT_{LEFT,RIGHT}_WHITESPACE=

  # ----------------------------------------------------------------------------
  # 目录 (冰海蓝胶囊)
  # ----------------------------------------------------------------------------
  typeset -g POWERLEVEL9K_DIR_BACKGROUND=$c_blue
  typeset -g POWERLEVEL9K_DIR_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_unique
  typeset -g POWERLEVEL9K_SHORTEN_DELIMITER=
  typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND=$c_surface0
  typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_DIR_ANCHOR_BOLD=true
  local anchor_files=(
    .bzr .citc .git .hg .node-version .python-version .go-version .ruby-version
    .lua-version .java-version .perl-version .php-version .tool-versions .mise.toml
    .shorten_folder_marker .svn .terraform CVS Cargo.toml composer.json go.mod
    package.json stack.yaml
  )
  typeset -g POWERLEVEL9K_SHORTEN_FOLDER_MARKER="(${(j:|:)anchor_files})"
  typeset -g POWERLEVEL9K_DIR_TRUNCATE_BEFORE_MARKER=false
  typeset -g POWERLEVEL9K_SHORTEN_DIR_LENGTH=1
  typeset -g POWERLEVEL9K_DIR_MAX_LENGTH=80
  typeset -g POWERLEVEL9K_DIR_MIN_COMMAND_COLUMNS=40
  typeset -g POWERLEVEL9K_DIR_MIN_COMMAND_COLUMNS_PCT=50
  typeset -g POWERLEVEL9K_DIR_HYPERLINK=false
  typeset -g POWERLEVEL9K_DIR_SHOW_WRITABLE=v3

  # ----------------------------------------------------------------------------
  # Git 状态 (抹茶绿 Clean / 奶油黄 Modified / 蜜桃橙 Untracked)
  # ----------------------------------------------------------------------------
  typeset -g POWERLEVEL9K_VCS_CLEAN_BACKGROUND=$c_green
  typeset -g POWERLEVEL9K_VCS_MODIFIED_BACKGROUND=$c_yellow
  typeset -g POWERLEVEL9K_VCS_UNTRACKED_BACKGROUND=$c_peach
  typeset -g POWERLEVEL9K_VCS_CONFLICTED_BACKGROUND=$c_red
  typeset -g POWERLEVEL9K_VCS_LOADING_BACKGROUND=$c_surface1

  typeset -g POWERLEVEL9K_VCS_BRANCH_ICON='\uF126 '
  typeset -g POWERLEVEL9K_VCS_UNTRACKED_ICON='?'

  function my_git_formatter() {
    emulate -L zsh
    if [[ -n $P9K_CONTENT ]]; then
      typeset -g my_git_format=$P9K_CONTENT
      return
    fi

    local       meta='%F{#45475a}'
    local      clean='%F{#11111b}'
    local   modified='%F{#11111b}'
    local  untracked='%F{#11111b}'
    local conflicted='%F{#d20f39}'
    local res

    if [[ -n $VCS_STATUS_LOCAL_BRANCH ]]; then
      local branch=${(V)VCS_STATUS_LOCAL_BRANCH}
      (( $#branch > 32 )) && branch[13,-13]="…"
      res+="${clean}${(g::)POWERLEVEL9K_VCS_BRANCH_ICON}${branch//\%/%%}"
    fi
    if [[ -n $VCS_STATUS_TAG && -z $VCS_STATUS_LOCAL_BRANCH ]]; then
      local tag=${(V)VCS_STATUS_TAG}
      (( $#tag > 32 )) && tag[13,-13]="…"
      res+="${meta}#${clean}${tag//\%/%%}"
    fi
    [[ -z $VCS_STATUS_LOCAL_BRANCH && -z $VCS_STATUS_TAG ]] &&
      res+="${meta}@${clean}${VCS_STATUS_COMMIT[1,8]}"
    if [[ -n ${VCS_STATUS_REMOTE_BRANCH:#$VCS_STATUS_LOCAL_BRANCH} ]]; then
      res+="${meta}:${clean}${(V)VCS_STATUS_REMOTE_BRANCH//\%/%%}"
    fi
    if [[ $VCS_STATUS_COMMIT_SUMMARY == (|*[^[:alnum:]])(wip|WIP)(|[^[:alnum:]]*) ]]; then
      res+=" ${modified}wip"
    fi
    if (( VCS_STATUS_COMMITS_AHEAD || VCS_STATUS_COMMITS_BEHIND )); then
      (( VCS_STATUS_COMMITS_BEHIND )) && res+=" ${clean}⇣${VCS_STATUS_COMMITS_BEHIND}"
      (( VCS_STATUS_COMMITS_AHEAD && !VCS_STATUS_COMMITS_BEHIND )) && res+=" "
      (( VCS_STATUS_COMMITS_AHEAD  )) && res+="${clean}⇡${VCS_STATUS_COMMITS_AHEAD}"
    fi
    (( VCS_STATUS_PUSH_COMMITS_BEHIND )) && res+=" ${clean}⇠${VCS_STATUS_PUSH_COMMITS_BEHIND}"
    (( VCS_STATUS_PUSH_COMMITS_AHEAD && !VCS_STATUS_PUSH_COMMITS_BEHIND )) && res+=" "
    (( VCS_STATUS_PUSH_COMMITS_AHEAD  )) && res+="${clean}⇢${VCS_STATUS_PUSH_COMMITS_AHEAD}"
    (( VCS_STATUS_STASHES        )) && res+=" ${clean}*${VCS_STATUS_STASHES}"
    [[ -n $VCS_STATUS_ACTION     ]] && res+=" ${conflicted}${VCS_STATUS_ACTION}"
    (( VCS_STATUS_NUM_CONFLICTED )) && res+=" ${conflicted}~${VCS_STATUS_NUM_CONFLICTED}"
    (( VCS_STATUS_NUM_STAGED     )) && res+=" ${modified}+${VCS_STATUS_NUM_STAGED}"
    (( VCS_STATUS_NUM_UNSTAGED   )) && res+=" ${modified}!${VCS_STATUS_NUM_UNSTAGED}"
    (( VCS_STATUS_NUM_UNTRACKED  )) && res+=" ${untracked}${(g::)POWERLEVEL9K_VCS_UNTRACKED_ICON}${VCS_STATUS_NUM_UNTRACKED}"
    (( VCS_STATUS_HAS_UNSTAGED == -1 )) && res+=" ${modified}─"

    typeset -g my_git_format=$res
  }
  functions -M my_git_formatter 2>/dev/null

  typeset -g POWERLEVEL9K_VCS_MAX_INDEX_SIZE_DIRTY=-1
  typeset -g POWERLEVEL9K_VCS_DISABLED_WORKDIR_PATTERN='~'
  typeset -g POWERLEVEL9K_VCS_DISABLE_GITSTATUS_FORMATTING=true
  typeset -g POWERLEVEL9K_VCS_CONTENT_EXPANSION='${$((my_git_formatter()))+${my_git_format}}'
  typeset -g POWERLEVEL9K_VCS_{STAGED,UNSTAGED,UNTRACKED,CONFLICTED,COMMITS_AHEAD,COMMITS_BEHIND}_MAX_NUM=-1
  typeset -g POWERLEVEL9K_VCS_BACKENDS=(git)

  # ----------------------------------------------------------------------------
  # 状态码 / 耗时 / 后台任务 / 语言与云原生按需胶囊
  # ----------------------------------------------------------------------------
  typeset -g POWERLEVEL9K_STATUS_EXTENDED_STATES=true
  typeset -g POWERLEVEL9K_STATUS_OK=false
  typeset -g POWERLEVEL9K_STATUS_OK_PIPE=true
  typeset -g POWERLEVEL9K_STATUS_OK_PIPE_VISUAL_IDENTIFIER_EXPANSION='✔'
  typeset -g POWERLEVEL9K_STATUS_OK_PIPE_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_STATUS_OK_PIPE_BACKGROUND=$c_green

  typeset -g POWERLEVEL9K_STATUS_ERROR=true
  typeset -g POWERLEVEL9K_STATUS_ERROR_VISUAL_IDENTIFIER_EXPANSION='✘'
  typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_STATUS_ERROR_BACKGROUND=$c_red

  typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL=true
  typeset -g POWERLEVEL9K_STATUS_VERBOSE_SIGNAME=false
  typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_VISUAL_IDENTIFIER_EXPANSION='✘'
  typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_BACKGROUND=$c_red

  typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE=true
  typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE_VISUAL_IDENTIFIER_EXPANSION='✘'
  typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE_BACKGROUND=$c_red

  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_BACKGROUND=$c_peach
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_THRESHOLD=2
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_PRECISION=1
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_FORMAT='d h m s'

  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_VERBOSE=false
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_BACKGROUND=$c_teal

  typeset -g POWERLEVEL9K_DIRENV_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_DIRENV_BACKGROUND=$c_yellow

  typeset -g POWERLEVEL9K_VIRTUALENV_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_VIRTUALENV_BACKGROUND=$c_sky
  typeset -g POWERLEVEL9K_VIRTUALENV_SHOW_PYTHON_VERSION=false
  typeset -g POWERLEVEL9K_VIRTUALENV_SHOW_WITH_PYENV=false
  typeset -g POWERLEVEL9K_VIRTUALENV_{LEFT,RIGHT}_DELIMITER=

  typeset -g POWERLEVEL9K_ANACONDA_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_ANACONDA_BACKGROUND=$c_teal

  typeset -g POWERLEVEL9K_PYENV_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_PYENV_BACKGROUND=$c_sky
  typeset -g POWERLEVEL9K_PYENV_PROMPT_ALWAYS_SHOW=false
  typeset -g POWERLEVEL9K_PYENV_SHOW_SYSTEM=true

  typeset -g POWERLEVEL9K_GOENV_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_GOENV_BACKGROUND=$c_sapphire
  typeset -g POWERLEVEL9K_GOENV_PROMPT_ALWAYS_SHOW=false

  typeset -g POWERLEVEL9K_NVM_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_NVM_BACKGROUND=$c_green
  typeset -g POWERLEVEL9K_NVM_PROMPT_ALWAYS_SHOW=false

  typeset -g POWERLEVEL9K_NODE_VERSION_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_NODE_VERSION_BACKGROUND=$c_green
  typeset -g POWERLEVEL9K_NODE_VERSION_PROJECT_ONLY=true

  typeset -g POWERLEVEL9K_GO_VERSION_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_GO_VERSION_BACKGROUND=$c_sapphire
  typeset -g POWERLEVEL9K_GO_VERSION_PROJECT_ONLY=true

  typeset -g POWERLEVEL9K_RUST_VERSION_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_RUST_VERSION_BACKGROUND=$c_peach
  typeset -g POWERLEVEL9K_RUST_VERSION_PROJECT_ONLY=true

  typeset -g POWERLEVEL9K_KUBECONTEXT_SHOW_ON_COMMAND='kubectl|helm|kubens|kubectx|oc|istioctl|kogito|k9s|helmfile|flux|fluxctl|stern|kubeseal|skaffold|kubent|kubecolor|cmctl|sparkctl'
  typeset -g POWERLEVEL9K_KUBECONTEXT_CLASSES=('*prod*' PROD '*test*' TESTING '*' DEFAULT)
  typeset -g POWERLEVEL9K_KUBECONTEXT_DEFAULT_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_KUBECONTEXT_DEFAULT_BACKGROUND=$c_mauve
  typeset -g POWERLEVEL9K_KUBECONTEXT_TESTING_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_KUBECONTEXT_TESTING_BACKGROUND=$c_yellow
  typeset -g POWERLEVEL9K_KUBECONTEXT_PROD_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_KUBECONTEXT_PROD_BACKGROUND=$c_red
  typeset -g POWERLEVEL9K_KUBECONTEXT_DEFAULT_CONTENT_EXPANSION='${P9K_KUBECONTEXT_CLOUD_CLUSTER:-${P9K_KUBECONTEXT_NAME}}${${:-/$P9K_KUBECONTEXT_NAMESPACE}:#/default}'

  typeset -g POWERLEVEL9K_TERRAFORM_SHOW_DEFAULT=false
  typeset -g POWERLEVEL9K_TERRAFORM_OTHER_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_TERRAFORM_OTHER_BACKGROUND=$c_mauve

  typeset -g POWERLEVEL9K_AWS_SHOW_ON_COMMAND='aws|awless|cdk|terraform|pulumi|terragrunt'
  typeset -g POWERLEVEL9K_AWS_DEFAULT_FOREGROUND=$c_crust
  typeset -g POWERLEVEL9K_AWS_DEFAULT_BACKGROUND=$c_peach

  # ----------------------------------------------------------------------------
  # 时间胶囊 (深灰紫底 + 薰衣草紫字)
  # ----------------------------------------------------------------------------
  typeset -g POWERLEVEL9K_TIME_FOREGROUND=$c_lavender
  typeset -g POWERLEVEL9K_TIME_BACKGROUND=$c_surface0
  typeset -g POWERLEVEL9K_TIME_FORMAT='%D{%H:%M:%S}'
  typeset -g POWERLEVEL9K_TIME_UPDATE_ON_COMMAND=false
  typeset -g POWERLEVEL9K_TIME_VISUAL_IDENTIFIER_EXPANSION='󰥔'

  typeset -g POWERLEVEL9K_TRANSIENT_PROMPT=off
  typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
  typeset -g POWERLEVEL9K_DISABLE_HOT_RELOAD=true

  (( ! $+functions[p10k] )) || p10k reload
}

typeset -g POWERLEVEL9K_CONFIG_FILE=${${(%):-%x}:a}

(( ${#p10k_config_opts} )) && setopt ${p10k_config_opts[@]}
'builtin' 'unset' 'p10k_config_opts'
