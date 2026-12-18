<h1 align="center">tmux-git-revamped</h1>

<div align="center">

<strong>アクティブなペインのgitブランチ、変更、プロバイダーの件数を、描画を止めずにtmuxのステータスバーに表示します。</strong>

[English](README.md) &nbsp;|&nbsp; 日本語 &nbsp;|&nbsp; [简体中文](README.zh-Hans.md) &nbsp;|&nbsp; [繁體中文（香港）](README.zh-HK.md)

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-git-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-git-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-git-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-git-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-git-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-git-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-git-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#クイックスタート"><strong>クイックスタート</strong></a> &nbsp;|&nbsp;
  <a href="#使い方">使い方</a> &nbsp;|&nbsp;
  <a href="#仕組み">仕組み</a> &nbsp;|&nbsp;
  <a href="#画面">画面</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="編集のあるリポジトリを表示し、ブランチメニューを開き、変更があるときの切り替えを断り、コンフリクト中のマージ、Nerd Font のアイコン、options 描画モードを見せる git-revamped" width="800">
</p>

```console
$ git-revamped branch
main#[default]
$ git-revamped show
main ~ 2 + 5 - 1 ? 3
```

プレースホルダー **2** 個、色とアイコンを個別に持つセグメント **21** 種、描画モード **2** つ、macOS と Linux、tmux **3.2** 以降。

---

## クイックスタート

### 前提条件

