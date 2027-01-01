#!/usr/bin/env bash
# Usage: check.sh /path/to/nginx [/path/to/ngx_http_qrcode_module.so]
set -euo pipefail
bin=$1
work=$(mktemp -d /tmp/qrcode.XXXXXXXX)
cleanup() {
    if [[ -n ${pid:-} ]]; then
        kill "$pid" || true
        wait "$pid" || true
    fi
    rm -rf "$work"
}
trap cleanup EXIT
mkdir "$work/logs"
{
    if [[ $# == 2 ]]; then
        printf 'load_module "%s";\n' "$2"
    fi
    cat <<CONFIG
daemon off;
master_process off;
error_log stderr;
events {}
http {
    server {
        listen unix:$work/qr.sock;
        location = /qr {
            qrcode_fg_color 000000;
            qrcode_bg_color FFFFFF;
            qrcode_level 0;
            qrcode_hint 2;
            qrcode_size 300;
            qrcode_margin 64;
            qrcode_version 2;
            qrcode_casesensitive 1;
            qrcode_urlencode_txt \$arg_txt;
            qrcode_gen;
        }
    }
}
CONFIG
} > "$work/qr.conf"
"$bin" -t -p "$work/" -c qr.conf
"$bin" -p "$work/" -c qr.conf &
pid=$!
for i in {1..50}; do
    [[ -S "$work/qr.sock" ]] && break
    sleep 0.1
done
for message in 'NGINX' 'Test%20QR'; do
    type=$(curl -fsS --max-time 5 --unix-socket "$work/qr.sock" --noproxy '*' \
        -o "$work/result.png" -w '%{content_type}' "http://localhost/qr?txt=$message")
    [[ $type == image/png ]]
    actual=$(zbarimg --nodbus --quiet --raw "$work/result.png")
    [[ $actual == "${message//%20/ }" ]]
done
