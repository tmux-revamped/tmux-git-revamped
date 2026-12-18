<h1 align="center">tmux-git-revamped</h1>

<div align="center">

<strong>在 tmux 狀態列顯示當前窗格的 git 分支、改動和託管平台數目，而不會阻塞顯示。</strong>

[English](README.md) &nbsp;|&nbsp; [日本語](README.ja.md) &nbsp;|&nbsp; [简体中文](README.zh-Hans.md) &nbsp;|&nbsp; 繁體中文（香港）

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-git-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-git-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-git-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-git-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-git-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-git-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-git-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#快速開始"><strong>快速開始</strong></a> &nbsp;|&nbsp;
  <a href="#用法">用法</a> &nbsp;|&nbsp;
  <a href="#運作原理">運作原理</a> &nbsp;|&nbsp;
  <a href="#截圖">截圖</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="git-revamped 顯示有改動的倉庫、開啟分支選單、在有改動時拒絕切換、衝突中的合併、Nerd Font 圖示和 options 繪製模式" width="800">
</p>

```console
$ git-revamped branch
main#[default]
$ git-revamped show
main ~ 2 + 5 - 1 ? 3
```

**2** 個預留位置、各自帶顏色和圖示的 **21** 種片段、**2** 種繪製模式，支援 macOS 和 Linux，需要 tmux **3.2** 或更新版本。

---

## 快速開始

### 前提條件

