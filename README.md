# Codex 全局规则

仓库根目录的 [AGENTS.md](AGENTS.md) 是全局入口。技术栈原则和分层约定在 `rules/`，建项参考在 `templates/`，按需查阅[维护与审查](docs/agent-tool-workflows.md)和[验证经验](docs/verification-lessons.md)。旧的 `CLAUDE.md` 保持为空。

## 日常更新

安装过链接的电脑只需在规则仓库执行以下命令。

```bash
git pull --ff-only
```

Codex 的 `AGENTS.md`、技术栈规则、模板和维护文档直接指向本机仓库。已有文件拉取后即可读取新内容，不比较内容，不生成备份。新开 Codex 会话可加载最新规则。通过链接编辑文件也会直接修改仓库。

## 每台电脑首次安装或从旧的复制方式迁移

在 macOS 终端或 Windows Git Bash 中进入本机规则仓库。如果没有仓库，先执行 `git clone git@github.com:masterAventador/dotclaude-unified.git` 并进入克隆的目录。

```bash
git pull --ff-only && bash sync.sh
```

- 脚本在 `CODEX_HOME`（默认 `~/.codex`）为清单中的 11 份文件建立符号链接。链接使用本机仓库的实际路径，各台电脑可以放在不同目录。
- 首次安装直接替换清单内的旧副本，保留 `rules/default.rules`、配置、凭据等其他文件。Windows 需要有创建原生符号链接的权限。
- 重复安装会跳过已正确链接的文件。新增清单项后再运行一次 `bash sync.sh`。若迁移仓库，先核对指向旧位置的链接，仅移除旧链接，再从新位置安装。
- 修改规则按[维护流程](docs/agent-tool-workflows.md)操作。执行 `bash tests/sync.sh` 可在临时仓库验证安装和拉取。
