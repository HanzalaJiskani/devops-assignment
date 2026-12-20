#!/usr/bin/env bash
# Lab 7 - 3 containers: c1 <-> c2 can ping, c3 is isolated
set -e
docker network create --driver bridge net_ab 2>/dev/null || true
docker network create --driver bridge net_c  2>/dev/null || true
for c in c1 c2 c3; do docker rm -f $c 2>/dev/null || true; done
docker run -dit --name c1 --network net_ab alpine sh
docker run -dit --name c2 --network net_ab alpine sh
docker run -dit --name c3 --network net_c  alpine sh
echo "== c1 -> c2 (should SUCCEED)"; docker exec c1 ping -c 3 c2
echo "== c3 -> c1 (should FAIL)";    docker exec c3 ping -c 3 -W 2 c1 || echo "c3 cannot reach c1 (isolated) OK"
echo "== c3 -> c2 (should FAIL)";    docker exec c3 ping -c 3 -W 2 c2 || echo "c3 cannot reach c2 (isolated) OK"
