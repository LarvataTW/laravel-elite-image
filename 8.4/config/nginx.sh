#!/bin/sh
# 依環境變數調整 /etc/nginx/nginx.conf 後啟動 nginx；未設定的變數不改動設定檔
#   NGINX_WORKER_PROCESSES  auto 或正整數，覆寫 worker_processes
#   NGINX_IPV6              設為 false/0/off 時移除 IPv6 listen（節點未開 IPv6 時使用）
# 錯誤寫到 /proc/1/fd/2，讓 docker logs／kubectl logs 看得到
CONF=/etc/nginx/nginx.conf

fail() {
    echo "nginx.sh: $1" >/proc/1/fd/2
    exit 1
}

if [ -n "$NGINX_WORKER_PROCESSES" ]; then
    case "$NGINX_WORKER_PROCESSES" in
        auto) ;;
        0*|*[!0-9]*) fail "NGINX_WORKER_PROCESSES 必須是 auto 或正整數，目前為「$NGINX_WORKER_PROCESSES」" ;;
    esac
    grep -q '^[[:space:]]*worker_processes[[:space:]]' "$CONF" \
        || echo "nginx.sh: $CONF 沒有 worker_processes，NGINX_WORKER_PROCESSES 未生效" >/proc/1/fd/2
    sed -i "s/^\([[:space:]]*worker_processes\)[[:space:]].*;/\1 $NGINX_WORKER_PROCESSES;/" "$CONF" 2>/proc/1/fd/2 \
        || fail "無法修改 $CONF（唯讀？），請改用自訂 nginx.conf"
fi

case "$(echo "$NGINX_IPV6" | tr 'A-Z' 'a-z')" in
    false|0|off)
        sed -i '/^[[:space:]]*listen[[:space:]]*\[::\]/d' "$CONF" 2>/proc/1/fd/2 \
            || fail "無法修改 $CONF（唯讀？），請改用自訂 nginx.conf"
        ;;
esac

exec nginx -g 'daemon off;'
