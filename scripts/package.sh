#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

OUT="dist/release/projectmanager-deploy"
rm -rf dist/release
mkdir -p "$OUT"

GOOS=linux GOARCH=amd64 CGO_ENABLED=0 \
    go build -trimpath -ldflags "-s -w" -o dist/projectmanager .

install -m 755 dist/projectmanager "$OUT/projectmanager"
install -m 755 install.sh "$OUT/install.sh"
cp README.md "$OUT"/
cp config.yaml "$OUT/config.example.yaml"
# config.yaml 可能含本地真实密码，打包成示例配置时强制改回 change-me，避免泄露。
sed -i 's/^[[:space:]]*password:.*/password: "change-me"/' "$OUT/config.example.yaml"
cp -r deploy docs "$OUT"/

# Windows 下 git autocrlf 会把 checkout 的文件转成 CRLF，导致 shebang 变成
# "bash\r"、systemd unit 和 env 里残留 \r。打包时统一转回 LF，保证 Linux 可执行。
find "$OUT" -type f \( -name '*.sh' -o -name '*.service' -o -name '*.example' -o -name '*.yaml' -o -name '*.yml' -o -name '*.md' \) -exec sed -i 's/\r$//' {} +

tar -czf dist/projectmanager-linux-amd64.tar.gz --mode=755 -C dist/release projectmanager-deploy
echo "dist/projectmanager-linux-amd64.tar.gz"
