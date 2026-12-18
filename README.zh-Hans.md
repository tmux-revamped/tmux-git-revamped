<h1 align="center">tmux-git-revamped</h1>

<div align="center">

<strong>在 tmux 状态栏中显示活动窗格的 git 分支、改动和托管平台计数，且不阻塞渲染。</strong>

[English](README.md) &nbsp;|&nbsp; [日本語](README.ja.md) &nbsp;|&nbsp; 简体中文 &nbsp;|&nbsp; [繁體中文（香港）](README.zh-HK.md)

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-git-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-git-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-git-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-git-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-git-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-git-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-git-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#快速开始"><strong>快速开始</strong></a> &nbsp;|&nbsp;
  <a href="#用法">用法</a> &nbsp;|&nbsp;
  <a href="#工作原理">工作原理</a> &nbsp;|&nbsp;
  <a href="#截图">截图</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="git-revamped 显示有改动的仓库、打开分支菜单、在有改动时拒绝切换、冲突中的合并、Nerd Font 图标和 options 渲染模式" width="800">
</p>

```console
$ git-revamped branch
main#[default]
$ git-revamped show
main ~ 2 + 5 - 1 ? 3
```

**2** 个占位符、各自带颜色和图标的 **21** 种片段、**2** 种渲染模式，支持 macOS 和 Linux，需要 tmux **3.2** 或更高版本。

---

## 快速开始

### 前提条件

