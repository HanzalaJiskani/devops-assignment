#!/usr/bin/env bash
# Task 1 - Docker install check + Apache x3 + Nginx x2 with custom index pages
# Run AFTER Docker is installed (see GUIDE). Usage: bash task1_linux_containers.sh
set -e
NAME="Hanzala Muhammad Jiskani"
RNO="24SP-008-CS"

# --- Apache (httpd) on 8081, 8082, 8083 ---
for p in 8081 8082 8083; do
  mkdir -p ~/web/apache$p
  echo "<h1>Apache on port $p</h1><h2>$NAME - $RNO</h2>" > ~/web/apache$p/index.html
  docker rm -f apache$p 2>/dev/null || true
  docker run -d --name apache$p -p $p:80 -v ~/web/apache$p:/usr/local/apache2/htdocs/ httpd:2.4
done

# --- Nginx on 8091, 8092 ---
for p in 8091 8092; do
  mkdir -p ~/web/nginx$p
  echo "<h1>Nginx on port $p</h1><h2>$NAME - $RNO</h2>" > ~/web/nginx$p/index.html
  docker rm -f nginx$p 2>/dev/null || true
  docker run -d --name nginx$p -p $p:80 -v ~/web/nginx$p:/usr/share/nginx/html:ro nginx:alpine
done

sleep 2
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}\t{{.Status}}'
for p in 8081 8082 8083 8091 8092; do echo "--- :$p"; curl -s localhost:$p; done
