#!/bin/bash

php /var/www/artisan octane:stop >/proc/1/fd/1
rm -f /var/www/storage/framework/octane/octane-server-state.json /var/www/storage/logs/octane-server-state.json
# 有設環境變數才帶參數；未設定時沿用專案 config/octane.php（預設 auto）
set --
[ -n "$OCTANE_WORKERS" ] && set -- "$@" --workers="$OCTANE_WORKERS"
[ -n "$OCTANE_TASK_WORKERS" ] && set -- "$@" --task-workers="$OCTANE_TASK_WORKERS"
php /var/www/artisan octane:start --watch "$@" >/proc/1/fd/1
