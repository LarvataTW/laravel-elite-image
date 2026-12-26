# laravel-elite-image
> 精簡且可用於開發與生產環境的 PHP/Laravel Docker Image
###### tags: `Docker` `Laravel`

### Laravel Elite Image 是什麼？

這是一個針對開發與生產特別設計的 PHP/Laravel Docker 環境，使用 [Envoy 任務執行器](https://github.com/laravel/envoy) 設計啟動腳本，
可以很輕鬆的根據開發或生產需求來客製化啟動腳本，另外使用 [Supervisor 進程管理工具](http://supervisord.org/index.html) 管理進程，
提供 Nginx、PHP-FPM、PHP Server、PHP swoole、Laravel 排程、Laravel 佇列處理等常見的進程管理，可搭配
[laravel-octane](https://laravel.com/docs/8.x/octane) 使用高效能的 Swoole 網絡通信引擎。

### Changlog

跟8.4 的image 相比，8.5 的image 有下列改變

* PHP 升級至 8.5，其餘沿用 8.4 的 Multi-stage Build 架構
* 同樣提供 mysql (預設) 與 pgsql 兩種變體，pgsql 版本請使用 `-pgsql` 結尾的 tag

### 快速啟動

這個 Image 適用於所有 php 環境，以 Laravel Framework 為例，通過以下三個步驟，你將建立好一個 Laravel 網站

1. 安裝 Laravel

通過以下指令，你可以安裝最新版的 Laravel

```bash
docker run --rm -v $(pwd):/opt -w /opt larvata/laravel-elite-image:latest-php8.5 \
sh -c "composer create-project --prefer-dist laravel/laravel example-app"
```

你可以通過修改指令中的 `example-app` 來改變專案資料夾名稱，例如：

```bash
docker run --rm -v $(pwd):/opt -w /opt larvata/laravel-elite-image:latest-php8.5 \
sh -c "composer create-project --prefer-dist laravel/laravel blog"
```

你還可以使用 = 或 : 作為分隔符指定版本，例如：

```bash
docker run --rm -v $(pwd):/opt -w /opt larvata/laravel-elite-image:latest-php8.5 \
sh -c "composer create-project --prefer-dist laravel/laravel=12 example-app"
```

2. 下載啟動設定檔

```bash
cd example-app
wget https://github.com/LarvataTW/laravel-elite-image/raw/{version}/8.5/setup/Makefile
wget https://github.com/LarvataTW/laravel-elite-image/raw/{version}/8.5/setup/Dockerfile
wget https://github.com/LarvataTW/laravel-elite-image/raw/{version}/8.5/setup/Envoy.blade.php
wget https://github.com/LarvataTW/laravel-elite-image/raw/{version}/8.5/setup/docker-compose.yml.example
```

3. 啟動環境(請先設定好.env)

```bash
make up
```

按照上述步驟，你應該已經建立好一個 Laravel 網站， 現在你可以打開你的瀏覽器，輸入 `http://localhost/` ， 確認你的網站是否已經成功建立完成

### 環境設定檔

#### 設定 Nginx

1. 下載Nginx設定檔
```bash
# Nginx + Octane (default)
wget https://github.com/LarvataTW/laravel-elite-image/raw/{version}/8.5/config/nginx.conf
```

2. 設定dockerfile

```dockerfile
# Nginx + Octane (default)
COPY nginx.conf /etc/nginx/nginx.conf
```

#### 設定 PHP

1. 下載PHP設定檔 `wget https://github.com/LarvataTW/laravel-elite-image/raw/{version}/8.5/config/php.ini`

2. 下載PHP-FPM設定檔 `wget https://github.com/LarvataTW/laravel-elite-image/raw/{version}/8.5/config/www.conf`

3. 設定dockerfile

```dockerfile
COPY www.conf /usr/local/etc/php-fpm.d/www.conf
COPY php.ini /usr/local/etc/php/conf.d/custom.ini
```

#### 設定 Supervisord

1. 下載Supervisord設定檔 `wget https://github.com/LarvataTW/laravel-elite-image/raw/{version}/8.5/config/supervisord.conf`

2. 設定dockerfile

```dockerfile
COPY supervisord.conf /etc/supervisord.conf
```

按照以下流程可以自行建立新的 Supervisord 腳本

1. 建立 Supervisord 腳本(Ex:example.conf)

2. 設定dockerfile

```dockerfile
COPY example.conf /etc/supervisord.d/example.conf
```
### 啟動 Web 服務

通過修改 `Envoy.blade.php` 你可以設定程式啟動的流程

```bash
supervisord -c /etc/supervisord.conf
supervisorctl start laravel-php-fpm:*
supervisorctl start laravel-octane:*
supervisorctl start laravel-nginx:*
```

如果您需要 Hot reload 的功能，你可以將 Octane 改為開發模式

```bash
supervisorctl start laravel-octane-dev:*
```

如果您需要修改啟動Port，你可以通過[Nginx設定檔](#設定-Nginx)進行修改

#### 啟動排程

```bash
supervisord -c /etc/supervisord.conf
supervisorctl start laravel-schedule:*
```

#### 啟動佇列處理

```bash
supervisord -c /etc/supervisord.conf
supervisorctl start laravel-worker:*
```

### 環境變數

以下變數未設定時，行為與舊版相同；需要調整時再設定。

|變數|未設定時|說明|
|---|---|---|
|`NGINX_WORKER_PROCESSES`|沿用 nginx.conf（`auto`）|nginx worker 數量，`auto` 或正整數，其他值 nginx 不會啟動|
|`NGINX_IPV6`|開啟|設為 `false`、`0` 或 `off`（不分大小寫）時移除 `/etc/nginx/nginx.conf` 中的 IPv6 listen，節點未開 IPv6 時使用；`conf.d` 等其他檔案需自行處理|
|`OCTANE_WORKERS`|沿用專案 `config/octane.php`（預設 `auto`）|Octane worker 數量，對應 `octane:start --workers`；專案 `config/octane.php` 若設定 `swoole.options.worker_num` 會以該設定為準|
|`OCTANE_TASK_WORKERS`|沿用專案 `config/octane.php`（預設 `auto`）|Octane task worker 數量，對應 `octane:start --task-workers`|

* 必須設在 container 的環境變數（k8s `env`／ConfigMap、docker-compose `environment`），Laravel 專案的 `.env` 不會被 nginx 與啟動腳本讀取
* `auto` 依 container 看得到的 CPU 數決定數量。nginx 與 Octane（Swoole）的 `auto` 都不看 k8s 的 CPU limit，會依 node 的核心數開 worker，**k8s 部署請一定要設定 worker 數量**。建議值：nginx 1～2；Octane workers 為 CPU limit 的 1～2 倍，並確認 worker 數 × 單一 worker 記憶體不超過 memory limit
* 設定 nginx 相關變數時，啟動腳本會改寫 `/etc/nginx/nginx.conf`，該檔必須可寫入；使用 `readOnlyRootFilesystem` 或以 ConfigMap 掛載 nginx.conf 時，請直接修改自己的 nginx.conf
* 這些變數由 image 內建的 nginx、Octane 啟動腳本讀取，若專案自行覆寫 `/etc/supervisord.d/laravel-nginx.conf` 或 Octane 腳本則不會生效

k8s 範例：

```yaml
env:
  - name: NGINX_WORKER_PROCESSES
    value: "2"
  - name: NGINX_IPV6
    value: "false"
  - name: OCTANE_WORKERS
    value: "4"
  - name: OCTANE_TASK_WORKERS
    value: "2"
```

### Supervisor 腳本

|腳本|說明|
|---|---|
|laravel-nginx|Nginx 服務
|laravel-php-fpm|PHP-FPM 服務|
|laravel-octane|Laravel Octane 服務|
|laravel-octane-dev|Laravel Octane 服務(開發模式)|
|laravel-schedule|Laravel 排程|
|laravel-worker|Laravel 佇列處理|

### 容器啟動與停止（tini）

image 的 `ENTRYPOINT` 是 `/sbin/tini -- docker-php-entrypoint`，`CMD` 是 `envoy run production`。tini 作為 PID 1，負責回收被過繼的子行程（例如排程 `runInBackground()` 的背景工作），避免殭屍行程在容器內累積。

- 下游 Dockerfile 若自行設定 `ENTRYPOINT`，Docker 會清空繼承的 `CMD`，必須一併重寫 `CMD ["envoy", "run", "production"]`；新的 `ENTRYPOINT` 也要保留 tini，否則殭屍行程會再度累積。
- 停止訊號為 `SIGTERM`。容器收到停止訊號後會立即結束，不再等到寬限期滿才被強制終止。需要排空連線或等待佇列工作完成時，請在部署端設定 preStop 等待。

### 已安裝工具

|套件|說明|
|---|---|
|supervisor|進程管理工具|
|tini|容器 init（PID 1），轉送訊號並回收殭屍行程|
|curl|Http命令列工具|
|tar|檔案壓縮工具|

### 已安裝 PHP 擴展

|擴展|用途|
|---|---|
|swoole|Swoole服務|
|redis|Redis連線|
|gd|圖片處理 (freetype, jpeg, webp)|
|iconv|中文字處理|
|mbstring|中文字處理|
|pcntl|PHP 多進程|
|pdo|資料庫連線|
|pdo_mysql|Mysql連線 (mysql 變體)|
|mysqli|Mysql連線 (mysql 變體)|
|pdo_pgsql|PostgreSQL連線 (pgsql 變體)|
|pgsql|PostgreSQL連線 (pgsql 變體)|
|tokenizer|laravel tinker|
|xml|RSS、Excel...等功能|
|zip|檔案壓縮(gzip)|
|exif|讀取副檔名|
|opcache|php優化加速組件|

### 相關支援

* 維護者: [果子云數位科技](https://github.com/LarvataTW)

### 常見問題

Ｑ：環境變數未更改
Ａ：請重新起動

Ｑ：無法連上這個網站
Ａ：請確定已設定好**env**與 `composer install` 並 重新起動

Ｑ：No application encryption key has been specified.
Ａ：請設定APP Key `php artisan key:generate`