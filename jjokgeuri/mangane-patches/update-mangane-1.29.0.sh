#!/bin/sh
# Mangane 1.29.0 업데이트: 현재 상태 백업 -> 업데이트 -> 파일 정리
set -eu

PATCH="$HOME/mangane-1.29.0-쪽글이-통합.patch"
WORK="$HOME/mangane-updates/2026-12-28-1.29.0"
BACKUP="$WORK/backup-before"
FRONTEND="/var/lib/akkoma/static/frontends/mangane/ko-translation"

mkdir -p "$BACKUP"

echo "== 1. 현재 상태 백업 =="
cd "$HOME/Mangane"
git rev-parse HEAD > "$BACKUP/commit-before.txt"
git status --porcelain > "$BACKUP/status-before.txt"
git diff > "$BACKUP/local-changes-before.patch"
git ls-files --others --exclude-standard > "$BACKUP/untracked-before.txt"
if [ -s "$BACKUP/status-before.txt" ]; then
  git stash push -u -m "before mangane 1.29.0 update 2026-12-28"
fi
git stash list > "$BACKUP/stash-list.txt"
if [ -d "$FRONTEND" ]; then
  sudo tar -czf "$BACKUP/frontend-ko-translation-before.tar.gz" \
    -C "$(dirname "$FRONTEND")" "$(basename "$FRONTEND")"
  sudo chown "$(id -un)" "$BACKUP/frontend-ko-translation-before.tar.gz"
fi
ls -lh "$BACKUP"

echo "== 2. v1.29.0으로 업데이트 =="
git remote get-url upstream >/dev/null 2>&1 || \
  git remote add upstream https://github.com/BDX-town/Mangane.git
git fetch upstream tag v1.29.0
git checkout v1.29.0
git apply --check "$PATCH"
git apply "$PATCH"
npm exec --yes --package=corepack@0.31.0 -- corepack yarn build
sudo cp -a "$HOME/Mangane/static/." "$FRONTEND/"
sudo chown -R akkoma /var/lib/akkoma/static/frontends/mangane

echo "== 3. 확인과 파일 정리 =="
git rev-parse HEAD > "$WORK/commit-after.txt"
git status --porcelain > "$WORK/status-after.txt"
curl -s http://127.0.0.1:4000/api/v1/instance > "$WORK/instance-after.json" || true
mv "$PATCH" "$WORK/"
mv "$HOME/update-mangane-1.29.0.sh" "$WORK/" 2>/dev/null || true
ls -R "$WORK"
echo "완료: 브라우저를 새로고침해 한국어 화면과 작성창 만년필 아이콘을 확인하세요."
