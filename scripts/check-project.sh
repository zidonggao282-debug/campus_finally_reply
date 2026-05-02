#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-.}"
cd "$PROJECT_ROOT"

info() { echo "[INFO] $1"; }
warn() { echo "[WARN] $1"; }
ok() { echo "[OK] $1"; }

echo "==============================================="
echo " campus-secondhand-platform 本地检查脚本"
echo "==============================================="

required_files=(
  "pom.xml"
  "README.md"
  "src/main/resources/application.yaml"
  "sql/pro_secondhand.sql"
  "sql/migrations/second_hand_trading_source.sql"
  "sql/migrations/import_supplement_goods.sql"
  "vue/package.json"
  "vue/vite.config.js"
  "scripts/copy-supplement-images.ps1"
  "scripts/copy-supplement-images.sh"
)

info "检查关键文件..."
missing_count=0
for file in "${required_files[@]}"; do
  if [[ -f "$file" ]]; then
    ok "存在: $file"
  else
    warn "缺失: $file"
    missing_count=$((missing_count + 1))
  fi
done

info "检查命令环境..."
for cmd in java mvn node npm mysql; do
  if command -v "$cmd" >/dev/null 2>&1; then
    ok "可用: $cmd"
  else
    warn "未找到: $cmd"
  fi
done

info "建议的完整启动顺序："
echo "1) 创建数据库"
echo "   mysql -uroot -p -e \"CREATE DATABASE IF NOT EXISTS pro_secondhand DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;\""
echo "2) 导入主库"
echo "   mysql -uroot -p pro_secondhand < sql/pro_secondhand.sql"
echo "3) 复制补充图片"
echo "   bash scripts/copy-supplement-images.sh"
echo "4) 可选导入补充商品"
echo "   mysql -uroot -p pro_secondhand < sql/migrations/import_supplement_goods.sql"
echo "5) 启动后端"
echo "   mvn spring-boot:run"
echo "6) 启动前端"
echo "   cd vue"
echo "   npm install"
echo "   npm run dev"

if [[ $missing_count -eq 0 ]]; then
  ok "检查完成：关键文件齐全。"
  exit 0
fi

warn "检查完成：存在缺失文件，请先补齐后再启动。"
exit 1