| 工具 | 版本 | 用途 |
| :--- | :--- | :--- |
| tmux | 3.2 或更高 | 家族的最低版本，以及 lazygit 弹出窗口 |
| git | 在 `PATH` 中 | 状态栏的所有片段 |
| gh、glab | 可选，已登录 | 托管平台片段和 browse 键 |
| lazygit | 可选 | lazygit 键 |
| ssh | 可选 | 解析远程地址中的主机别名 |
| [Nerd Font](https://www.nerdfonts.com) | 可选 | `@git_revamped_icons nerd` |
| gum | 可选 | `git-revamped` 的菜单、表格和颜色；没有它时所有命令输出纯文本 |

它运行在使用 BSD、GNU、uutils 或 BusyBox 工具的 Linux 和 macOS 上。所有读取都是 `git` 命令，所以缺少托管平台工具只会让托管平台片段为空，`git-revamped doctor` 会指出这一点。

### 安装

使用 [TPM](https://github.com/tmux-plugins/tpm) 时，把插件加入 `~/.tmux.conf`，然后按 `prefix + I`：

```tmux
set -g @plugin 'tmux-revamped/tmux-git-revamped'
```

手动安装时，克隆仓库，并在 `~/.tmux.conf` 中运行入口脚本：

```bash
git clone https://github.com/tmux-revamped/tmux-git-revamped ~/.tmux/plugins/tmux-git-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-git-revamped/git-revamped.tmux
```

请在插件加载之前设置 `status-left` 或 `status-right`。插件只在加载时替换一次其中的占位符。

在克隆目录中运行 `make install`，还会把 `git-revamped` 放到 `~/.local/bin`，把手册页和补全放到 `~/.local/share` 下。

### 验证

```bash
~/.tmux/plugins/tmux-git-revamped/bin/git-revamped doctor
```

## 用法

`#{git}` 显示活动窗格的仓库：先是分支，然后是已改文件数、新增和删除的行数、未跟踪文件、冲突文件，以及进行中的变基、合并、cherry-pick、回滚、二分查找或 am。状态栏打印 tmux 已持有的值，后台刷新让它保持最新。使用默认的 ASCII 图标时，有改动的工作区显示为：

```text
main ~ 2 + 5 - 1 ? 3
```

在仓库之外，两个占位符都不显示任何内容。分离的 HEAD 显示短提交哈希和最近的标签，而不是 `HEAD`。

| 占位符 | 输出 |
| :--- | :--- |
| `#{git}` | 活动窗格仓库的完整状态 |
| `#{git_branch}` | 仅分支名 |

把占位符放进状态栏，并开启需要的片段：

```tmux
set -g status-right '#{git} | %H:%M'
set -g @git_revamped_ahead_behind '1'
set -g @git_revamped_stash '1'
set -g @git_revamped_web '1'
```

### 片段

分支之后，每个片段都有计数、颜色和图标。第一组默认开启，其余需要手动开启。

| 类型 | 默认颜色 | `ascii` 图标 | `nerd` 字形 | 显示内容 |
| :--- | :--- | :--- | :--- | :--- |
| `changed` | yellow | `~` | `oct-diff_modified` | 已改但未暂存的文件 |
| `insertions` | green | `+` | `oct-diff_added` | 其中新增的行 |
| `deletions` | red | `-` | `oct-diff_removed` | 其中删除的行 |
| `untracked` | blue | `?` | `md-file_question_outline` | 未跟踪的文件 |
| `conflict` | red | `!` | `oct-alert` | 冲突的文件 |
| `state` | yellow | none | `oct-git_merge` | 进行中的变基、合并、cherry-pick、回滚、二分查找或 am，变基和 am 带 `X/Y` 步骤 |
| `staged` | green | `S` | `md-check_all` | 已暂存的文件，用 `@git_revamped_staged` 开启 |
| `stash` | magenta | `$` | `md-archive` | stash 的数量，用 `@git_revamped_stash` 开启 |
| `ahead` | green | `^` | `md-arrow_up` | 领先上游的提交，用 `@git_revamped_ahead_behind` 开启 |
| `behind` | yellow | `v` | `md-arrow_down` | 落后上游的提交，用 `@git_revamped_ahead_behind` 开启 |
| `commit` | blue | `@` | `oct-history` | 最近一次提交的时间，单位 `m`、`h` 或 `d`，用 `@git_revamped_last_commit` 开启 |
| `upstream` | cyan | `->` | `oct-git_compare` | 上游引用，用 `@git_revamped_upstream` 开启 |
| `noupstream` | yellow | `!` | `md-cloud_off_outline` | 分支没有上游时的 `local` |
| `divergence` | magenta | `~>` | `md-source_fork` | `HEAD` 上 `@git_revamped_base_branch` 没有的提交 |
| `worktree` | cyan | `wt` | `md-folder_multiple_outline` | 关联工作树的标志，用 `@git_revamped_worktree` 开启 |
| `submodule` | yellow | `sub` | `oct-file_submodule` | 检出与记录的提交不同的子模块，用 `@git_revamped_submodule` 开启 |
| `clean` | green | `ok` | `md-check` | 没有修改也没有未跟踪文件时的标志，用 `@git_revamped_clean` 开启 |
| `pr` | cyan | `PR` | `oct-git_pull_request` | 未关闭的拉取请求，用 `@git_revamped_web` 开启 |
| `review` | magenta | `R` | `oct-eye` | 评审请求，用 `@git_revamped_web` 开启 |
| `issue` | blue | `I` | `oct-issue_opened` | 分配给你的议题，用 `@git_revamped_web` 开启 |
| `bug` | red | `B` | `fa-bug` | 带 `bug` 标签的已分配议题，用 `@git_revamped_web` 开启 |

### 托管平台片段

把 `@git_revamped_web` 设为 `1` 后，状态栏会加上未关闭的拉取请求、评审请求、分配给你的议题和当前分支的 CI 状态。GitHub 通过 `gh`，GitLab 通过 `glab`，命令在活动窗格的仓库中运行。在 GitHub 上，带 `bug` 标签的已分配议题单独成为一个片段，并从议题计数中扣除。GitHub 的列表最多请求 1000 项，GitLab 的列表最多读取 10 页、每页 100 项。

托管平台从 `remote.origin.url` 读取。像 `git@github-work:tmux-revamped/tmux-git-revamped.git` 这样的 SSH 主机别名会通过 `ssh -G` 解析。在 GitHub 上，账号依次取：项目的 `user.email` 是 GitHub 的 noreply 地址时其中的登录名，然后是仓库所有者在 `@git_revamped_gh_accounts` 中的条目，最后是当前的 `gh` 账号。令牌来自 `gh auth token --user <account>`，所以每个账号都必须已登录 `gh`。

运行超过 10 秒的托管平台调用会被终止，屏幕上保留上一次的计数。每次刷新都会调用托管平台的 API，所以 `@git_revamped_web_interval` 决定调用的频率。

### 渲染模式

默认情况下，每个占位符变成带窗格文件夹的 `#()` 调用，由 tmux 在状态栏重绘时重新运行。把 `@git_revamped_render` 设为 `options` 后，每个占位符变成类似 `#{E:@git_revamped_out_status}` 的选项读取。每个服务器随后有一个后台进程，每隔 `@git_revamped_interval` 秒遍历所有窗格，并把每个窗格的值写成窗格选项，所以切换窗格会立刻显示该窗格的仓库。仓库之外的窗格保留最后一个值。

```tmux
set -g @git_revamped_render 'options'
```

### 状态栏宽度

较窄的客户端先绘制较短形式的 `#{git}` 和 `#{git_branch}`，再把它们隐藏，所以拥挤的状态栏也能放得下，就像网页适配手机、平板和桌面一样。中等形式下，`#{git}` 是带领先和落后数以及变更计数的分支，不含服务商片段；紧凑形式下，它是截断到 16 个字符的分支，工作树有任何变更时后面加一个 `*`。`#{git_branch}` 在中等宽度下保持完整分支，在紧凑宽度下截断到 16 个字符。默认两个层级都保留两个占位符，在 `@git_revamped_compact` 中只列出 `branch` 则在紧凑宽度下隐藏 `#{git}`。tmux 在绘制时为每个客户端选择形式，所以不会启动任何进程。客户端比共享选项 `@revamped_breakpoints`（默认 `120 200`）中较大的宽度窄时，只显示 `@git_revamped_medium` 列出的占位符；比较小的宽度窄时，只显示 `@git_revamped_compact` 列出的占位符。名称是 `#{git}` 的 `status` 和 `#{git_branch}` 的 `branch`。`all` 保留全部，`off` 一个也不保留，把 `@revamped_breakpoints` 设为 `off` 则在任何宽度下都显示全部占位符。

```tmux
set -g @revamped_breakpoints '100 180'
set -g @git_revamped_compact 'branch'
```

### 样式和图标

每个片段读取 `@git_revamped_<kind>_color` 和 `@git_revamped_<kind>_icon`，分支读取 `@git_revamped_branch_color` 和 `@git_revamped_branch_icon`，两者默认都为空。把图标设为 `off` 只显示值；只由图标构成的标志设为 `off` 时，该片段被省略。`@git_revamped_before` 和 `@git_revamped_after` 在状态不为空时包住整个状态，`@git_revamped_reset` 结束每个片段。颜色是 16 个 ANSI 名称，所以跟随终端主题。

CI 状态有自己的选项。`@git_revamped_ci_pass_color`、`@git_revamped_ci_fail_color` 和 `@git_revamped_ci_pending_color` 默认是绿、红和黄。`@git_revamped_ci_<status>_icon` 默认是 `CI` 或 Nerd Font 字形，`@git_revamped_ci_<status>_label` 默认是状态名；设为 `off` 即去掉其中之一。

空的 tmux 选项表示默认值，所以隐藏图标、标签或 reset 只能用 `off`。要让片段不带颜色，把它的颜色设为 `#[default]`。

### 主题颜色

下面是在仓库之外会消失的 Catppuccin 药丸样式，它在状态前后打开和关闭，并让背景贯穿各个片段：

```tmux
set -g @git_revamped_before "#[fg=#{@thm_peach}]#{@catppuccin_status_left_separator}#[fg=#{@thm_crust},bg=#{@thm_peach}]\U000f02a2 #{@catppuccin_status_middle_separator}#[fg=#{@thm_fg},bg=#{@thm_surface_0}] "
set -g @git_revamped_after '#[fg=#{@thm_surface_0}]#{@catppuccin_status_right_separator}'
set -g @git_revamped_reset '#[fg=#{@thm_fg}]'
```

这些调色板把每组颜色对应到主题。每个值放进样式里，例如 `set -g @git_revamped_insertions_color '#[fg=#a6e3a1]'`。

| 主题 | insertions、ahead | changed、behind | deletions、bug | untracked、commit、issue | pr | stash、review |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Catppuccin Mocha | `#a6e3a1` | `#f9e2af` | `#f38ba8` | `#89b4fa` | `#94e2d5` | `#cba6f7` |
| Dracula | `#50fa7b` | `#f1fa8c` | `#ff5555` | `#bd93f9` | `#8be9fd` | `#ff79c6` |
| Nord | `#a3be8c` | `#ebcb8b` | `#bf616a` | `#81a1c1` | `#88c0d0` | `#b48ead` |
| Gruvbox Dark | `#b8bb26` | `#fabd2f` | `#fb4934` | `#83a598` | `#8ec07c` | `#d3869b` |
| Tokyo Night | `#9ece6a` | `#e0af68` | `#f7768e` | `#7aa2f7` | `#7dcfff` | `#bb9af7` |
| Solarized Dark | `#859900` | `#b58900` | `#dc322f` | `#268bd2` | `#2aa198` | `#d33682` |

### 命令

| 命令 | 作用 |
| :--- | :--- |
| `git-revamped apply` | 立即绑定按键并填充占位符；tmux 加载插件时由入口脚本运行 |
| `git-revamped list` | 打印 `apply` 将发送的每条命令，不做任何更改；`--json` 输出一个对象 |
| `git-revamped status [FORM] [DIR]` | 打印文件夹（默认当前文件夹）的缓存状态，给出 `medium` 或 `compact` 时打印该形式，缓存过旧时启动刷新；状态栏运行它 |
| `git-revamped branch [FORM] [DIR]` | 打印文件夹的分支，`compact` 形式截断到 16 个字符；`#{git_branch}` 占位符运行它 |
| `git-revamped show [DIR]` | 立即读取文件夹并打印其状态，在终端上去掉 tmux 样式 |
| `git-revamped refresh [DIR]` | 立即读取文件夹并缓存其状态 |
| `git-revamped menu [DIR]` | 在 tmux 中打开分支菜单；菜单键运行它 |
| `git-revamped checkout DIR BRANCH` | 把文件夹切换到某个分支；菜单运行它 |
| `git-revamped lazygit [DIR]` | 在以该文件夹为根的弹出窗口中打开 lazygit；lazygit 键运行它 |
| `git-revamped browse [DIR]` | 通过 `gh browse` 或 `glab repo view --web` 在浏览器中打开仓库页面；browse 键运行它 |
| `git-revamped daemon` | 为 `options` 渲染模式在每个周期发布所有窗格的状态；`apply` 会启动它 |
| `git-revamped doctor [DIR]` | 每个依赖一行：tmux、弹出窗口、git、gh、glab、lazygit、ssh、文件夹及其托管平台、设置、按键、gum 和核心工具 |
| `git-revamped version` | 版本，然后是 tmux 版本 |
| `git-revamped help` | 帮助页面；`man git-revamped` 记录相同的命令和设置 |
| `git-revamped` | 在终端中显示菜单 |

## 配置

每个选项也可以作为带连字符的命令选项使用，例如 `--interval 2`，也可以作为环境变量使用，例如 `GIT_REVAMPED_INTERVAL`；命令行优先于环境变量，环境变量优先于 tmux 选项。空的 tmux 选项表示默认值。`doctor` 会指出持有插件不认识的值的设置。传给 `apply` 的设置会随每个按键和每次状态调用一起传递。

### 状态

| 选项 | 默认值 | 含义 |
| :--- | :--- | :--- |
| `@git_revamped_render` | `jobs` | jobs 或 options；`options` 切换到上面说明的渲染模式 |
| `@git_revamped_medium` | `status branch` | 宽度在两个断点之间的客户端显示的占位符，或 `all`、`off` |
| `@git_revamped_compact` | `status branch` | 比较小的断点更窄的客户端显示的占位符，或 `all`、`off` |
| `@revamped_breakpoints` | `120 200` | 选择完整、中等和紧凑形式的两个宽度（列数），整个家族共用；`off` 保持完整形式 |
| `@git_revamped_interval` | `5` | 缓存状态保持新鲜的秒数，以及 options 模式进程的周期 |
| `@git_revamped_max_branch` | `25` | 分支名保留的字符数，超出后以 `...` 结尾 |
| `@git_revamped_untracked` | `1` | `0` 隐藏未跟踪计数 |
| `@git_revamped_staged` | `0` | `1` 显示已暂存计数 |
| `@git_revamped_conflict` | `1` | `0` 隐藏冲突计数 |
| `@git_revamped_state` | `1` | `0` 隐藏变基、合并、cherry-pick、回滚、二分查找或 am 的标签；变基和 am 显示 `X/Y` 步骤 |
| `@git_revamped_stash` | `0` | `1` 显示 stash 计数 |
| `@git_revamped_ahead_behind` | `0` | `1` 显示领先和落后上游的提交 |
| `@git_revamped_upstream` | `0` | `1` 显示上游引用，分支没有上游时显示 `local` |
| `@git_revamped_base_branch` | empty | 如 `main` 的分支；显示 `HEAD` 上不在其中的提交 |
| `@git_revamped_worktree` | `0` | `1` 标记关联工作树 |
| `@git_revamped_submodule` | `0` | `1` 显示检出与记录提交不同的子模块数量 |
| `@git_revamped_last_commit` | `0` | `1` 显示最近一次提交的时间，单位 `m`、`h` 或 `d` |
| `@git_revamped_clean` | `0` | `1` 在没有修改也没有未跟踪文件时显示标志 |
| `@git_revamped_autofetch` | `0` | `1` 在后台运行 `git fetch --prune --tags`，让领先和落后保持最新 |
| `@git_revamped_autofetch_interval` | `5` | 同一仓库两次后台 fetch 之间的分钟数 |

### 托管平台

| 选项 | 默认值 | 含义 |
| :--- | :--- | :--- |
| `@git_revamped_web` | `0` | `1` 加入托管平台片段 |
| `@git_revamped_web_interval` | `300` | 托管平台片段保持缓存的秒数 |
| `@git_revamped_web_zero` | `1` | `0` 隐藏为零的托管平台计数 |
| `@git_revamped_ci` | `1` | `0` 从托管平台片段中去掉 CI 状态 |
| `@git_revamped_gh_accounts` | empty | 以空格分隔的 `owner=account` 对，指定某个仓库所有者使用的 `gh` 账号 |

### 按键

| 选项 | 默认值 | 含义 |
| :--- | :--- | :--- |
| `@git_revamped_key_menu` | `M-v` | 分支菜单的按键；`off` 不绑定任何键 |
| `@git_revamped_key_lazygit` | unset | lazygit 操作的按键；`off` 不绑定任何键 |
| `@git_revamped_key_browse` | unset | browse 操作的按键；`off` 不绑定任何键 |

### 外观

| 选项 | 默认值 | 含义 |
| :--- | :--- | :--- |
| `@git_revamped_before` | empty | 仅在状态不为空时放在状态之前的格式 |
| `@git_revamped_after` | empty | 仅在状态不为空时放在状态之后的格式 |
| `@git_revamped_reset` | `#[default]` | 结束每个片段的样式；`off` 不结束任何内容，只用 `#[fg=...]` 会保留 `@git_revamped_before` 设置的背景 |
| `@git_revamped_icons` | `ascii` | 默认图标集：`ascii` 或 `nerd` |

### 内部状态

插件自己写这些选项，请不要设置它们。

| 选项 | 内容 |
| :--- | :--- |
| `@git_revamped_published` | 状态栏使用的占位符，加载时记录，使 options 渲染模式只发布这些 |
| `@git_revamped_out_status`, `@git_revamped_out_branch` | options 渲染模式下保存各窗格渲染值的窗格选项 |
| `@git_revamped_ticker_pid` | options 模式后台进程的进程 ID |
| `@git_revamped_option_names` | 后台进程每个周期用一次调用读取的选项名 |
| `@git_revamped_status_*`, `@git_revamped_web_status_*`, `@git_revamped_fetch_status_*` | 每个仓库的缓存状态、托管平台计数和最近一次 fetch 的时间，以路径校验和为键，附带 `_ts` 和 `_lock` |

## 快捷键

| 按键 | 操作 | 默认 |
| :--- | :--- | :--- |
| `prefix + M-v` | 分支菜单：列出本地分支并切换到所选分支，工作区有改动时拒绝切换 | 已绑定 |
| `@git_revamped_key_lazygit` | 在以窗格文件夹为根的 90% 弹出窗口中打开 lazygit | 未绑定 |
| `@git_revamped_key_browse` | 通过 `gh browse` 或 `glab repo view --web` 在浏览器中打开仓库 | 未绑定 |

`M-v` 是这个插件在家族按键分配中的位置，因为 `g` 已被占用，所以取版本控制之意。`@git_revamped_key_menu` 可以指定另一个键，`off` 则不绑定任何键。默认键已被其他东西占用时保持原样，`git-revamped doctor` 会指出这一点。只有窗格在仓库内且所需工具已安装时，每个操作才会运行；否则按键会用 tmux 消息说明原因，`gh` 或 `glab` 打不开页面时也一样。

```tmux
set -g @git_revamped_key_lazygit 'G'
set -g @git_revamped_key_browse 'B'
```

<a id="工作原理"></a>

## 工作原理

[`git-revamped.tmux`](git-revamped.tmux) 在 tmux 加载插件时运行一次。它把 `status-left` 和 `status-right` 用到的占位符记录在 `@git_revamped_published` 中，然后把每个占位符替换为带窗格文件夹的 [`bin/git-revamped`](bin/git-revamped) 调用；在 `options` 模式下则替换为选项读取，并启动后台进程。

在默认模式下，每次调用立即打印该文件夹的缓存。缓存比 `@git_revamped_interval` 旧时，调用会在后台启动刷新并加锁，所以一个文件夹同一时间只有一次刷新在运行。一次刷新只读一次 `git status -b --porcelain`，而 numstat、stash 列表、子模块状态、最近提交时间和与基准分支的距离，只在对应片段开启时才读取，全部带 `--no-optional-locks`。缓存存放在以文件夹校验和为键的 tmux 选项中，所以渲染从不等待。由于 tmux 为每个新路径启动新的作业，当前台程序在另一个目录工作时，片段会在该作业完成前显示为空。

托管平台片段与状态分开缓存。每次 `gh` 或 `glab` 调用都在后台运行，输出写入临时文件，一个辅助进程在 10 秒后结束它。分支、标签和上游的名称在到达状态栏之前，每个 `#` 都会加倍，所以像 `fix/#(cmd)` 这样的名称会按原样显示。读取、片段和缓存在 [`lib/git.sh`](lib/git.sh) 中，设置表在 [`lib/state.sh`](lib/state.sh) 中。

<a id="截图"></a>

## 截图

<details>
<summary>所有截图，用 <code>make screens</code> 在真实的 tmux 中录制，每个按键都显示在状态栏上</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/status.png" alt="git-revamped: 有改动、上游和 stash 的仓库的状态栏"><br><sub>有改动、上游和 stash 的仓库的状态栏, 来自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="git-revamped: prefix M-v 列出分支，Enter 切换到所选分支"><br><sub>prefix M-v 列出分支，Enter 切换到所选分支, 来自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/dirty.png" alt="git-revamped: 工作区有改动时，prefix M-v 拒绝切换"><br><sub>工作区有改动时，prefix M-v 拒绝切换, 来自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/state.png" alt="git-revamped: 冲突中的合并，以及冲突的文件"><br><sub>冲突中的合并，以及冲突的文件, 来自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/icons.png" alt="git-revamped: @git_revamped_icons 设为 nerd"><br><sub><code>@git_revamped_icons</code> 设为 <code>nerd</code>, 来自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/options.png" alt="git-revamped: @git_revamped_render 设为 options"><br><sub><code>@git_revamped_render</code> 设为 <code>options</code>, 来自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/staged.png" alt="git-revamped: @git_revamped_staged 设为 1"><br><sub><code>@git_revamped_staged</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/stash.png" alt="git-revamped: @git_revamped_stash 设为 1"><br><sub><code>@git_revamped_stash</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ahead-behind.png" alt="git-revamped: @git_revamped_ahead_behind 设为 1"><br><sub><code>@git_revamped_ahead_behind</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/upstream.png" alt="git-revamped: @git_revamped_upstream 设为 1"><br><sub><code>@git_revamped_upstream</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/last-commit.png" alt="git-revamped: @git_revamped_last_commit 设为 1"><br><sub><code>@git_revamped_last_commit</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/untracked-off.png" alt="git-revamped: @git_revamped_untracked 设为 0"><br><sub><code>@git_revamped_untracked</code> 设为 <code>0</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/merge.png" alt="git-revamped: 进行中的合并及其状态"><br><sub>进行中的合并及其状态, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/conflict-off.png" alt="git-revamped: @git_revamped_conflict 设为 0"><br><sub><code>@git_revamped_conflict</code> 设为 <code>0</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/rebase.png" alt="git-revamped: 进行中的变基及其步骤"><br><sub>进行中的变基及其步骤, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/detached.png" alt="git-revamped: 分离的 HEAD 显示短哈希和最近的标签"><br><sub>分离的 HEAD 显示短哈希和最近的标签, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/worktree.png" alt="git-revamped: @git_revamped_worktree 设为 1"><br><sub><code>@git_revamped_worktree</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/submodule.png" alt="git-revamped: @git_revamped_submodule 设为 1"><br><sub><code>@git_revamped_submodule</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/base.png" alt="git-revamped: @git_revamped_base_branch 设为 origin/main"><br><sub><code>@git_revamped_base_branch</code> 设为 <code>origin/main</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/clean.png" alt="git-revamped: @git_revamped_clean 设为 1"><br><sub><code>@git_revamped_clean</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/max-branch.png" alt="git-revamped: @git_revamped_max_branch 设为 12"><br><sub><code>@git_revamped_max_branch</code> 设为 <code>12</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/escape.png" alt="git-revamped: 分支名中的 # 按原样显示"><br><sub>分支名中的 # 按原样显示, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/branch-style.png" alt="git-revamped: @git_revamped_branch_color 和 @git_revamped_branch_icon"><br><sub><code>@git_revamped_branch_color</code> 和 <code>@git_revamped_branch_icon</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/colors.png" alt="git-revamped: 已改文件和新增行使用各自的颜色和图标"><br><sub>已改文件和新增行使用各自的颜色和图标, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/off.png" alt="git-revamped: @git_revamped_untracked_icon 设为 off"><br><sub><code>@git_revamped_untracked_icon</code> 设为 <code>off</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/wrap.png" alt="git-revamped: @git_revamped_before、@git_revamped_after 和 @git_revamped_reset"><br><sub><code>@git_revamped_before</code>、<code>@git_revamped_after</code> 和 <code>@git_revamped_reset</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/branch-only.png" alt="git-revamped: #{git_branch} 只显示分支"><br><sub><code>#{git_branch}</code> 只显示分支, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/web.png" alt="git-revamped: @git_revamped_web 设为 1"><br><sub><code>@git_revamped_web</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/web-zero.png" alt="git-revamped: @git_revamped_web_zero 设为 0"><br><sub><code>@git_revamped_web_zero</code> 设为 <code>0</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/ci-fail.png" alt="git-revamped: 检查失败时的 CI 状态"><br><sub>检查失败时的 CI 状态, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ci-pending.png" alt="git-revamped: 检查等待中的 CI 状态"><br><sub>检查等待中的 CI 状态, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/ci-style.png" alt="git-revamped: CI 状态使用自己的颜色，文字设为 off"><br><sub>CI 状态使用自己的颜色，文字设为 off, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ci-off.png" alt="git-revamped: @git_revamped_ci 设为 0"><br><sub><code>@git_revamped_ci</code> 设为 <code>0</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/gh-accounts.png" alt="git-revamped: @git_revamped_gh_accounts 设为 tmux-revamped=work"><br><sub><code>@git_revamped_gh_accounts</code> 设为 <code>tmux-revamped=work</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/gitlab.png" alt="git-revamped: 通过 glab 显示 GitLab 的合并请求、评审、议题和流水线"><br><sub>通过 glab 显示 GitLab 的合并请求、评审、议题和流水线, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/outside.png" alt="git-revamped: 在仓库之外按 prefix M-v 会给出提示"><br><sub>在仓库之外按 prefix M-v 会给出提示, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/lazygit.png" alt="git-revamped: prefix G 在弹出窗口中以该文件夹为根打开 lazygit"><br><sub>prefix G 在弹出窗口中以该文件夹为根打开 lazygit, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/browse.png" alt="git-revamped: prefix B 通过 gh 打开仓库页面"><br><sub>prefix B 通过 gh 打开仓库页面, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/browse-error.png" alt="git-revamped: gh 失败时，prefix B 会给出提示"><br><sub>gh 失败时，prefix B 会给出提示, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/autofetch.png" alt="git-revamped: @git_revamped_autofetch 设为 1"><br><sub><code>@git_revamped_autofetch</code> 设为 <code>1</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/custom-key.png" alt="git-revamped: @git_revamped_key_menu 设为 b"><br><sub><code>@git_revamped_key_menu</code> 设为 <code>b</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status-command.png" alt="git-revamped: status and branch"><br><sub><code>status and branch</code>, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/show.png" alt="git-revamped: show"><br><sub><code>show</code>, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/refresh.png" alt="git-revamped: refresh"><br><sub><code>refresh</code>, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/list.png" alt="git-revamped: list"><br><sub><code>list</code>, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/json.png" alt="git-revamped: list --json"><br><sub><code>list --json</code>, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="git-revamped: doctor"><br><sub><code>doctor</code>, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu-start.png" alt="git-revamped: 菜单"><br><sub>菜单, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/menu-show.png" alt="git-revamped: 菜单中的文件夹状态"><br><sub>菜单中的文件夹状态, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/accent.png" alt="git-revamped: GIT_REVAMPED_ACCENT"><br><sub><code>GIT_REVAMPED_ACCENT</code>, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/plain-menu.png" alt="git-revamped: 没有 gum 的菜单"><br><sub>没有 gum 的菜单, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/plain-doctor.png" alt="git-revamped: 没有 gum 时从菜单运行 doctor"><br><sub>没有 gum 时从菜单运行 doctor, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/version.png" alt="git-revamped: 版本"><br><sub>版本, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/error.png" alt="git-revamped: 未知命令"><br><sub>未知命令, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/themes.png" alt="git-revamped: 六种主题的标题"><br><sub>六种主题的标题, 来自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="git-revamped: 帮助页面"><br><sub>帮助页面, 来自 <code>help.tape</code></sub></td>
</tr>
</table>

录制运行的是真实的插件和 tmux，使用远程地址为本仓库自身地址的演示仓库。`gh`、`glab` 和 `lazygit` 由小脚本代替，所以托管平台的计数和 lazygit 的画面来自这些脚本。

</details>

## 可移植性

插件使用 POSIX `sh`。CI 在下面每一行上运行所有测试套件。

| Shell | 状态 |
| :--- | :--- |
| `dash`，macOS 上的 `/bin/sh` | 支持 |
| `bash` 3.2 和 5.x，系统自带的 `zsh` 和 Homebrew 的 `zsh` | 支持 |

| 系统 | 状态 |
| :--- | :--- |
| macOS | Apple Silicon 上的 Tahoe，使用系统自带工具、Homebrew 的 GNU 工具和 Homebrew 的 uutils |
| Linux | x86_64 和 arm64 上的 Ubuntu 26.04，使用 GNU coreutils、uutils 和 BusyBox |

## 开发

| 命令 | 运行内容 |
| :--- | :--- |
| `make fmt` | 对每个脚本运行 shfmt `-i 2` |
| `make lint` | shfmt、ShellCheck、mandoc、yamllint 和 actionlint，要求零问题 |
| `make test` | 在系统 `sh` 下运行 bats 套件 |
| `make test-all` | 在所有已安装的 shell 下运行套件，macOS 上包括 bash 和 zsh 的两种构建 |
| `make test-linux` | 在 Ubuntu 容器中运行套件 |
| `make coverage` | 在这台 Mac 和 Ubuntu 容器中运行 bashcov，合并后以 100% 为门槛 |
| `make screens` | 用 VHS 在 tmux 中从真实插件录制上面的截图，在 macOS 上运行 |
| `make install` | 把命令、手册页和补全安装到 `PREFIX` 下 |

在 macOS 上，`brew bundle` 会根据 [`Brewfile`](Brewfile) 安装这些目标用到的所有工具。

提交遵循 Conventional Commits 格式，并直接进入 `main`。`main` 上的 `ci` 通过后，`release.yml` 运行 semantic-release：自上一个标签以来只要有 `feat` 或 `fix`，就会发布版本、写入版本常量，并把说明加入 [`CHANGELOG.md`](CHANGELOG.md)。

## 许可证

[MIT](LICENSE)，copyright Gustavo Franco。

<!-- family:begin -->

## tmux-revamped 插件家族

这个插件是 tmux-revamped 插件家族的一员。每个成员都带有 [`FAMILY.md`](FAMILY.md) 中相同的约定和相同的共享库，并且设计为一起安装：没有成员占用另一个成员占用的按键或 tmux 选项。

在一个成员中发现的缺陷，要在全部成员中排查之后才算修复完成。

| 成员 | 功能 |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | 编辑并保存 tmux 配置后，它会自动重新加载，无需按键，也无需命令 |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | 在 tmux 状态栏显示电池状态，从不阻塞状态栏渲染 |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | 在 tmux 状态栏显示每个已连接的蓝牙设备及其电量，不阻塞渲染 |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | 在 tmux 状态栏显示 CPU 负载、温度和频率，从不阻塞渲染 |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | 在 tmux 状态栏显示磁盘用量，从不阻塞状态栏渲染 |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | 用 fzf 从屏幕上挑选 URL、路径、哈希或任意其他词元，并输入到光标处，全部用纯 shell 实现 |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | 在弹出窗口中的 fzf 选择器里切换、关闭、重命名或创建 tmux 会话、窗口和窗格 |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | **本插件**，在 tmux 状态栏中显示活动窗格的 git 分支、改动和托管平台计数，且不阻塞渲染 |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | 在 tmux 状态栏中显示 NVIDIA、AMD、Intel 和 Apple GPU 的负载、温度、频率、功耗和显存 |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | 在 tmux 状态栏中显示当前的 Kubernetes 上下文和命名空间，不依赖 kubectl，直接解析 kubeconfig |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | 在弹出窗口或新窗口中启动任意 TUI 应用，从当前窗格的目录开始，每个应用可配置一个按键 |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | 将任意窗格保存到文件：实时日志、完整回滚缓冲区或一次性截图 |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | 在 tmux 状态栏显示正在播放的曲目，从不阻塞状态栏渲染 |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | 在 tmux 状态栏显示网络吞吐量，从不阻塞渲染 |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | tmux 的窗格和窗口管理按键，适配 tmux 版本，兼容 vim，每个 prefix 按键都可禁用 |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | 保存 tmux 的所有会话、窗口和窗格，按定时器自动保存，并在重启后全部恢复 |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | tmux-revamped 插件的起点：共享库、bats 测试框架和 CI |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | tmux 状态栏中的番茄钟计时器，所有状态都保存在 tmux 选项中，不使用临时文件 |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | 在 tmux 状态栏显示内存、交换空间和内存压力，在后台采样，渲染从不等待 |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | 用鼠标在 tmux 状态栏上拖动窗口标签来移动该窗口 |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | 将鼠标滚轮交给能自行滚动的应用，其他情况下进入 tmux 复制模式 |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | 按 tmux 版本和终端区分的合理默认设置，不改动你自己设置的选项 |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | tmux 的平铺窗口管理：八种布局，包括 BSP dwindle 和 spiral，并支持撤销布局 |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | 状态栏中的本地时钟和世界时钟，按一天中的时段着色，并提供倒计时和夏令时提醒 |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | 在后台从 wttr.in 获取天气并显示在状态栏，状态栏无需等待 |

<!-- family:end -->
