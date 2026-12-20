---
title: Python Workspace Template
description: Dev Container、uv、Ruff、Mypy を備えた Python 開発環境テンプレート
---

# Python Workspace Template

日本語 | [English](README_en.md)

Python プロジェクト向けのテンプレートリポジトリです。Dev Container と `uv` による開発環境に加え、Ruff・Mypy・pytest の実行ラッパーと、Codex / Claude Code 向けの共通 Coding Agent 設定を提供します。

## 1. 新規プロジェクトでの初期設定

このテンプレートからプロジェクトを作成したら、まず以下を変更してください。

- `README.md` / `README_en.md` のプロジェクト説明
- `src/python_workspace_template/` のディレクトリ名（例: `src/<repository_name>/`）
- `docker/docker-compose.yml` の `image`、`volumes`、`working_dir`
- `.devcontainer/devcontainer.json` の `name`、`workspaceFolder`
  - `workspaceFolder` は環境変数を使わず絶対パスで直書きしています。クローン直後に `/home/kujira/workspace/python-workspace-template` を `/home/kujira/workspace/<repository_name>` に書き換えてください（`<repository_name>` はクローンしたディレクトリ名）。

## 2. 主な機能

- **依存関係管理:** `uv`
- **開発環境:** VS Code Dev Container
- **Lint / フォーマット:** Ruff
- **型チェック:** Mypy
- **テスト:** pytest
- **機械学習:** CPU / CUDA 用 PyTorch の動的インストール設定
- **Coding Agent:** リポジトリで管理する共通の指示・スキル・サブエージェント定義

## 3. 使い始める

### 3.1 Coding Agent の設定

このリポジトリの共通指示は [AGENTS.md](AGENTS.md)、スキルは [`.agents/skills/`](.agents/skills/) にあります。Claude Code は [`.claude/CLAUDE.md`](.claude/CLAUDE.md) から共通指示を読み込み、`.claude/skills` のシンボリックリンク経由で同じスキルを参照します。このリポジトリで作業するための配布コマンドは不要です。

### 3.2 Dev Container の起動

VS Code でリポジトリを開き、Dev Containers 拡張機能からコンテナを起動します。`postCreateCommand` が `uv sync` を実行して開発環境をセットアップします。

### 3.3 依存関係の追加

```bash
uv add <package_name>
```

## 4. 品質チェック

プロジェクトの検証には `scripts/pre-commit/` 配下のラッパーを使用します。**確認だけの場合は読み取り専用のオプションを使い、自動修正は必要なときだけ実行します。** 変更箇所が明らかな場合は、対象ファイルや関連テストに絞ってから必要に応じて範囲を広げてください。

### 4.1 確認のみ（ソースを自動修正しない）

```bash
./scripts/pre-commit/ruff-check.sh .
./scripts/pre-commit/ruff-format.sh --check .
./scripts/pre-commit/mypy.sh .
./scripts/pre-commit/pytest.sh
```

上記は全体確認の例です。日常の小さな変更では、各ラッパーに対象ファイル・ディレクトリ・テストノードを指定できます。コマンドの成功を確認したら、関連ファイルや設定を変更しない限り同じチェックを繰り返す必要はありません。

`pytest.sh` は pytest の終了コード `5`（テスト未収集）を成功として扱います。ただし、この場合は**テストが通過したのではなく、テストが実行されなかった**ことに注意してください。

### 4.2 明示的に自動修正・整形する場合

```bash
# 対象に絞って lint の自動修正
./scripts/pre-commit/ruff-check.sh --fix src/package/module.py

# 対象に絞ってフォーマット
./scripts/pre-commit/ruff-format.sh src/package/module.py
```

確認だけの依頼では `--fix` や書き込みを伴うフォーマットを実行しません。Ruff の `--unsafe-fixes` は明示的に許可された場合のみ使用します。

各スクリプトは、現在の環境の `PATH` にあるツールを直接実行します。ホストで実行する場合は、プロジェクトの開発依存関係と `shfmt`、`shellcheck` をその環境に用意してください。

## 5. Docker で作業用シェルを起動する

`docker/docker-compose.yml` は単一ファイル構成で、GPU 設定は `gpu` profile にまとめています。`docker/run-docker.sh` は `nvidia-smi` を確認し、NVIDIA GPU が利用可能なら `app-gpu`、そうでなければ `app` サービスを選択します。ホストの UID/GID に合わせる場合は `--match-host-ids` を指定します。

