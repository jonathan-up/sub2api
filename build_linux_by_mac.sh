#!/bin/bash
set -euo pipefail

# ============================================================
# build_linux_by_mac.sh
# 在 macOS 上一键交叉编译 Linux x64 后端二进制文件
# ============================================================

SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
cd "$SCRIPT_DIR"

OUTPUT="${OUTPUT:-$SCRIPT_DIR/sub2api-linux-amd64}"
FRONTEND_DIR="$SCRIPT_DIR/frontend"
BACKEND_DIR="$SCRIPT_DIR/backend"

echo "=========================================="
echo "  Sub2API - macOS → Linux amd64 交叉编译"
echo "=========================================="
echo ""

# ---- 检查依赖 ----
check_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "❌ 缺少依赖: $1，请先安装。"
    exit 1
  fi
}

echo "[1/5] 检查编译依赖..."
check_cmd go
check_cmd node
check_cmd pnpm

GO_VERSION=$(go version | awk '{print $3}')
NODE_VERSION=$(node --version)
echo "  Go:    ${GO_VERSION}"
echo "  Node:  ${NODE_VERSION}"
echo ""

# ---- 编译前端 ----
echo "[2/5] 编译前端..."
cd "$FRONTEND_DIR"
pnpm install
pnpm run build
echo "  前端构建完成（产物已输出到 backend/internal/web/dist/）"
echo ""

# ---- 获取版本号 ----
echo "[3/5] 解析版本号..."
cd "$BACKEND_DIR"
VERSION="$(./scripts/resolve-version.sh)"
echo "  版本: ${VERSION}"
echo ""

# ---- 交叉编译后端（Linux amd64）----
echo "[4/5] 交叉编译后端 (GOOS=linux GOARCH=amd64)..."
cd "$BACKEND_DIR"

CGO_ENABLED=0 \
GOOS=linux \
GOARCH=amd64 \
go build -tags embed -ldflags="-s -w -X main.Version=${VERSION}" -o "$OUTPUT" ./cmd/server

echo "  后端编译完成"
echo ""

# ---- 结果 ----
echo "[5/5] 完成！"
echo ""
echo "=========================================="
echo "  输出文件: ${OUTPUT}"
echo "  文件大小: $(du -h "$OUTPUT" | awk '{print $1}')"
echo "  目标平台: Linux x86-64 (amd64)"
echo "=========================================="
echo ""
echo "将 ${OUTPUT##*/} 上传到 Linux 服务器后："
echo "  chmod +x sub2api-linux-amd64"
echo "  ./sub2api-linux-amd64"
echo ""
echo "提示：首次启动访问 http://<host>:8080 完成 setup 向导。"
