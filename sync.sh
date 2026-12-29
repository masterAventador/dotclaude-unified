#!/usr/bin/env bash
# 一次性链接本机仓库中的 Codex 规则。兼容 macOS 自带 Bash 和 Windows Git Bash。
set -eu
cd -P "$(dirname "$0")"
# 禁止 Git Bash 将符号链接退化为文件副本。
export MSYS=winsymlinks:nativestrict
dest=${CODEX_HOME:-"$HOME/.codex"}
files=(rules/{flutter,java-backend}{,-business-layer,-foundation-layer}.md
       templates/{flutter,java-backend}.md
       docs/{agent-tool-workflows,verification-lessons}.md AGENTS.md)

# 先检查所有来源和目标，最后更新入口文件。
for dir in "$dest"/{rules,templates,docs}; do
  if [[ -L "$dir" || ( -e "$dir" && ! -d "$dir" ) ]]; then
    echo "请先检查目标目录的链接或文件类型 $dir" >&2
    exit 1
  fi
done
for file in "${files[@]}"; do
  if [[ ! -s "$file" || ! -f "$file" || -L "$file" ]]; then
    echo "规则缺失、为空或为链接，已停止安装 $file" >&2
    exit 1
  fi
  target="$dest/$file"
  if [[ -L "$target" && "$target" -ef "$file" ]]; then continue; fi
  if [[ -L "$target" || ( -e "$target" && ! -f "$target" ) || "$target" -ef "$file" ]]; then
    echo "请先检查目标路径的链接或文件类型 $target" >&2
    exit 1
  fi
done

mkdir -p "$dest/rules" "$dest/docs" "$dest/templates"
# 先验证所有临时链接，系统不支持时不替换现有规则。
stage=$(mktemp -d "$dest/.links.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage"/{rules,templates,docs}
for file in "${files[@]}"; do
  if [[ -L "$dest/$file" ]]; then continue; fi
  if ! ln -s "$PWD/$file" "$stage/$file" || [[ ! -L "$stage/$file" || ! "$stage/$file" -ef "$file" ]]; then
    echo "无法创建原生符号链接，请检查本机权限 $file" >&2
    exit 1
  fi
done

changed=0
for file in "${files[@]}"; do
  if [[ ! -L "$stage/$file" ]]; then continue; fi
  target="$dest/$file"
  mv -f "$stage/$file" "$target"
  [[ -L "$target" && "$target" -ef "$file" ]]
  changed=$((changed + 1))
done
echo "已核对 ${#files[@]} 份规则，更新 $changed 份，目录为 $dest"
if [[ -s "$dest/AGENTS.override.md" ]]; then
  echo "检测到 AGENTS.override.md，请检查它是否覆盖了全局规则。" >&2
fi
