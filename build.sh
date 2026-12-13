#!/bin/sh
set -eu

case "${1:-}" in
    dev)  color='#11664f' ;;
    prod) color='#263d86' ;;
    *) echo '仅支持 dev 和 prod 分支' >&2; exit 1 ;;
esac

mkdir -p build
sed -e "s|{{ENV}}|$1|g" -e "s|{{COLOR}}|$color|g" index.html > build/index.html
echo "生成 $1 页面：build/index.html"