```bash
# デフォルトのシェル
./docker/run-docker.sh
```

コンテナ内で作業する場合は、起動したシェルから前節のコマンドを実行します。

## 6. Docker ベースイメージの切り替え

既定のベースイメージは `ubuntu:24.04` です。GPU / ML 用に切り替える場合は、`docker/Dockerfile` の先頭を変更します。

```dockerfile
# 既定
FROM ubuntu:24.04

# CUDA 対応例（置き換えて使用）
FROM nvidia/cuda:13.0.2-cudnn-runtime-ubuntu24.04
```

## 7. Coding Agent の作業フロー

依頼に応じて、次のスキルを使います。

| Skill | 役割 |
| --- | --- |
| `repository-research` | 特定の疑問を根拠とともに調査するか、リポジトリ全体の概要を作成・更新する |
| `implementation-plan` | 根拠に基づき、変更箇所・実装順序・検証方法を整理する |
| `implementation-review` | 実装を要件に照らし、回帰やテストの不足を確認する |
| `verify-changes` | 依頼や変更範囲に応じて、リポジトリのラッパーで検証する |
| `agent-usage` | Claude Code・Codex・Antigravity の利用状況とリセット時刻を確認する |

通常の実装依頼では、必要な調査・計画・実装・検証を続けて進めます。スコープや互換性など、ユーザーの判断が必要な重要事項が未解決の場合に確認します。

調査、計画、レビューだけを依頼した場合は、その結果を返します。計画は通常会話内で共有し、依頼された場合や引き継ぎに必要な場合にファイルへ保存します。検証は変更に直接関係する範囲から始め、共有 API や CI などへの影響に応じて広げます。

複雑な調査・実装・レビュー・検証は原則としてサブエージェントに委譲します。委譲の判断基準とメインエージェントの責務は [AGENTS.md](AGENTS.md#subagent-delegation) を参照してください。

対応バージョンの Codex で [プロジェクト設定](.codex/config.toml) が読み込まれる場合、同時に開けるサブエージェントは 3 件、委譲の深さは 1 階層です。[Codex 設定スキーマ](https://github.com/openai/codex/blob/main/codex-rs/core/config.schema.json)

Claude Code は [プロジェクト設定](.claude/settings.json) で Agent ツールの同時起動上限を 3 件に設定します（v2.1.217 以降）。再開や ultracode などには上限の例外があり、再委譲の禁止は共通指示で適用します。[Claude Code のサブエージェント仕様](https://code.claude.com/docs/en/sub-agents#concurrent-subagent-limit)

重要な設計判断や高リスクな変更では、`external-reviewer` で別の Coding Agent にレビューを依頼できます（Claude Code からは Codex、Codex からは Claude Code）。`scripts/coding-agents/cross-review.sh` が相手の CLI を読み取り専用の指示で起動し、結果を一時ディレクトリに保存します。利用には両方の CLI のインストールとログインが必要です。Codex から Claude Code を起動するためのネットワークと `~/.claude` への書き込み許可は `.codex/config.toml` で設定しています。

各 CLI の利用状況とリセット時刻は `scripts/coding-agents/usage.sh` で確認できます（バーや色・残り時間付きで見たい場合は `--pretty` オプションを付けます）。

## 8. 主なディレクトリ

| パス | 用途 |
| --- | --- |
| `AGENTS.md` | 共通の Coding Agent 向けガイドライン |
| `.agents/instructions/` | 言語別・用途別の指示 |
| `.agents/skills/` | Skills の正本（`.claude/skills` はこの場所へのシンボリックリンク） |
| `.agents/agents/` | Subagent 定義の正本（`.claude/agents` はシンボリックリンク、`.codex/agents/*.toml` は `scripts/coding-agents/generate_codex_agents.py` で生成し pre-commit で差分を検査） |
| `.devcontainer/` | VS Code Dev Container 設定 |
| `docker/` | Dockerfile、Compose、実行ラッパー |
| `scripts/coding-agents/` | CLI 導入、利用状況確認、Codex 用 Subagent の生成、Cross-agent Review のラッパーとプロンプト |
| `scripts/pre-commit/` | 品質チェック用ラッパー |
| `src/` | Python ソースコード |
| `tests/` | テストコード |
