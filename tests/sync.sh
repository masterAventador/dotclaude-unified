#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export CODEX_HOME="$tmp/temporary home"
mkdir -p "$CODEX_HOME/rules"
echo local > "$CODEX_HOME/AGENTS.md"
echo private > "$CODEX_HOME/rules/default.rules"
bash sync.sh
for file in templates/{flutter,java-backend}.md AGENTS.md rules/*.md docs/{agent-tool-workflows,verification-lessons}.md; do
  cmp "$file" "$CODEX_HOME/$file"
done
grep -qx local "$CODEX_HOME"/backups/*/AGENTS.md
grep -qx private "$CODEX_HOME/rules/default.rules"
echo '通过：安装、备份及保留本机配置'
output=$(bash sync.sh)
[[ "$output" == *'更新 0 份'* ]]
echo '通过：重复同步无变更'
mkdir "$tmp/repo"
cp -R AGENTS.md sync.sh docs rules templates "$tmp/repo/"
: > "$tmp/repo/templates/java-backend.md"
echo untouched > "$CODEX_HOME/templates/flutter.md"
if bash "$tmp/repo/sync.sh" 2>"$tmp/error"; then exit 1; fi
grep -q 'templates/java-backend.md' "$tmp/error"
grep -qx untouched "$CODEX_HOME/templates/flutter.md"
echo '通过：模板为空时中止且不部分更新'

for dir in templates rules docs backups; do
  export CODEX_HOME="$tmp/link-$dir"
  outside="$tmp/outside-$dir"
  mkdir "$CODEX_HOME" "$outside"
  echo original > "$CODEX_HOME/AGENTS.md"
  echo untouched > "$outside/flutter.md"
  ln -s "$outside" "$CODEX_HOME/$dir"
  if [[ ! -L "$CODEX_HOME/$dir" ]]; then
    echo '当前环境未建立真实符号链接，跳过目录链接检查' >&2
    break
  fi
  if bash sync.sh 2>"$tmp/error"; then
    echo "未拒绝目录链接 $dir" >&2
    exit 1
  fi
  grep -Fq "$CODEX_HOME/$dir" "$tmp/error"
  grep -qx original "$CODEX_HOME/AGENTS.md"
  grep -qx untouched "$outside/flutter.md"
  [[ ! -e "$CODEX_HOME/rules/flutter.md" || "$dir" == rules ]]
  echo "通过：写入前拒绝 $dir 目录链接"
done
