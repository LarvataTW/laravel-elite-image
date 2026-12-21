#!/bin/sh
# 依環境變數調整 /etc/nginx/nginx.conf 後啟動 nginx；未設定的變數不改動設定檔
#   NGINX_WORKER_PROCESSES  auto 或正整數，覆寫 worker_processes
#   NGINX_IPV6              設為 false/0/off 時移除 IPv6 listen（節點未開 IPv6 時使用）
set -e
CONF=/etc/nginx/nginx.conf

if [ -n "$NGINX_WORKER_PROCESSES" ]; then
    case "$NGINX_WORKER_PROCESSES" in
        auto) ;;
        0*|*[!0-9]*)
            echo "nginx.sh: NGINX_WORKER_PROCESSES 必須是 auto 或正整數，目前為「$NGINX_WORKER_PROCESSES」" >/proc/1/fd/1
            exit 1
            ;;
    esac
    sed -i "s/^\([[:space:]]*worker_processes\)[[:space:]].*;/\1 $NGINX_WORKER_PROCESSES;/" "$CONF"
fi

case "$NGINX_IPV6" in
    false|0|off) sed -i '/^[[:space:]]*listen[[:space:]]*\[::\]/d' "$CONF" ;;
esac

exec nginx -g 'daemon off;'
