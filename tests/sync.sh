#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# 模拟另一台电脑提交，本机只拉取一次，不再运行安装脚本。
unset $(git rev-parse --local-env-vars)
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
upstream="$tmp/upstream"
repo="$tmp/local rules"
git init -q "$upstream"
cp -R AGENTS.md sync.sh docs rules templates "$upstream/"
git -C "$upstream" add .
git -C "$upstream" -c user.name=Test -c user.email=test@example.invalid commit -qm initial
git clone -q "$upstream" "$repo"
export CODEX_HOME="$tmp/temporary home"
mkdir -p "$CODEX_HOME/rules"
echo local > "$CODEX_HOME/AGENTS.md"
echo private > "$CODEX_HOME/rules/default.rules"
bash "$repo/sync.sh"
for file in templates/{flutter,java-backend}.md AGENTS.md rules/*.md docs/{agent-tool-workflows,verification-lessons}.md; do
  if [[ ! -L "$CODEX_HOME/$file" || ! "$CODEX_HOME/$file" -ef "$repo/$file" ]]; then
    echo "未链接到本机仓库 $file" >&2
    exit 1
  fi
done
[[ ! -e "$CODEX_HOME/backups" ]]
grep -qx private "$CODEX_HOME/rules/default.rules"
echo '通过：链接本机仓库，不生成备份并保留本机配置'
output=$(bash "$repo/sync.sh")
[[ "$output" == *'更新 0 份'* ]]
echo '通过：重复安装无变更'
echo latest > "$upstream/AGENTS.md"
echo latest-rule > "$upstream/rules/flutter.md"
git -C "$upstream" -c user.name=Test -c user.email=test@example.invalid commit -qam update
git -C "$repo" pull -q --ff-only
if ! grep -qx latest "$CODEX_HOME/AGENTS.md"; then
  echo '拉取后 AGENTS.md 未自动更新' >&2
  exit 1
fi
grep -qx latest-rule "$CODEX_HOME/rules/flutter.md"
echo '通过：仅拉取即可更新 AGENTS.md 和技术栈规则'

export CODEX_HOME="$tmp/incomplete"
mkdir -p "$CODEX_HOME/templates"
mkdir "$tmp/repo"
cp -R AGENTS.md sync.sh docs rules templates "$tmp/repo/"
: > "$tmp/repo/templates/java-backend.md"
echo untouched > "$CODEX_HOME/templates/flutter.md"
if bash "$tmp/repo/sync.sh" 2>"$tmp/error"; then exit 1; fi
grep -q 'templates/java-backend.md' "$tmp/error"
grep -qx untouched "$CODEX_HOME/templates/flutter.md"
echo '通过：模板为空时中止且不部分更新'

export MSYS=winsymlinks:nativestrict
for dir in templates rules docs; do
  export CODEX_HOME="$tmp/link-$dir"
  outside="$tmp/outside-$dir"
  mkdir "$CODEX_HOME" "$outside"
  echo original > "$CODEX_HOME/AGENTS.md"
  echo untouched > "$outside/flutter.md"
  ln -s "$outside" "$CODEX_HOME/$dir"
  [[ -L "$CODEX_HOME/$dir" ]]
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
