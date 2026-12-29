# Codex 全局规则

仓库根目录的 [AGENTS.md](AGENTS.md) 是全局入口。技术栈原则和分层约定在 `rules/`，建项参考在 `templates/`，按需查阅[维护与审查](docs/agent-tool-workflows.md)和[验证经验](docs/verification-lessons.md)。旧的 `CLAUDE.md` 保持为空。

## 在已有电脑上更新

如果仓库仍在 `~/.claude`，在 macOS 终端或 Windows Git Bash 执行以下命令。

```bash
git -C "$HOME/.claude" pull --ff-only && bash "$HOME/.claude/sync.sh"
```

如果仓库放在其他位置，进入仓库根目录执行 `git pull --ff-only && bash sync.sh`。

## 在新电脑上安装

先确保 Git 能通过 SSH 访问这个私有仓库。将仓库克隆到独立目录，保留已有的 Codex 配置。

```bash
git clone git@github.com:masterAventador/dotclaude-unified.git "$HOME/codex-rules" &&
  bash "$HOME/codex-rules/sync.sh"
```

之后用 `git -C "$HOME/codex-rules" pull --ff-only && bash "$HOME/codex-rules/sync.sh"` 更新。

## 检查同步结果

- Git 拉取更新仓库副本。同步脚本将 11 份规则与模板安装到 `~/.codex`。设置了 `CODEX_HOME` 时使用该目录。
- 脚本会显示核对数、更新数和目标目录。重复执行且内容相同时，更新数为 0。可在新开的 Codex 会话中检查规则。
- 被替换的本地文件会先备份到目标目录下的 `backups/rules.随机后缀/`，保留相对路径。要恢复某一份，将备份文件复制回对应位置。
- 同步只覆盖脚本列出的文件。不会复制凭据、会话、插件、机器配置、`rules/default.rules` 或旧钩子。若检测到文件链接或本地覆盖规则，请留意脚本提示。
- 修改共享规则按[维护流程](docs/agent-tool-workflows.md)操作。用 `bash tests/sync.sh` 在临时目录验证同步。