| 工具 | 版本 | 用途 |
| :--- | :--- | :--- |
| tmux | 3.2 或更新 | 家族的最低版本，以及 lazygit 彈出視窗 |
| git | 在 `PATH` 中 | 狀態列的所有片段 |
| gh、glab | 可選，已登入 | 託管平台片段和 browse 鍵 |
| lazygit | 可選 | lazygit 鍵 |
| ssh | 可選 | 解析遠端位址中的主機別名 |
| [Nerd Font](https://www.nerdfonts.com) | 可選 | `@git_revamped_icons nerd` |
| gum | 可選 | `git-revamped` 的選單、表格和顏色；沒有它時所有指令輸出純文字 |

它運行在使用 BSD、GNU、uutils 或 BusyBox 工具的 Linux 和 macOS 上。所有讀取都是 `git` 指令，所以缺少託管平台工具只會讓託管平台片段為空，`git-revamped doctor` 會指出這一點。

### 安裝

使用 [TPM](https://github.com/tmux-plugins/tpm) 時，把外掛加入 `~/.tmux.conf`，然後按 `prefix + I`：

```tmux
set -g @plugin 'tmux-revamped/tmux-git-revamped'
```

手動安裝時，複製倉庫，並在 `~/.tmux.conf` 中執行入口腳本：

```bash
git clone https://github.com/tmux-revamped/tmux-git-revamped ~/.tmux/plugins/tmux-git-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-git-revamped/git-revamped.tmux
```

請在外掛載入之前設定 `status-left` 或 `status-right`。外掛只在載入時替換一次其中的預留位置。

在複製目錄中執行 `make install`，還會把 `git-revamped` 放到 `~/.local/bin`，把手冊頁和補全放到 `~/.local/share` 下。

### 驗證

```bash
~/.tmux/plugins/tmux-git-revamped/bin/git-revamped doctor
```

## 用法

`#{git}` 顯示當前窗格的倉庫：先是分支，然後是已改檔案數、新增和刪除的行數、未追蹤檔案、衝突檔案，以及進行中的變基、合併、cherry-pick、還原、二分查找或 am。狀態列列印 tmux 已持有的值，背景更新讓它保持最新。使用預設的 ASCII 圖示時，有改動的工作區顯示為：

```text
main ~ 2 + 5 - 1 ? 3
```

在倉庫之外，兩個預留位置都不顯示任何內容。分離的 HEAD 顯示短提交雜湊和最近的標籤，而不是 `HEAD`。

| 預留位置 | 輸出 |
| :--- | :--- |
| `#{git}` | 當前窗格倉庫的完整狀態 |
| `#{git_branch}` | 僅分支名 |

把預留位置放進狀態列，並開啟需要的片段：

```tmux
set -g status-right '#{git} | %H:%M'
set -g @git_revamped_ahead_behind '1'
set -g @git_revamped_stash '1'
set -g @git_revamped_web '1'
```

### 片段

分支之後，每個片段都有計數、顏色和圖示。第一組預設開啟，其餘需要手動開啟。

| 類型 | 預設顏色 | `ascii` 圖示 | `nerd` 字形 | 顯示內容 |
| :--- | :--- | :--- | :--- | :--- |
| `changed` | yellow | `~` | `oct-diff_modified` | 已改但未暫存的檔案 |
| `insertions` | green | `+` | `oct-diff_added` | 其中新增的行 |
| `deletions` | red | `-` | `oct-diff_removed` | 其中刪除的行 |
| `untracked` | blue | `?` | `md-file_question_outline` | 未追蹤的檔案 |
| `conflict` | red | `!` | `oct-alert` | 衝突的檔案 |
| `state` | yellow | none | `oct-git_merge` | 進行中的變基、合併、cherry-pick、還原、二分查找或 am，變基和 am 帶 `X/Y` 步驟 |
| `staged` | green | `S` | `md-check_all` | 已暫存的檔案，用 `@git_revamped_staged` 開啟 |
| `stash` | magenta | `$` | `md-archive` | stash 的數目，用 `@git_revamped_stash` 開啟 |
| `ahead` | green | `^` | `md-arrow_up` | 領先上游的提交，用 `@git_revamped_ahead_behind` 開啟 |
| `behind` | yellow | `v` | `md-arrow_down` | 落後上游的提交，用 `@git_revamped_ahead_behind` 開啟 |
| `commit` | blue | `@` | `oct-history` | 最近一次提交的時間，單位 `m`、`h` 或 `d`，用 `@git_revamped_last_commit` 開啟 |
| `upstream` | cyan | `->` | `oct-git_compare` | 上游引用，用 `@git_revamped_upstream` 開啟 |
| `noupstream` | yellow | `!` | `md-cloud_off_outline` | 分支沒有上游時的 `local` |
| `divergence` | magenta | `~>` | `md-source_fork` | `HEAD` 上 `@git_revamped_base_branch` 沒有的提交 |
| `worktree` | cyan | `wt` | `md-folder_multiple_outline` | 關聯工作樹的標誌，用 `@git_revamped_worktree` 開啟 |
| `submodule` | yellow | `sub` | `oct-file_submodule` | 檢出與記錄的提交不同的子模組，用 `@git_revamped_submodule` 開啟 |
| `clean` | green | `ok` | `md-check` | 沒有修改也沒有未追蹤檔案時的標誌，用 `@git_revamped_clean` 開啟 |
| `pr` | cyan | `PR` | `oct-git_pull_request` | 未關閉的拉取請求，用 `@git_revamped_web` 開啟 |
| `review` | magenta | `R` | `oct-eye` | 評審請求，用 `@git_revamped_web` 開啟 |
| `issue` | blue | `I` | `oct-issue_opened` | 分配給你的議題，用 `@git_revamped_web` 開啟 |
| `bug` | red | `B` | `fa-bug` | 帶 `bug` 標籤的已分配議題，用 `@git_revamped_web` 開啟 |

### 託管平台片段

把 `@git_revamped_web` 設為 `1` 後，狀態列會加上未關閉的拉取請求、評審請求、分配給你的議題和當前分支的 CI 狀態。GitHub 透過 `gh`，GitLab 透過 `glab`，指令在當前窗格的倉庫中執行。在 GitHub 上，帶 `bug` 標籤的已分配議題單獨成為一個片段，並從議題數目中扣除。GitHub 的清單最多請求 1000 項，GitLab 的清單最多讀取 10 頁、每頁 100 項。

託管平台從 `remote.origin.url` 讀取。像 `git@github-work:tmux-revamped/tmux-git-revamped.git` 這樣的 SSH 主機別名會透過 `ssh -G` 解析。在 GitHub 上，帳號依次取：專案的 `user.email` 是 GitHub 的 noreply 位址時其中的登入名，然後是倉庫擁有者在 `@git_revamped_gh_accounts` 中的項目，最後是目前的 `gh` 帳號。權杖來自 `gh auth token --user <account>`，所以每個帳號都必須已登入 `gh`。

執行超過 10 秒的託管平台呼叫會被終止，畫面上保留上一次的數目。每次更新都會呼叫託管平台的 API，所以 `@git_revamped_web_interval` 決定呼叫的頻率。

### 繪製模式

預設情況下，每個預留位置變成帶窗格資料夾的 `#()` 呼叫，由 tmux 在狀態列重繪時重新執行。把 `@git_revamped_render` 設為 `options` 後，每個預留位置變成類似 `#{E:@git_revamped_out_status}` 的選項讀取。每個伺服器隨後有一個背景程序，每隔 `@git_revamped_interval` 秒走訪所有窗格，並把每個窗格的值寫成窗格選項，所以切換窗格會立刻顯示該窗格的倉庫。倉庫之外的窗格保留最後一個值。

```tmux
set -g @git_revamped_render 'options'
```

### 狀態列寬度

較窄的用戶端先繪製較短形式的 `#{git}` 和 `#{git_branch}`，再把它們隱藏，所以擠迫的狀態列也能放得下，就像網頁適應手機、平板電腦和桌面電腦一樣。中等形式下，`#{git}` 是帶領先和落後數以及變更計數的分支，不含服務供應商片段；精簡形式下，它是截短到 16 個字元的分支，工作樹有任何變更時後面加一個 `*`。`#{git_branch}` 在中等寬度下保持完整分支，在精簡寬度下截短到 16 個字元。預設兩個層級都保留兩個佔位符，在 `@git_revamped_compact` 中只列出 `branch` 則在精簡寬度下隱藏 `#{git}`。tmux 在繪製時為每個用戶端選擇形式，所以不會啟動任何程序。用戶端比共用選項 `@revamped_breakpoints`（預設 `120 200`）中較大的寬度窄時，只顯示 `@git_revamped_medium` 列出的佔位符；比較小的寬度窄時，只顯示 `@git_revamped_compact` 列出的佔位符。名稱是 `#{git}` 的 `status` 和 `#{git_branch}` 的 `branch`。`all` 保留全部，`off` 一個也不保留，把 `@revamped_breakpoints` 設為 `off` 則在任何寬度下都顯示全部佔位符。

```tmux
set -g @revamped_breakpoints '100 180'
set -g @git_revamped_compact 'branch'
```

### 樣式和圖示

每個片段讀取 `@git_revamped_<kind>_color` 和 `@git_revamped_<kind>_icon`，分支讀取 `@git_revamped_branch_color` 和 `@git_revamped_branch_icon`，兩者預設都為空。把圖示設為 `off` 只顯示值；只由圖示構成的標誌設為 `off` 時，該片段被省略。`@git_revamped_before` 和 `@git_revamped_after` 在狀態不為空時包住整個狀態，`@git_revamped_reset` 結束每個片段。顏色是 16 個 ANSI 名稱，所以跟隨終端機主題。

CI 狀態有自己的選項。`@git_revamped_ci_pass_color`、`@git_revamped_ci_fail_color` 和 `@git_revamped_ci_pending_color` 預設是綠、紅和黃。`@git_revamped_ci_<status>_icon` 預設是 `CI` 或 Nerd Font 字形，`@git_revamped_ci_<status>_label` 預設是狀態名；設為 `off` 即去掉其中之一。

空的 tmux 選項表示預設值，所以隱藏圖示、標籤或 reset 只能用 `off`。要讓片段不帶顏色，把它的顏色設為 `#[default]`。

### 主題顏色

下面是在倉庫之外會消失的 Catppuccin 藥丸樣式，它在狀態前後開啟和關閉，並讓背景貫穿各個片段：

```tmux
set -g @git_revamped_before "#[fg=#{@thm_peach}]#{@catppuccin_status_left_separator}#[fg=#{@thm_crust},bg=#{@thm_peach}]\U000f02a2 #{@catppuccin_status_middle_separator}#[fg=#{@thm_fg},bg=#{@thm_surface_0}] "
set -g @git_revamped_after '#[fg=#{@thm_surface_0}]#{@catppuccin_status_right_separator}'
set -g @git_revamped_reset '#[fg=#{@thm_fg}]'
```

這些調色盤把每組顏色對應到主題。每個值放進樣式裡，例如 `set -g @git_revamped_insertions_color '#[fg=#a6e3a1]'`。

| 主題 | insertions、ahead | changed、behind | deletions、bug | untracked、commit、issue | pr | stash、review |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Catppuccin Mocha | `#a6e3a1` | `#f9e2af` | `#f38ba8` | `#89b4fa` | `#94e2d5` | `#cba6f7` |
| Dracula | `#50fa7b` | `#f1fa8c` | `#ff5555` | `#bd93f9` | `#8be9fd` | `#ff79c6` |
| Nord | `#a3be8c` | `#ebcb8b` | `#bf616a` | `#81a1c1` | `#88c0d0` | `#b48ead` |
| Gruvbox Dark | `#b8bb26` | `#fabd2f` | `#fb4934` | `#83a598` | `#8ec07c` | `#d3869b` |
| Tokyo Night | `#9ece6a` | `#e0af68` | `#f7768e` | `#7aa2f7` | `#7dcfff` | `#bb9af7` |
| Solarized Dark | `#859900` | `#b58900` | `#dc322f` | `#268bd2` | `#2aa198` | `#d33682` |

### 指令

| 指令 | 作用 |
| :--- | :--- |
| `git-revamped apply` | 立即綁定按鍵並填充預留位置；tmux 載入外掛時由入口腳本執行 |
| `git-revamped list` | 列印 `apply` 將傳送的每條指令，不做任何更改；`--json` 輸出一個物件 |
| `git-revamped status [FORM] [DIR]` | 列印資料夾（預設為當前資料夾）的快取狀態，給出 `medium` 或 `compact` 時列印該形式，快取過舊時啟動更新；狀態列執行它 |
| `git-revamped branch [FORM] [DIR]` | 列印資料夾的分支，`compact` 形式截短到 16 個字元；`#{git_branch}` 預留位置執行它 |
| `git-revamped show [DIR]` | 立即讀取資料夾並列印其狀態，在終端機上去掉 tmux 樣式 |
| `git-revamped refresh [DIR]` | 立即讀取資料夾並快取其狀態 |
| `git-revamped menu [DIR]` | 在 tmux 中開啟分支選單；選單鍵執行它 |
| `git-revamped checkout DIR BRANCH` | 把資料夾切換到某個分支；選單執行它 |
| `git-revamped lazygit [DIR]` | 在以該資料夾為根的彈出視窗中開啟 lazygit；lazygit 鍵執行它 |
| `git-revamped browse [DIR]` | 透過 `gh browse` 或 `glab repo view --web` 在瀏覽器中開啟倉庫頁面；browse 鍵執行它 |
| `git-revamped daemon` | 為 `options` 繪製模式在每個週期發佈所有窗格的狀態；`apply` 會啟動它 |
| `git-revamped doctor [DIR]` | 每個依賴一行：tmux、彈出視窗、git、gh、glab、lazygit、ssh、資料夾及其託管平台、設定、按鍵、gum 和核心工具 |
| `git-revamped version` | 版本，然後是 tmux 版本 |
| `git-revamped help` | 幫助頁面；`man git-revamped` 記錄相同的指令和設定 |
| `git-revamped` | 在終端機中顯示選單 |

## 設定

每個選項也可以作為帶連字號的指令選項使用，例如 `--interval 2`，也可以作為環境變數使用，例如 `GIT_REVAMPED_INTERVAL`；指令列優先於環境變數，環境變數優先於 tmux 選項。空的 tmux 選項表示預設值。`doctor` 會指出持有外掛不認識的值的設定。傳給 `apply` 的設定會隨每個按鍵和每次狀態呼叫一起傳遞。

### 狀態

| 選項 | 預設值 | 含義 |
| :--- | :--- | :--- |
| `@git_revamped_render` | `jobs` | jobs 或 options；`options` 切換到上面說明的繪製模式 |
| `@git_revamped_medium` | `status branch` | 寬度在兩個斷點之間的用戶端顯示的佔位符，或 `all`、`off` |
| `@git_revamped_compact` | `status branch` | 比較小的斷點更窄的用戶端顯示的佔位符，或 `all`、`off` |
| `@revamped_breakpoints` | `120 200` | 選擇完整、中等和精簡形式的兩個寬度（列數），整個系列共用；`off` 保持完整形式 |
| `@git_revamped_interval` | `5` | 快取狀態保持新鮮的秒數，以及 options 模式程序的週期 |
| `@git_revamped_max_branch` | `25` | 分支名保留的字元數，超出後以 `...` 結尾 |
| `@git_revamped_untracked` | `1` | `0` 隱藏未追蹤數目 |
| `@git_revamped_staged` | `0` | `1` 顯示已暫存數目 |
| `@git_revamped_conflict` | `1` | `0` 隱藏衝突數目 |
| `@git_revamped_state` | `1` | `0` 隱藏變基、合併、cherry-pick、還原、二分查找或 am 的標籤；變基和 am 顯示 `X/Y` 步驟 |
| `@git_revamped_stash` | `0` | `1` 顯示 stash 數目 |
| `@git_revamped_ahead_behind` | `0` | `1` 顯示領先和落後上游的提交 |
| `@git_revamped_upstream` | `0` | `1` 顯示上游引用，分支沒有上游時顯示 `local` |
| `@git_revamped_base_branch` | empty | 如 `main` 的分支；顯示 `HEAD` 上不在其中的提交 |
| `@git_revamped_worktree` | `0` | `1` 標記關聯工作樹 |
| `@git_revamped_submodule` | `0` | `1` 顯示檢出與記錄提交不同的子模組數量 |
| `@git_revamped_last_commit` | `0` | `1` 顯示最近一次提交的時間，單位 `m`、`h` 或 `d` |
| `@git_revamped_clean` | `0` | `1` 在沒有修改也沒有未追蹤檔案時顯示標誌 |
| `@git_revamped_autofetch` | `0` | `1` 在背景執行 `git fetch --prune --tags`，讓領先和落後保持最新 |
| `@git_revamped_autofetch_interval` | `5` | 同一倉庫兩次背景 fetch 之間的分鐘數 |

### 託管平台

| 選項 | 預設值 | 含義 |
| :--- | :--- | :--- |
| `@git_revamped_web` | `0` | `1` 加入託管平台片段 |
| `@git_revamped_web_interval` | `300` | 託管平台片段保持快取的秒數 |
| `@git_revamped_web_zero` | `1` | `0` 隱藏為零的託管平台數目 |
| `@git_revamped_ci` | `1` | `0` 從託管平台片段中去掉 CI 狀態 |
| `@git_revamped_gh_accounts` | empty | 以空格分隔的 `owner=account` 對，指定某個倉庫擁有者使用的 `gh` 帳號 |

### 按鍵

| 選項 | 預設值 | 含義 |
| :--- | :--- | :--- |
| `@git_revamped_key_menu` | `M-v` | 分支選單的按鍵；`off` 不綁定任何鍵 |
| `@git_revamped_key_lazygit` | unset | lazygit 操作的按鍵；`off` 不綁定任何鍵 |
| `@git_revamped_key_browse` | unset | browse 操作的按鍵；`off` 不綁定任何鍵 |

### 外觀

| 選項 | 預設值 | 含義 |
| :--- | :--- | :--- |
| `@git_revamped_before` | empty | 僅在狀態不為空時放在狀態之前的格式 |
| `@git_revamped_after` | empty | 僅在狀態不為空時放在狀態之後的格式 |
| `@git_revamped_reset` | `#[default]` | 結束每個片段的樣式；`off` 不結束任何內容，只用 `#[fg=...]` 會保留 `@git_revamped_before` 設定的背景 |
| `@git_revamped_icons` | `ascii` | 預設圖示集：`ascii` 或 `nerd` |

### 內部狀態

外掛自己寫這些選項，請不要設定它們。

| 選項 | 內容 |
| :--- | :--- |
| `@git_revamped_published` | 狀態列使用的預留位置，載入時記錄，使 options 繪製模式只發佈這些 |
| `@git_revamped_out_status`, `@git_revamped_out_branch` | options 繪製模式下保存各窗格繪製值的窗格選項 |
| `@git_revamped_ticker_pid` | options 模式背景程序的程序 ID |
| `@git_revamped_option_names` | 背景程序每個週期用一次呼叫讀取的選項名 |
| `@git_revamped_status_*`, `@git_revamped_web_status_*`, `@git_revamped_fetch_status_*` | 每個倉庫的快取狀態、託管平台數目和最近一次 fetch 的時間，以路徑校驗和為鍵，附帶 `_ts` 和 `_lock` |

## 快速鍵

| 按鍵 | 操作 | 預設 |
| :--- | :--- | :--- |
| `prefix + M-v` | 分支選單：列出本地分支並切換到所選分支，工作區有改動時拒絕切換 | 已綁定 |
| `@git_revamped_key_lazygit` | 在以窗格資料夾為根的 90% 彈出視窗中開啟 lazygit | 未綁定 |
| `@git_revamped_key_browse` | 透過 `gh browse` 或 `glab repo view --web` 在瀏覽器中開啟倉庫 | 未綁定 |

`M-v` 是這個外掛在家族按鍵分配中的位置，因為 `g` 已被佔用，所以取版本控制之意。`@git_revamped_key_menu` 可以指定另一個鍵，`off` 則不綁定任何鍵。預設鍵已被其他東西佔用時保持原樣，`git-revamped doctor` 會指出這一點。只有窗格在倉庫內且所需工具已安裝時，每個操作才會執行；否則按鍵會用 tmux 訊息說明原因，`gh` 或 `glab` 打不開頁面時也一樣。

```tmux
set -g @git_revamped_key_lazygit 'G'
set -g @git_revamped_key_browse 'B'
```

<a id="運作原理"></a>

## 運作原理

[`git-revamped.tmux`](git-revamped.tmux) 在 tmux 載入外掛時執行一次。它把 `status-left` 和 `status-right` 用到的預留位置記錄在 `@git_revamped_published` 中，然後把每個預留位置替換為帶窗格資料夾的 [`bin/git-revamped`](bin/git-revamped) 呼叫；在 `options` 模式下則替換為選項讀取，並啟動背景程序。

在預設模式下，每次呼叫立即列印該資料夾的快取。快取比 `@git_revamped_interval` 舊時，呼叫會在背景啟動更新並加鎖，所以一個資料夾同一時間只有一次更新在執行。一次更新只讀一次 `git status -b --porcelain`，而 numstat、stash 清單、子模組狀態、最近提交時間和與基準分支的距離，只在對應片段開啟時才讀取，全部帶 `--no-optional-locks`。快取存放在以資料夾校驗和為鍵的 tmux 選項中，所以繪製從不等待。由於 tmux 為每個新路徑啟動新的作業，當前景程式在另一個目錄工作時，片段會在該作業完成前顯示為空。

託管平台片段與狀態分開快取。每次 `gh` 或 `glab` 呼叫都在背景執行，輸出寫入暫存檔，一個輔助程序在 10 秒後結束它。分支、標籤和上游的名稱在到達狀態列之前，每個 `#` 都會加倍，所以像 `fix/#(cmd)` 這樣的名稱會按原樣顯示。讀取、片段和快取在 [`lib/git.sh`](lib/git.sh) 中，設定表在 [`lib/state.sh`](lib/state.sh) 中。

<a id="截圖"></a>

## 截圖

<details>
<summary>所有截圖，用 <code>make screens</code> 在真實的 tmux 中錄製，每個按鍵都顯示在狀態列上</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/status.png" alt="git-revamped: 有改動、上游和 stash 的倉庫的狀態列"><br><sub>有改動、上游和 stash 的倉庫的狀態列, 來自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="git-revamped: prefix M-v 列出分支，Enter 切換到所選分支"><br><sub>prefix M-v 列出分支，Enter 切換到所選分支, 來自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/dirty.png" alt="git-revamped: 工作區有改動時，prefix M-v 拒絕切換"><br><sub>工作區有改動時，prefix M-v 拒絕切換, 來自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/state.png" alt="git-revamped: 衝突中的合併，以及衝突的檔案"><br><sub>衝突中的合併，以及衝突的檔案, 來自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/icons.png" alt="git-revamped: @git_revamped_icons 設為 nerd"><br><sub><code>@git_revamped_icons</code> 設為 <code>nerd</code>, 來自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/options.png" alt="git-revamped: @git_revamped_render 設為 options"><br><sub><code>@git_revamped_render</code> 設為 <code>options</code>, 來自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/staged.png" alt="git-revamped: @git_revamped_staged 設為 1"><br><sub><code>@git_revamped_staged</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/stash.png" alt="git-revamped: @git_revamped_stash 設為 1"><br><sub><code>@git_revamped_stash</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ahead-behind.png" alt="git-revamped: @git_revamped_ahead_behind 設為 1"><br><sub><code>@git_revamped_ahead_behind</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/upstream.png" alt="git-revamped: @git_revamped_upstream 設為 1"><br><sub><code>@git_revamped_upstream</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/last-commit.png" alt="git-revamped: @git_revamped_last_commit 設為 1"><br><sub><code>@git_revamped_last_commit</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/untracked-off.png" alt="git-revamped: @git_revamped_untracked 設為 0"><br><sub><code>@git_revamped_untracked</code> 設為 <code>0</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/merge.png" alt="git-revamped: 進行中的合併及其狀態"><br><sub>進行中的合併及其狀態, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/conflict-off.png" alt="git-revamped: @git_revamped_conflict 設為 0"><br><sub><code>@git_revamped_conflict</code> 設為 <code>0</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/rebase.png" alt="git-revamped: 進行中的變基及其步驟"><br><sub>進行中的變基及其步驟, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/detached.png" alt="git-revamped: 分離的 HEAD 顯示短雜湊和最近的標籤"><br><sub>分離的 HEAD 顯示短雜湊和最近的標籤, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/worktree.png" alt="git-revamped: @git_revamped_worktree 設為 1"><br><sub><code>@git_revamped_worktree</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/submodule.png" alt="git-revamped: @git_revamped_submodule 設為 1"><br><sub><code>@git_revamped_submodule</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/base.png" alt="git-revamped: @git_revamped_base_branch 設為 origin/main"><br><sub><code>@git_revamped_base_branch</code> 設為 <code>origin/main</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/clean.png" alt="git-revamped: @git_revamped_clean 設為 1"><br><sub><code>@git_revamped_clean</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/max-branch.png" alt="git-revamped: @git_revamped_max_branch 設為 12"><br><sub><code>@git_revamped_max_branch</code> 設為 <code>12</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/escape.png" alt="git-revamped: 分支名中的 # 按原樣顯示"><br><sub>分支名中的 # 按原樣顯示, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/branch-style.png" alt="git-revamped: @git_revamped_branch_color 和 @git_revamped_branch_icon"><br><sub><code>@git_revamped_branch_color</code> 和 <code>@git_revamped_branch_icon</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/colors.png" alt="git-revamped: 已改檔案和新增行使用各自的顏色和圖示"><br><sub>已改檔案和新增行使用各自的顏色和圖示, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/off.png" alt="git-revamped: @git_revamped_untracked_icon 設為 off"><br><sub><code>@git_revamped_untracked_icon</code> 設為 <code>off</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/wrap.png" alt="git-revamped: @git_revamped_before、@git_revamped_after 和 @git_revamped_reset"><br><sub><code>@git_revamped_before</code>、<code>@git_revamped_after</code> 和 <code>@git_revamped_reset</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/branch-only.png" alt="git-revamped: #{git_branch} 只顯示分支"><br><sub><code>#{git_branch}</code> 只顯示分支, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/web.png" alt="git-revamped: @git_revamped_web 設為 1"><br><sub><code>@git_revamped_web</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/web-zero.png" alt="git-revamped: @git_revamped_web_zero 設為 0"><br><sub><code>@git_revamped_web_zero</code> 設為 <code>0</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/ci-fail.png" alt="git-revamped: 檢查失敗時的 CI 狀態"><br><sub>檢查失敗時的 CI 狀態, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ci-pending.png" alt="git-revamped: 檢查等待中的 CI 狀態"><br><sub>檢查等待中的 CI 狀態, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/ci-style.png" alt="git-revamped: CI 狀態使用自己的顏色，文字設為 off"><br><sub>CI 狀態使用自己的顏色，文字設為 off, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ci-off.png" alt="git-revamped: @git_revamped_ci 設為 0"><br><sub><code>@git_revamped_ci</code> 設為 <code>0</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/gh-accounts.png" alt="git-revamped: @git_revamped_gh_accounts 設為 tmux-revamped=work"><br><sub><code>@git_revamped_gh_accounts</code> 設為 <code>tmux-revamped=work</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/gitlab.png" alt="git-revamped: 透過 glab 顯示 GitLab 的合併請求、評審、議題和流水線"><br><sub>透過 glab 顯示 GitLab 的合併請求、評審、議題和流水線, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/outside.png" alt="git-revamped: 在倉庫之外按 prefix M-v 會給出提示"><br><sub>在倉庫之外按 prefix M-v 會給出提示, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/lazygit.png" alt="git-revamped: prefix G 在彈出視窗中以該資料夾為根開啟 lazygit"><br><sub>prefix G 在彈出視窗中以該資料夾為根開啟 lazygit, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/browse.png" alt="git-revamped: prefix B 透過 gh 開啟倉庫頁面"><br><sub>prefix B 透過 gh 開啟倉庫頁面, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/browse-error.png" alt="git-revamped: gh 失敗時，prefix B 會給出提示"><br><sub>gh 失敗時，prefix B 會給出提示, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/autofetch.png" alt="git-revamped: @git_revamped_autofetch 設為 1"><br><sub><code>@git_revamped_autofetch</code> 設為 <code>1</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/custom-key.png" alt="git-revamped: @git_revamped_key_menu 設為 b"><br><sub><code>@git_revamped_key_menu</code> 設為 <code>b</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status-command.png" alt="git-revamped: status and branch"><br><sub><code>status and branch</code>, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/show.png" alt="git-revamped: show"><br><sub><code>show</code>, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/refresh.png" alt="git-revamped: refresh"><br><sub><code>refresh</code>, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/list.png" alt="git-revamped: list"><br><sub><code>list</code>, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/json.png" alt="git-revamped: list --json"><br><sub><code>list --json</code>, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="git-revamped: doctor"><br><sub><code>doctor</code>, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu-start.png" alt="git-revamped: 選單"><br><sub>選單, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/menu-show.png" alt="git-revamped: 選單中的資料夾狀態"><br><sub>選單中的資料夾狀態, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/accent.png" alt="git-revamped: GIT_REVAMPED_ACCENT"><br><sub><code>GIT_REVAMPED_ACCENT</code>, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/plain-menu.png" alt="git-revamped: 沒有 gum 的選單"><br><sub>沒有 gum 的選單, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/plain-doctor.png" alt="git-revamped: 沒有 gum 時從選單執行 doctor"><br><sub>沒有 gum 時從選單執行 doctor, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/version.png" alt="git-revamped: 版本"><br><sub>版本, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/error.png" alt="git-revamped: 未知命令"><br><sub>未知命令, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/themes.png" alt="git-revamped: 六種主題的標題"><br><sub>六種主題的標題, 來自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="git-revamped: 幫助頁面"><br><sub>幫助頁面, 來自 <code>help.tape</code></sub></td>
</tr>
</table>

錄製執行的是真實的外掛和 tmux，使用遠端位址為本倉庫自身位址的示範倉庫。`gh`、`glab` 和 `lazygit` 由小腳本代替，所以託管平台的數目和 lazygit 的畫面來自這些腳本。

</details>

## 可攜性

外掛使用 POSIX `sh`。CI 在下面每一行上執行所有測試套件。

| Shell | 狀態 |
| :--- | :--- |
| `dash`，macOS 上的 `/bin/sh` | 支援 |
| `bash` 3.2 和 5.x，系統內建的 `zsh` 和 Homebrew 的 `zsh` | 支援 |

| 系統 | 狀態 |
| :--- | :--- |
| macOS | Apple Silicon 上的 Tahoe，使用系統內建工具、Homebrew 的 GNU 工具和 Homebrew 的 uutils |
| Linux | x86_64 和 arm64 上的 Ubuntu 26.04，使用 GNU coreutils、uutils 和 BusyBox |

## 開發

| 指令 | 執行內容 |
| :--- | :--- |
| `make fmt` | 對每個腳本執行 shfmt `-i 2` |
| `make lint` | shfmt、ShellCheck、mandoc、yamllint 和 actionlint，要求零問題 |
| `make test` | 在系統 `sh` 下執行 bats 套件 |
| `make test-all` | 在所有已安裝的 shell 下執行套件，macOS 上包括 bash 和 zsh 的兩種構建 |
| `make test-linux` | 在 Ubuntu 容器中執行套件 |
| `make coverage` | 在這台 Mac 和 Ubuntu 容器中執行 bashcov，合併後以 100% 為門檻 |
| `make screens` | 用 VHS 在 tmux 中從真實外掛錄製上面的截圖，在 macOS 上執行 |
| `make install` | 把指令、手冊頁和補全安裝到 `PREFIX` 下 |

在 macOS 上，`brew bundle` 會根據 [`Brewfile`](Brewfile) 安裝這些目標用到的所有工具。

提交遵循 Conventional Commits 格式，並直接進入 `main`。`main` 上的 `ci` 通過後，`release.yml` 執行 semantic-release：自上一個標籤以來只要有 `feat` 或 `fix`，就會發佈版本、寫入版本常數，並把說明加入 [`CHANGELOG.md`](CHANGELOG.md)。

## 授權

[MIT](LICENSE)，copyright Gustavo Franco。

<!-- family:begin -->

## tmux-revamped 插件家族

這個插件是 tmux-revamped 插件家族的一員。每個成員都帶有 [`FAMILY.md`](FAMILY.md) 中相同的約定和相同的共用程式庫，並且設計為一起安裝：沒有成員佔用另一個成員佔用的按鍵或 tmux 選項。

在一個成員中發現的缺陷，要在全部成員中排查後才算修正完成。

| 成員 | 功能 |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | 編輯並儲存 tmux 設定後，它會自動重新載入，毋須按鍵，也毋須指令 |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | 在 tmux 狀態列顯示電池狀態，從不阻塞狀態列繪製 |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | 在 tmux 狀態列顯示每部已連接的藍牙裝置及其電量，不阻塞繪製 |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | 在 tmux 狀態列顯示 CPU 負載、溫度及頻率，從不阻塞繪製 |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | 在 tmux 狀態列顯示磁碟用量，從不阻塞狀態列繪製 |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | 用 fzf 從畫面上揀選 URL、路徑、雜湊值或任何其他字詞，並輸入到游標位置，全部以純 shell 實現 |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | 在彈出視窗的 fzf 選擇器中切換、關閉、重新命名或建立 tmux 工作階段、視窗和窗格 |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | **本插件**，在 tmux 狀態列顯示當前窗格的 git 分支、改動和託管平台數目，而不會阻塞顯示 |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | 在 tmux 狀態列顯示 NVIDIA、AMD、Intel 及 Apple GPU 的負載、溫度、時脈、功耗及記憶體 |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | 在 tmux 狀態列顯示目前的 Kubernetes 上下文及命名空間，毋須 kubectl，直接解析 kubeconfig |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | 在彈出視窗或新視窗中啟動任何 TUI 應用程式，從目前窗格的目錄開始，每個應用程式可設定一個按鍵 |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | 將任何窗格儲存到檔案：即時記錄、完整捲動緩衝區或一次性截圖 |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | 在 tmux 狀態列顯示正在播放的歌曲，從不阻塞狀態列的繪製 |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | 在 tmux 狀態列顯示網絡傳輸量，從不阻塞繪製 |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | tmux 的窗格和視窗管理按鍵，配合 tmux 版本，與 vim 相容，每個 prefix 按鍵都可停用 |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | 儲存 tmux 的所有工作階段、視窗及窗格，按計時器自動儲存，並在重新開機後全部還原 |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | tmux-revamped 插件的起點：共用程式庫、bats 測試框架和 CI |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | tmux 狀態列中的番茄鐘計時器，所有狀態都儲存在 tmux 選項中，不使用暫存檔 |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | 在 tmux 狀態列顯示記憶體、交換空間及記憶體壓力，在背景取樣，繪製從不等待 |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | 用滑鼠在 tmux 狀態列上拖動視窗標籤來移動該視窗 |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | 將滑鼠滾輪交給能自行捲動的應用程式，其他情況下進入 tmux 複製模式 |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | 按 tmux 版本和終端機區分的合理預設設定，不會改動你自己設定的選項 |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | tmux 的平鋪視窗管理：八種版面，包括 BSP dwindle 和 spiral，並支援復原版面 |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | 狀態列中的本地時鐘和世界時鐘，按一天中的時段著色，並提供倒數和夏令時間提示 |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | 在背景從 wttr.in 取得天氣並顯示在狀態列，狀態列毋須等待 |

<!-- family:end -->
