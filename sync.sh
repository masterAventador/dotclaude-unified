#!/usr/bin/env bash
# 从当前仓库安装 Codex 规则。兼容 macOS 自带 Bash 和 Windows Git Bash。
set -eu
cd "$(dirname "$0")"
dest=${CODEX_HOME:-"$HOME/.codex"}
files=(rules/{flutter,java-backend}{,-business-layer,-foundation-layer}.md
       templates/{flutter,java-backend}.md
       docs/{agent-tool-workflows,verification-lessons}.md AGENTS.md)

# 先检查所有来源和目标，最后更新入口文件。
for dir in "$dest"/{rules,templates,docs,backups}; do
  if [[ -L "$dir" || ( -e "$dir" && ! -d "$dir" ) ]]; then
    echo "请先检查目标目录的链接或文件类型 $dir" >&2
    exit 1
  fi
done
for file in "${files[@]}"; do
  if [[ ! -s "$file" || ! -f "$file" ]]; then
    echo "规则缺失或为空，已停止同步 $file" >&2
    exit 1
  fi
  target="$dest/$file"
  if [[ -L "$target" || ( -e "$target" && ! -f "$target" ) ]]; then
    echo "请先检查目标路径的链接或文件类型 $target" >&2
    exit 1
  fi
done

mkdir -p "$dest/rules" "$dest/docs" "$dest/templates"
backup=''
changed=0
for file in "${files[@]}"; do
  target="$dest/$file"
  if [[ -f "$target" ]]; then
    if cmp -s "$file" "$target"; then continue; fi
    if [[ -z "$backup" ]]; then
      mkdir -p "$dest/backups"
      backup=$(mktemp -d "$dest/backups/rules.XXXXXXXX")
      echo "本机旧版备份在 $backup"
    fi
    mkdir -p "$backup/$(dirname "$file")"
    cp "$target" "$backup/$file"
  fi
  cp "$file" "$target"
  cmp "$file" "$target"
  changed=$((changed + 1))
done
echo "已核对 ${#files[@]} 份规则，更新 $changed 份，目录为 $dest"
if [[ -s "$dest/AGENTS.override.md" ]]; then
  echo "检测到 AGENTS.override.md，请检查它是否覆盖了全局规则。" >&2
fi