| ツール | バージョン | 用途 |
| :--- | :--- | :--- |
| tmux | 3.2 以降 | ファミリーの下限、および lazygit のポップアップ |
| git | `PATH` 上 | ステータスのすべてのセグメント |
| gh、glab | 任意、ログイン済み | プロバイダーのセグメントと browse キー |
| lazygit | 任意 | lazygit キー |
| ssh | 任意 | リモートのホスト別名の解決 |
| [Nerd Font](https://www.nerdfonts.com) | 任意 | `@git_revamped_icons nerd` |
| gum | 任意 | `git-revamped` のメニュー、表、色。なくてもすべてのコマンドはプレーンテキストを出力します |

BSD、GNU、uutils、BusyBox のツールを使う Linux と macOS で動きます。読み取りはすべて `git` コマンドなので、プロバイダーのツールがなくてもプロバイダーのセグメントが空になるだけで、`git-revamped doctor` がそれを示します。

### インストール

[TPM](https://github.com/tmux-plugins/tpm) を使う場合は、プラグインを `~/.tmux.conf` に追加して `prefix + I` を押します。

```tmux
set -g @plugin 'tmux-revamped/tmux-git-revamped'
```

手動でインストールする場合は、リポジトリをクローンし、`~/.tmux.conf` からエントリーポイントを実行します。

```bash
git clone https://github.com/tmux-revamped/tmux-git-revamped ~/.tmux/plugins/tmux-git-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-git-revamped/git-revamped.tmux
```

`status-left` または `status-right` は、プラグインが読み込まれる前に設定します。プラグインは、読み込み時に一度だけ、そこにあるプレースホルダーを置き換えます。

クローン内で `make install` を実行すると、`git-revamped` が `~/.local/bin` に、manページと補完が `~/.local/share` の下に置かれます。

### 確認

```bash
~/.tmux/plugins/tmux-git-revamped/bin/git-revamped doctor
```

## 使い方

`#{git}` はアクティブなペインのリポジトリを表示します。ブランチに続けて、変更されたファイルの数、追加と削除の行数、未追跡ファイル、コンフリクトしたファイル、進行中のリベース、マージ、チェリーピック、リバート、bisect、am を並べます。ステータス行は tmux がすでに持っている値を出力し、バックグラウンドの更新が最新に保ちます。既定の ASCII アイコンでは、変更のあるツリーは次のように表示されます。

```text
main ~ 2 + 5 - 1 ? 3
```

リポジトリの外では、どちらのプレースホルダーも何も表示しません。デタッチされた HEAD は、`HEAD` の代わりに短いコミットハッシュと最も近いタグを表示します。

| プレースホルダー | 出力 |
| :--- | :--- |
| `#{git}` | アクティブなペインのリポジトリの完全なステータス |
| `#{git_branch}` | ブランチ名のみ |

ステータス行にプレースホルダーを置き、必要なセグメントを有効にします。

```tmux
set -g status-right '#{git} | %H:%M'
set -g @git_revamped_ahead_behind '1'
set -g @git_revamped_stash '1'
set -g @git_revamped_web '1'
```

### セグメント

ブランチの後ろに、各セグメントは件数、色、アイコンを持ちます。最初のグループは既定で有効、残りはオプトインです。

| 種類 | 既定の色 | `ascii` アイコン | `nerd` グリフ | 表示内容 |
| :--- | :--- | :--- | :--- | :--- |
| `changed` | yellow | `~` | `oct-diff_modified` | 変更されたがステージされていないファイル |
| `insertions` | green | `+` | `oct-diff_added` | その追加行 |
| `deletions` | red | `-` | `oct-diff_removed` | その削除行 |
| `untracked` | blue | `?` | `md-file_question_outline` | 未追跡ファイル |
| `conflict` | red | `!` | `oct-alert` | コンフリクトしたファイル |
| `state` | yellow | none | `oct-git_merge` | 進行中のリベース、マージ、チェリーピック、リバート、bisect、am。リベースと am は `X/Y` のステップ付き |
| `staged` | green | `S` | `md-check_all` | ステージ済みファイル。`@git_revamped_staged` で有効 |
| `stash` | magenta | `$` | `md-archive` | stash の数。`@git_revamped_stash` で有効 |
| `ahead` | green | `^` | `md-arrow_up` | アップストリームより進んでいるコミット。`@git_revamped_ahead_behind` で有効 |
| `behind` | yellow | `v` | `md-arrow_down` | アップストリームより遅れているコミット。`@git_revamped_ahead_behind` で有効 |
| `commit` | blue | `@` | `oct-history` | 最後のコミットの経過時間（`m`、`h`、`d`）。`@git_revamped_last_commit` で有効 |
| `upstream` | cyan | `->` | `oct-git_compare` | アップストリームの ref。`@git_revamped_upstream` で有効 |
| `noupstream` | yellow | `!` | `md-cloud_off_outline` | ブランチにアップストリームがないときの `local` |
| `divergence` | magenta | `~>` | `md-source_fork` | `@git_revamped_base_branch` にない `HEAD` のコミット |
| `worktree` | cyan | `wt` | `md-folder_multiple_outline` | リンクされたワークツリーのフラグ。`@git_revamped_worktree` で有効 |
| `submodule` | yellow | `sub` | `oct-file_submodule` | チェックアウトが記録されたコミットと異なるサブモジュール。`@git_revamped_submodule` で有効 |
| `clean` | green | `ok` | `md-check` | 変更も未追跡もないときのフラグ。`@git_revamped_clean` で有効 |
| `pr` | cyan | `PR` | `oct-git_pull_request` | オープンなプルリクエスト。`@git_revamped_web` で有効 |
| `review` | magenta | `R` | `oct-eye` | レビュー依頼。`@git_revamped_web` で有効 |
| `issue` | blue | `I` | `oct-issue_opened` | 自分に割り当てられた Issue。`@git_revamped_web` で有効 |
| `bug` | red | `B` | `fa-bug` | `bug` ラベルの付いた割り当て済み Issue。`@git_revamped_web` で有効 |

### プロバイダーのセグメント

`@git_revamped_web` を `1` にすると、ステータスに、オープンなプルリクエスト、レビュー依頼、自分に割り当てられた Issue、現在のブランチの CI ステータスが加わります。GitHub は `gh`、GitLab は `glab` を通し、コマンドはアクティブなペインのリポジトリの中で実行されます。GitHub では、`bug` ラベルの付いた割り当て済み Issue は独立したセグメントになり、Issue の件数から外れます。GitHub の一覧は最大 1000 件、GitLab の一覧は 100 件のページを最大 10 ページ読みます。

プロバイダーは `remote.origin.url` から判定します。`git@github-work:tmux-revamped/tmux-git-revamped.git` のような SSH のホスト別名は `ssh -G` で解決します。GitHub のアカウントは、プロジェクトの `user.email` が GitHub の noreply アドレスならそのログイン名、次に、リポジトリの所有者に対する `@git_revamped_gh_accounts` の項目、最後に有効な `gh` アカウントの順で決まります。トークンは `gh auth token --user <account>` から取るので、どのアカウントも `gh` にログインしている必要があります。

10 秒を超えるプロバイダーの呼び出しは止められ、直前の件数が画面に残ります。更新のたびにプロバイダーの API を呼ぶので、`@git_revamped_web_interval` がその頻度を決めます。

### 描画モード

既定では、各プレースホルダーはペインのフォルダーを渡す `#()` の呼び出しになり、tmux がステータスの再描画のたびに実行します。`@git_revamped_render` を `options` にすると、各プレースホルダーは `#{E:@git_revamped_out_status}` のようなオプションの読み取りになります。サーバーごとに 1 つのバックグラウンドプロセスが `@git_revamped_interval` 秒ごとにすべてのペインを巡回し、各ペインの値をペインオプションとして書くので、ペインを切り替えるとそのペインのリポジトリがすぐに表示されます。リポジトリの外のペインは最後の値を保ちます。

```tmux
set -g @git_revamped_render 'options'
```

### ステータスの幅

狭いクライアントはまず`#{git}`と`#{git_branch}`を短い形で描き、さらに狭いと隠すので、混み合ったステータスラインでも収まります。ウェブページがスマートフォン、タブレット、デスクトップに合わせるのと同じです。ミディアムの形では`#{git}`は先行・遅れの数と変更の数を添えたブランチで、プロバイダーの表示は省きます。コンパクトの形ではブランチを16文字に切り詰め、ツリーに変更があれば`*`を1つ付けます。`#{git_branch}`はミディアムの幅ではブランチそのままで、コンパクトの幅では16文字に切り詰めます。既定では2つの段階とも両方のプレースホルダーを残し、`@git_revamped_compact`に`branch`だけを挙げるとコンパクトの幅で`#{git}`を隠します。tmuxは描画のときにクライアントごとに形を選ぶので、プロセスは起動しません。共有の`@revamped_breakpoints`(既定は`120 200`)の2つの幅のうち大きい方より狭いクライアントは`@git_revamped_medium`が挙げるプレースホルダーだけを、小さい方より狭いクライアントは`@git_revamped_compact`が挙げるものだけを表示します。名前は`#{git}`が`status`、`#{git_branch}`が`branch`です。`all`はすべてを残し、`off`は何も残さず、`@revamped_breakpoints`を`off`にするとどの幅でもすべてを表示します。

```tmux
set -g @revamped_breakpoints '100 180'
set -g @git_revamped_compact 'branch'
```

### スタイルとアイコン

すべてのセグメントは `@git_revamped_<kind>_color` と `@git_revamped_<kind>_icon` を読み、ブランチは `@git_revamped_branch_color` と `@git_revamped_branch_icon` を読みます。後者はどちらも既定では空です。アイコンを `off` にすると値だけが表示され、アイコンだけで成り立つフラグを `off` にするとそのセグメントは省かれます。`@git_revamped_before` と `@git_revamped_after` は、ステータスが空でないときに全体を囲み、`@git_revamped_reset` はすべてのセグメントを閉じます。色は 16 の ANSI 名なので、ターミナルのテーマに従います。

CI ステータスには専用のオプションがあります。`@git_revamped_ci_pass_color`、`@git_revamped_ci_fail_color`、`@git_revamped_ci_pending_color` の既定は緑、赤、黄です。`@git_revamped_ci_<status>_icon` の既定は `CI` または Nerd Font のグリフで、`@git_revamped_ci_<status>_label` の既定はステータス名です。`off` にするとどちらも省かれます。

tmux のオプションが空なら既定値を意味するので、アイコン、ラベル、リセットを隠す方法は `off` だけです。色なしでセグメントを表示するには、その色を `#[default]` にします。

### テーマの色

リポジトリの外では消える Catppuccin のピルを、ステータスの前後に開閉し、セグメントをまたいで背景を保つ例です。

```tmux
set -g @git_revamped_before "#[fg=#{@thm_peach}]#{@catppuccin_status_left_separator}#[fg=#{@thm_crust},bg=#{@thm_peach}]\U000f02a2 #{@catppuccin_status_middle_separator}#[fg=#{@thm_fg},bg=#{@thm_surface_0}] "
set -g @git_revamped_after '#[fg=#{@thm_surface_0}]#{@catppuccin_status_right_separator}'
set -g @git_revamped_reset '#[fg=#{@thm_fg}]'
```

次のパレットは、色のグループをテーマに対応させます。各値はスタイルに入れます。たとえば `set -g @git_revamped_insertions_color '#[fg=#a6e3a1]'` のようにします。

| テーマ | insertions、ahead | changed、behind | deletions、bug | untracked、commit、issue | pr | stash、review |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Catppuccin Mocha | `#a6e3a1` | `#f9e2af` | `#f38ba8` | `#89b4fa` | `#94e2d5` | `#cba6f7` |
| Dracula | `#50fa7b` | `#f1fa8c` | `#ff5555` | `#bd93f9` | `#8be9fd` | `#ff79c6` |
| Nord | `#a3be8c` | `#ebcb8b` | `#bf616a` | `#81a1c1` | `#88c0d0` | `#b48ead` |
| Gruvbox Dark | `#b8bb26` | `#fabd2f` | `#fb4934` | `#83a598` | `#8ec07c` | `#d3869b` |
| Tokyo Night | `#9ece6a` | `#e0af68` | `#f7768e` | `#7aa2f7` | `#7dcfff` | `#bb9af7` |
| Solarized Dark | `#859900` | `#b58900` | `#dc322f` | `#268bd2` | `#2aa198` | `#d33682` |

### コマンド

| コマンド | 内容 |
| :--- | :--- |
| `git-revamped apply` | キーを割り当て、プレースホルダーを今すぐ埋めます。tmux がプラグインを読み込むときにエントリーポイントが実行します |
| `git-revamped list` | `apply` が送るすべてのコマンドを表示し、何も変更しません。`--json` は 1 つのオブジェクトを出力します |
| `git-revamped status [FORM] [DIR]` | フォルダー（既定は現在のフォルダー）のキャッシュ済みステータスを表示します。`medium`または`compact`を付けるとその形で表示し、キャッシュが古ければ更新を始めます。ステータス行が実行します |
| `git-revamped branch [FORM] [DIR]` | フォルダーのブランチを表示します。`compact`では16文字に切り詰めます。`#{git_branch}` プレースホルダーが実行します |
| `git-revamped show [DIR]` | フォルダーを今すぐ読み、ステータスを表示します。端末では tmux のスタイルを除きます |
| `git-revamped refresh [DIR]` | フォルダーを今すぐ読み、ステータスをキャッシュします |
| `git-revamped menu [DIR]` | tmux でブランチメニューを開きます。メニューキーが実行します |
| `git-revamped checkout DIR BRANCH` | フォルダーをブランチに切り替えます。メニューが実行します |
| `git-revamped lazygit [DIR]` | フォルダーを起点に lazygit をポップアップで開きます。lazygit キーが実行します |
| `git-revamped browse [DIR]` | `gh browse` または `glab repo view --web` でリポジトリのページをブラウザーで開きます。browse キーが実行します |
| `git-revamped daemon` | `options` 描画モード向けに、すべてのペインのステータスを毎回のティックで公開します。`apply` が起動します |
| `git-revamped doctor [DIR]` | 依存関係ごとに 1 行：tmux、ポップアップ、git、gh、glab、lazygit、ssh、フォルダーとそのプロバイダー、設定、キー、gum、基本ツール |
| `git-revamped version` | バージョン、続けて tmux のバージョン |
| `git-revamped help` | ヘルプページ。`man git-revamped` が同じコマンドと設定を説明します |
| `git-revamped` | ターミナルではメニュー |

## 設定

すべてのオプションは、`--interval 2` のようなダッシュ付きのコマンドオプションとしても、`GIT_REVAMPED_INTERVAL` のような環境変数としても指定できます。優先順位は、コマンドライン、環境変数、tmux オプションの順です。空の tmux オプションは既定値を意味します。`doctor` は、プラグインが知らない値を持つ設定を示します。`apply` に渡した設定は、すべてのキーとすべてのステータス呼び出しに引き継がれます。

### ステータス

| オプション | 既定値 | 意味 |
| :--- | :--- | :--- |
| `@git_revamped_render` | `jobs` | jobs または options。`options` は上で説明した描画モードに切り替えます |
| `@git_revamped_medium` | `status branch` | 2つのブレークポイントの間の幅のクライアントが表示するプレースホルダー。`all`または`off` |
| `@git_revamped_compact` | `status branch` | 小さい方のブレークポイントより狭いクライアントが表示するプレースホルダー。`all`または`off` |
| `@revamped_breakpoints` | `120 200` | フル、ミディアム、コンパクトの形を選ぶ2つの幅(列数)。ファミリー共通。`off`はフルの形を保つ |
| `@git_revamped_interval` | `5` | キャッシュ済みステータスが新鮮でいる秒数、および options モードのプロセスのティック |
| `@git_revamped_max_branch` | `25` | `...` で終わる前に残すブランチの文字数 |
| `@git_revamped_untracked` | `1` | `0` で未追跡の件数を隠します |
| `@git_revamped_staged` | `0` | `1` でステージ済みの件数を表示します |
| `@git_revamped_conflict` | `1` | `0` でコンフリクトの件数を隠します |
| `@git_revamped_state` | `1` | `0` でリベース、マージ、チェリーピック、リバート、bisect、am のラベルを隠します。リベースと am は `X/Y` のステップを表示します |
| `@git_revamped_stash` | `0` | `1` で stash の件数を表示します |
| `@git_revamped_ahead_behind` | `0` | `1` でアップストリームより進んだ、遅れたコミットを表示します |
| `@git_revamped_upstream` | `0` | `1` でアップストリームの ref を表示し、なければ `local` を表示します |
| `@git_revamped_base_branch` | empty | `main` のようなブランチ。そこにない `HEAD` のコミットを表示します |
| `@git_revamped_worktree` | `0` | `1` でリンクされたワークツリーにフラグを付けます |
| `@git_revamped_submodule` | `0` | `1` でチェックアウトが記録されたコミットと異なるサブモジュールの数を表示します |
| `@git_revamped_last_commit` | `0` | `1` で最後のコミットの経過時間を `m`、`h`、`d` で表示します |
| `@git_revamped_clean` | `0` | `1` で変更も未追跡もないときにフラグを表示します |
| `@git_revamped_autofetch` | `0` | `1` でバックグラウンドで `git fetch --prune --tags` を実行し、ahead と behind を最新に保ちます |
| `@git_revamped_autofetch_interval` | `5` | 1 つのリポジトリのバックグラウンド fetch の間隔（分） |

### プロバイダー

| オプション | 既定値 | 意味 |
| :--- | :--- | :--- |
| `@git_revamped_web` | `0` | `1` でプロバイダーのセグメントを加えます |
| `@git_revamped_web_interval` | `300` | プロバイダーのセグメントがキャッシュされる秒数 |
| `@git_revamped_web_zero` | `1` | `0` でゼロのプロバイダー件数を隠します |
| `@git_revamped_ci` | `1` | `0` でプロバイダーのセグメントから CI ステータスを外します |
| `@git_revamped_gh_accounts` | empty | リポジトリの所有者に使う `gh` アカウントを示す、空白区切りの `owner=account` の組 |

### キー

| オプション | 既定値 | 意味 |
| :--- | :--- | :--- |
| `@git_revamped_key_menu` | `M-v` | ブランチメニューのキー。`off` で何も割り当てません |
| `@git_revamped_key_lazygit` | unset | lazygit アクションのキー。`off` で何も割り当てません |
| `@git_revamped_key_browse` | unset | browse アクションのキー。`off` で何も割り当てません |

### 見た目

| オプション | 既定値 | 意味 |
| :--- | :--- | :--- |
| `@git_revamped_before` | empty | ステータスが空でないときだけ、ステータスの前に置く書式 |
| `@git_revamped_after` | empty | ステータスが空でないときだけ、ステータスの後ろに置く書式 |
| `@git_revamped_reset` | `#[default]` | すべてのセグメントを閉じるスタイル。`off` は何も閉じず、`#[fg=...]` だけにすると `@git_revamped_before` が設定した背景が残ります |
| `@git_revamped_icons` | `ascii` | 既定のアイコンセット：`ascii` または `nerd` |

### 内部状態

プラグインがこれらのオプションを自分で書きます。設定しないでください。

| オプション | 内容 |
| :--- | :--- |
| `@git_revamped_published` | ステータス行が使うプレースホルダー。options 描画モードがそれだけを公開するように、読み込み時に記録されます |
| `@git_revamped_out_status`, `@git_revamped_out_branch` | options 描画モードで、各ペインの描画済みの値を保持するペインオプション |
| `@git_revamped_ticker_pid` | options モードのバックグラウンドプロセスのプロセス ID |
| `@git_revamped_option_names` | バックグラウンドプロセスがティックごとに 1 回の呼び出しで読むオプション名 |
| `@git_revamped_status_*`, `@git_revamped_web_status_*`, `@git_revamped_fetch_status_*` | リポジトリごとのキャッシュ済みステータス、プロバイダーの件数、最後の fetch の時刻。パスのチェックサムをキーにし、`_ts` と `_lock` が付きます |

## キーバインド

| キー | 動作 | 既定 |
| :--- | :--- | :--- |
| `prefix + M-v` | ブランチメニュー：ローカルブランチを一覧し、選んだものをチェックアウトします。作業ツリーに変更があるときは断ります | 割り当て済み |
| `@git_revamped_key_lazygit` | ペインのフォルダーを起点にした 90% のポップアップで lazygit | 未割り当て |
| `@git_revamped_key_browse` | `gh browse` または `glab repo view --web` でリポジトリをブラウザーで開く | 未割り当て |

`M-v` はファミリーのキー割り当てにおけるこのプラグインの枠で、`g` が使われているためバージョン管理にちなんで選びました。`@git_revamped_key_menu` で別のキーを指定でき、`off` を指定すると何も割り当てません。ほかのものがすでに既定のキーを使っている場合は、そのキーに手を触れず、`git-revamped doctor` がそれを示します。各アクションは、ペインがリポジトリの中にあり、必要なツールがインストールされているときだけ動きます。そうでなければ、`gh` や `glab` がページを開けないときと同じように、キーが tmux のメッセージで理由を伝えます。

```tmux
set -g @git_revamped_key_lazygit 'G'
set -g @git_revamped_key_browse 'B'
```

<a id="仕組み"></a>

## 仕組み

[`git-revamped.tmux`](git-revamped.tmux) は、tmux がプラグインを読み込むときに一度だけ実行されます。`status-left` と `status-right` が使うプレースホルダーを `@git_revamped_published` に記録し、それぞれをペインのフォルダーを渡した [`bin/git-revamped`](bin/git-revamped) の呼び出しに置き換えます。`options` モードではオプションの読み取りに置き換え、バックグラウンドプロセスを起動します。

既定のモードでは、各呼び出しがそのフォルダーのキャッシュをすぐに出力します。キャッシュが `@git_revamped_interval` より古いと、呼び出しはバックグラウンドで更新を始めてロックを取るので、1 つのフォルダーの更新は同時に 1 つしか走りません。更新は `git status -b --porcelain` を 1 回読み、numstat、stash の一覧、サブモジュールの状態、最後のコミットの時刻、ベースとの距離は、有効なセグメントの分だけ読みます。どれも `--no-optional-locks` 付きです。キャッシュはフォルダーのチェックサムをキーにした tmux オプションに置かれるので、描画が待たされることはありません。tmux は新しいパスごとに新しいジョブを始めるため、フォアグラウンドのプログラムが別のディレクトリで動いているときは、そのジョブが終わるまでセグメントは空になります。

プロバイダーのセグメントは、ステータスとは別にキャッシュされます。`gh` と `glab` の呼び出しは、それぞれバックグラウンドで実行され、出力は一時ファイルに入り、10 秒後にヘルパーが終了させます。ブランチ、タグ、アップストリームの名前は、ステータス行に届く前に `#` がすべて二重になるので、`fix/#(cmd)` のような名前もそのまま表示されます。読み取り、セグメント、キャッシュは [`lib/git.sh`](lib/git.sh) に、設定の表は [`lib/state.sh`](lib/state.sh) にあります。

<a id="画面"></a>

## 画面

<details>
<summary>すべての画面。実際の tmux の中で <code>make screens</code> で録画し、各キーをステータス行に表示しています</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/status.png" alt="git-revamped: 編集、アップストリーム、stash を持つリポジトリのステータス行"><br><sub>編集、アップストリーム、stash を持つリポジトリのステータス行, 録画元 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="git-revamped: prefix M-v でブランチを一覧し、Enter でチェックアウトします"><br><sub>prefix M-v でブランチを一覧し、Enter でチェックアウトします, 録画元 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/dirty.png" alt="git-revamped: 作業ツリーに変更があると prefix M-v は切り替えを断ります"><br><sub>作業ツリーに変更があると prefix M-v は切り替えを断ります, 録画元 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/state.png" alt="git-revamped: コンフリクト中のマージと、コンフリクトしたファイル"><br><sub>コンフリクト中のマージと、コンフリクトしたファイル, 録画元 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/icons.png" alt="git-revamped: @git_revamped_icons を nerd にしたとき"><br><sub><code>@git_revamped_icons</code> を <code>nerd</code> にしたとき, 録画元 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/options.png" alt="git-revamped: @git_revamped_render を options にしたとき"><br><sub><code>@git_revamped_render</code> を <code>options</code> にしたとき, 録画元 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/staged.png" alt="git-revamped: @git_revamped_staged を 1 にしたとき"><br><sub><code>@git_revamped_staged</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/stash.png" alt="git-revamped: @git_revamped_stash を 1 にしたとき"><br><sub><code>@git_revamped_stash</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ahead-behind.png" alt="git-revamped: @git_revamped_ahead_behind を 1 にしたとき"><br><sub><code>@git_revamped_ahead_behind</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/upstream.png" alt="git-revamped: @git_revamped_upstream を 1 にしたとき"><br><sub><code>@git_revamped_upstream</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/last-commit.png" alt="git-revamped: @git_revamped_last_commit を 1 にしたとき"><br><sub><code>@git_revamped_last_commit</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/untracked-off.png" alt="git-revamped: @git_revamped_untracked を 0 にしたとき"><br><sub><code>@git_revamped_untracked</code> を <code>0</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/merge.png" alt="git-revamped: 進行中のマージとその状態"><br><sub>進行中のマージとその状態, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/conflict-off.png" alt="git-revamped: @git_revamped_conflict を 0 にしたとき"><br><sub><code>@git_revamped_conflict</code> を <code>0</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/rebase.png" alt="git-revamped: 進行中のリベースとそのステップ"><br><sub>進行中のリベースとそのステップ, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/detached.png" alt="git-revamped: デタッチされた HEAD は短いハッシュと最も近いタグを表示します"><br><sub>デタッチされた HEAD は短いハッシュと最も近いタグを表示します, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/worktree.png" alt="git-revamped: @git_revamped_worktree を 1 にしたとき"><br><sub><code>@git_revamped_worktree</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/submodule.png" alt="git-revamped: @git_revamped_submodule を 1 にしたとき"><br><sub><code>@git_revamped_submodule</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/base.png" alt="git-revamped: @git_revamped_base_branch を origin/main にしたとき"><br><sub><code>@git_revamped_base_branch</code> を <code>origin/main</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/clean.png" alt="git-revamped: @git_revamped_clean を 1 にしたとき"><br><sub><code>@git_revamped_clean</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/max-branch.png" alt="git-revamped: @git_revamped_max_branch を 12 にしたとき"><br><sub><code>@git_revamped_max_branch</code> を <code>12</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/escape.png" alt="git-revamped: ブランチ名の # はそのまま表示されます"><br><sub>ブランチ名の # はそのまま表示されます, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/branch-style.png" alt="git-revamped: @git_revamped_branch_color と @git_revamped_branch_icon"><br><sub><code>@git_revamped_branch_color</code> と <code>@git_revamped_branch_icon</code>, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/colors.png" alt="git-revamped: 編集ファイルと追加行に専用の色とアイコン"><br><sub>編集ファイルと追加行に専用の色とアイコン, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/off.png" alt="git-revamped: @git_revamped_untracked_icon を off にしたとき"><br><sub><code>@git_revamped_untracked_icon</code> を <code>off</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/wrap.png" alt="git-revamped: @git_revamped_before、@git_revamped_after、@git_revamped_reset"><br><sub><code>@git_revamped_before</code>、<code>@git_revamped_after</code>、<code>@git_revamped_reset</code>, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/branch-only.png" alt="git-revamped: #{git_branch} はブランチだけを表示します"><br><sub><code>#{git_branch}</code> はブランチだけを表示します, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/web.png" alt="git-revamped: @git_revamped_web を 1 にしたとき"><br><sub><code>@git_revamped_web</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/web-zero.png" alt="git-revamped: @git_revamped_web_zero を 0 にしたとき"><br><sub><code>@git_revamped_web_zero</code> を <code>0</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/ci-fail.png" alt="git-revamped: チェックが失敗したときの CI ステータス"><br><sub>チェックが失敗したときの CI ステータス, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ci-pending.png" alt="git-revamped: チェックが保留中の CI ステータス"><br><sub>チェックが保留中の CI ステータス, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/ci-style.png" alt="git-revamped: CI ステータスの専用の色と、off にした語"><br><sub>CI ステータスの専用の色と、off にした語, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ci-off.png" alt="git-revamped: @git_revamped_ci を 0 にしたとき"><br><sub><code>@git_revamped_ci</code> を <code>0</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/gh-accounts.png" alt="git-revamped: @git_revamped_gh_accounts を tmux-revamped=work にしたとき"><br><sub><code>@git_revamped_gh_accounts</code> を <code>tmux-revamped=work</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/gitlab.png" alt="git-revamped: glab による GitLab のマージリクエスト、レビュー、Issue、パイプライン"><br><sub>glab による GitLab のマージリクエスト、レビュー、Issue、パイプライン, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/outside.png" alt="git-revamped: リポジトリの外で prefix M-v を押すと、その旨を表示します"><br><sub>リポジトリの外で prefix M-v を押すと、その旨を表示します, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/lazygit.png" alt="git-revamped: prefix G はフォルダを起点に lazygit をポップアップで開きます"><br><sub>prefix G はフォルダを起点に lazygit をポップアップで開きます, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/browse.png" alt="git-revamped: prefix B は gh でリポジトリのページを開きます"><br><sub>prefix B は gh でリポジトリのページを開きます, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/browse-error.png" alt="git-revamped: gh が失敗すると prefix B はその旨を表示します"><br><sub>gh が失敗すると prefix B はその旨を表示します, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/autofetch.png" alt="git-revamped: @git_revamped_autofetch を 1 にしたとき"><br><sub><code>@git_revamped_autofetch</code> を <code>1</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/custom-key.png" alt="git-revamped: @git_revamped_key_menu を b にしたとき"><br><sub><code>@git_revamped_key_menu</code> を <code>b</code> にしたとき, 録画元 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status-command.png" alt="git-revamped: status and branch"><br><sub><code>status and branch</code>, 録画元 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/show.png" alt="git-revamped: show"><br><sub><code>show</code>, 録画元 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/refresh.png" alt="git-revamped: refresh"><br><sub><code>refresh</code>, 録画元 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/list.png" alt="git-revamped: list"><br><sub><code>list</code>, 録画元 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/json.png" alt="git-revamped: list --json"><br><sub><code>list --json</code>, 録画元 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="git-revamped: doctor"><br><sub><code>doctor</code>, 録画元 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu-start.png" alt="git-revamped: メニュー"><br><sub>メニュー, 録画元 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/menu-show.png" alt="git-revamped: メニューから見るフォルダのステータス"><br><sub>メニューから見るフォルダのステータス, 録画元 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/accent.png" alt="git-revamped: GIT_REVAMPED_ACCENT"><br><sub><code>GIT_REVAMPED_ACCENT</code>, 録画元 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/plain-menu.png" alt="git-revamped: gum なしのメニュー"><br><sub>gum なしのメニュー, 録画元 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/plain-doctor.png" alt="git-revamped: gum なしのメニューからの doctor"><br><sub>gum なしのメニューからの doctor, 録画元 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/version.png" alt="git-revamped: バージョン"><br><sub>バージョン, 録画元 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/error.png" alt="git-revamped: 未知のコマンド"><br><sub>未知のコマンド, 録画元 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/themes.png" alt="git-revamped: 6 つのテーマのヘッダー"><br><sub>6 つのテーマのヘッダー, 録画元 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="git-revamped: ヘルプページ"><br><sub>ヘルプページ, 録画元 <code>help.tape</code></sub></td>
</tr>
</table>

録画は、本物のプラグインと tmux を、リモートがこのリポジトリ自身のアドレスであるデモ用リポジトリで動かしています。`gh`、`glab`、`lazygit` は小さなスクリプトで代用しているので、プロバイダーの件数と lazygit の画面はそのスクリプトのものです。

</details>

## 移植性

プラグインは POSIX `sh` です。CI は下の各行ですべてのスイートを実行します。

| シェル | 状態 |
| :--- | :--- |
| `dash`、macOS の `/bin/sh` | 対応 |
| `bash` 3.2 と 5.x、システムの `zsh` と Homebrew の `zsh` | 対応 |

| システム | 状態 |
| :--- | :--- |
| macOS | Apple Silicon の Tahoe。付属のツール、Homebrew の GNU ツール、Homebrew の uutils で |
| Linux | x86_64 と arm64 の Ubuntu 26.04。GNU coreutils、uutils、BusyBox で |

## 開発

| コマンド | 実行内容 |
| :--- | :--- |
| `make fmt` | すべてのスクリプトに shfmt `-i 2` |
| `make lint` | shfmt、ShellCheck、mandoc、yamllint、actionlint を、指摘ゼロで通します |
| `make test` | システムの `sh` で bats のスイート |
| `make test-all` | インストール済みのすべてのシェルでスイート。macOS では bash と zsh の両方のビルド |
| `make test-linux` | Ubuntu のコンテナでスイート |
| `make coverage` | この Mac と Ubuntu のコンテナで bashcov を実行し、合算して 100 パーセントで判定します |
| `make screens` | 上の画面を、本物のプラグインから tmux の中で VHS で録画します。macOS で実行します |
| `make install` | コマンド、manページ、補完を `PREFIX` の下に置きます |

macOS では、`brew bundle` を実行すると、これらのターゲットが使うツールがすべて [`Brewfile`](Brewfile) からインストールされます。

コミットは Conventional Commits の形式に従い、そのまま `main` に入ります。`main` で `ci` が成功すると、`release.yml` が semantic-release を実行します。前回のタグ以降に `feat` か `fix` があればリリースを公開し、バージョン定数を更新し、変更内容を [`CHANGELOG.md`](CHANGELOG.md) に追加します。

## ライセンス

[MIT](LICENSE)、copyright Gustavo Franco。

<!-- family:begin -->

## tmux-revamped ファミリー

このプラグインは tmux-revamped ファミリーの一員です。すべてのメンバーが [`FAMILY.md`](FAMILY.md) の同じ規約と同じ共有ライブラリを持ちます。メンバーは一緒にインストールする前提で作られており、ほかのメンバーが使うキーや tmux オプションを使うメンバーはありません。

あるメンバーで見つかった不具合は、修正完了とする前に全メンバーで同じ不具合を探します。

| メンバー | 機能 |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | tmuxの設定を編集して保存するだけで、キーもコマンドも使わずに自動で再読み込みされます |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | tmuxのステータスバーに電池の状態を表示し、ステータスの描画を一切止めません |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | 接続中のすべてのBluetooth機器とその電池残量をtmuxのステータスバーに表示し、描画を止めません |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | CPUの負荷、温度、周波数をtmuxのステータスバーに表示し、描画を一切止めません |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | tmuxのステータスバーにディスク使用量を表示し、ステータスの描画を一切止めません |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | 画面上の URL、パス、ハッシュなどのトークンを fzf で選び、カーソル位置に入力します。純粋なシェルだけで動きます |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | ポップアップ内の fzf ピッカーから、tmux のセッション、ウィンドウ、ペインの切り替え、終了、名前変更、作成を行います |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | **このプラグイン**、アクティブなペインのgitブランチ、変更、プロバイダーの件数を、描画を止めずにtmuxのステータスバーに表示します |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | NVIDIA、AMD、Intel、Apple の GPU の負荷、温度、クロック、電力、メモリを tmux のステータスバーに表示します |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | 現在の Kubernetes コンテキストと名前空間を、kubectl を使わずに kubeconfig から解析して tmux のステータスバーに表示します |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | 任意の TUI アプリを、現在のペインのディレクトリでポップアップまたはウィンドウとして起動します。アプリごとにキーを設定できます |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | 任意のペインをファイルに保存します。ライブのログ記録、スクロールバック全体、1 回限りのスクリーンショットに対応します |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | 再生中の曲をステータスバーに表示し、ステータスの描画を止めません |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | ネットワークのスループットをステータスバーに表示し、描画を止めません |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | tmux のペインとウィンドウの操作キー。tmux のバージョンに対応し、vim と共存でき、どの prefix キーも無効にできます |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | tmuxのすべてのセッション、ウィンドウ、ペインを保存し、タイマーで自動保存して、再起動後にすべて復元します |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | tmux-revampedプラグインの出発点です。共有ライブラリ、batsハーネス、CIを含みます |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | すべての状態をtmuxオプションに保持し、一時ファイルを使わない、tmuxステータスバーのポモドーロタイマーです |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | RAM、スワップ、メモリプレッシャーをtmuxのステータスバーに表示します。計測はバックグラウンドで行うため描画を待たせません |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | tmuxのステータスバー上でウィンドウのタブをマウスでドラッグして、そのウィンドウを移動します |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | 自分でスクロールできるアプリにはマウスホイールを渡し、それ以外ではtmuxのコピーモードに入ります |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | tmuxのバージョンと端末に合わせて適用され、ユーザーが設定したオプションには触れない、妥当な初期設定です |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | tmuxのタイル型ウィンドウ管理です。BSPのdwindleとspiralを含む8つのレイアウトと、レイアウトの取り消しがあります |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | ステータスバーにローカル時計と世界時計を時間帯ごとの色で表示し、カウントダウンと夏時間の警告も出します |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | wttr.inの天気をバックグラウンドで取得し、ステータスバーを待たせずに表示します |

<!-- family:end -->
