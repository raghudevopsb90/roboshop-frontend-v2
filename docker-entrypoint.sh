#!/bin/sh
set -eu

NS=$(awk '/^nameserver/ { print $2; exit }' /etc/resolv.conf)
if [ -z "$NS" ]; then
    echo "no nameserver found in /etc/resolv.conf" >&2
    exit 1
fi

case "$NS" in
    *:*) NS="[$NS]" ;;
esac

sed "s/__RESOLVER__/${NS}/g" /etc/nginx/conf.d/default.conf > /tmp/default.conf

cat > /tmp/nginx.conf <<EOF
worker_processes auto;
error_log /var/log/nginx/error.log notice;
pid /tmp/nginx.pid;
events {
    worker_connections 1024;
}
http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    sendfile on;
    keepalive_timeout 65;
    include /tmp/default.conf;
}
EOF

exec nginx -g "daemon off;" -c /tmp/nginx.conf
